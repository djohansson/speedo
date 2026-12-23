#include "objimport.h"
#include "tangents.h"

#include <core/file.h>
#include <core/profiling.h>
#include <core/utils.h>

#include <algorithm>
#include <bit>
#include <cctype>
#include <cmath>
#include <cstddef>
#include <cstring>
#include <format>
#include <istream>
#include <map>
#include <span>
#include <streambuf>
#include <numeric>
#include <optional>
#include <ranges>
#include <string>
#include <string_view>
#include <system_error>
#include <utility>
#include <vector>

#include <glm/glm.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <tiny_obj_loader.h>

#include <xxhash.h>

namespace asset::obj
{

using mesh::Mesh;
using mesh::Submesh;

namespace detail
{

// finds the files an mtl file names. those are often written on windows, so they may use backslashes and a different
// case than the files on disk, and some are only found by name somewhere under the obj file's directory.
class TextureResolver
{
public:
	explicit TextureResolver(std::filesystem::path baseDir)
		: myBaseDir(std::move(baseDir))
	{}

	[[nodiscard]] std::optional<std::filesystem::path> Resolve(std::string name)
	{
		std::ranges::replace(name, '\\', '/');
		while (name.starts_with("./"))
			name.erase(0, 2);

		std::filesystem::path path(name);
		if (path.is_absolute())
		{
			if (std::error_code error; std::filesystem::is_regular_file(path, error))
				return path;
			path = path.filename(); // look for it by name below
		}
		else if (std::error_code error; std::filesystem::is_regular_file(myBaseDir / path, error))
		{
			return myBaseDir / path;
		}

		InternalIndex();

		if (auto found = myFiles.find(ToLower(path.generic_string())); found != myFiles.end())
			return found->second;

		if (auto found = myFileNames.find(ToLower(path.filename().string())); found != myFileNames.end())
			return found->second;

		return std::nullopt;
	}

private:
	[[nodiscard]] static std::string ToLower(std::string str)
	{
		std::ranges::transform(str, str.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
		return str;
	}

	// lists the files under the base directory once, by lower case relative path and by lower case file name
	void InternalIndex()
	{
		if (myIndexed)
			return;

		myIndexed = true;

		std::error_code error;
		for (auto it = std::filesystem::recursive_directory_iterator(myBaseDir, error);
			 !error && it != std::filesystem::recursive_directory_iterator();
			 it.increment(error))
		{
			if (!it->is_regular_file(error))
				continue;

			const auto& file = it->path();
			myFiles.emplace(ToLower(file.lexically_relative(myBaseDir).generic_string()), file);
			myFileNames.emplace(ToLower(file.filename().string()), file); // keeps the first one found
		}
	}

	std::filesystem::path myBaseDir;
	bool myIndexed = false;
	core::UnorderedMap<std::string, std::filesystem::path> myFiles;
	core::UnorderedMap<std::string, std::filesystem::path> myFileNames;
};

// a vertex is welded with the others that have the same key. normal is -1 for a vertex whose normal is generated, which
// is then part of the key (as bits) instead.
struct VertexKey
{
	int32_t position = 0;
	int32_t normal = 0;
	int32_t texCoord = 0;
	int32_t material = 0;
	std::array<uint32_t, 3> generatedNormal{};

	[[nodiscard]] bool operator==(const VertexKey&) const = default;
};

struct VertexKeyHash
{
	using is_avalanching = void; //NOLINT(readability-identifier-naming)

	[[nodiscard]] uint64_t operator()(const VertexKey& key) const noexcept { return XXH3_64bits(&key, sizeof(key)); }
};

static_assert(std::has_unique_object_representations_v<VertexKey>, "VertexKey is hashed as bytes");

// a face around a position whose normal is generated
struct AdjacentFace
{
	glm::vec3 normal{0.0F}; // not normalized: its length is twice the face's area
	uint32_t smoothingGroup = 0;
};

// faces in smoothing group 0 (off, or not given) are smoothed with the faces around them that are within this angle,
// so that hard edges stay hard and curved surfaces without normals come out smooth
constexpr double kCreaseAngleCos = 0.5; // 60 degrees
// a mesh's file normals are used if the area weighted cosine between its faces and their vertex normals is at least this
// (see partGenerated)
constexpr double kMinNormalAlignment = 0.5;

// a triangle of a face in a shape: corners first, second and second + 1 of the shape's indices. part numbers the runs
// of faces with the same material in the shapes, which often are separate objects, merged into one group on export.
struct TriangleRef
{
	uint32_t shape = 0;
	uint32_t face = 0;
	std::array<uint32_t, 3> corners{}; // offsets into its shape's indices, in the face's order
	uint32_t part = 0;
};

// a convex face's corners (cornerCount of them from first, in order) as triangles, by halving: the triangle of its ends and
// its middle corner (rounded up), then each side's the same way, so triangles and quads are what a fan from the first
// corner makes them. a fan of a face of hundreds of corners is slivers that all meet at its first, whose bounds all
// overlap there, which no BVH separates (geodesic.zip's duals, faces of up to 384 corners: a tree hundreds of levels
// deep, past what the traversal's stack holds); halved, they are spread over the face
template <typename Fn>
void ForEachFaceTriangle(uint32_t first, uint32_t cornerCount, Fn&& fn)
{
	if (cornerCount < 3)
		return;
	std::vector<std::pair<uint32_t, uint32_t>> ranges{{0, cornerCount - 1}};
	while (!ranges.empty())
	{
		auto [low, high] = ranges.back();
		ranges.pop_back();
		if (high - low < 2)
			continue;
		uint32_t middle = (low + high + 1) / 2;
		fn(std::array{first + low, first + middle, first + high});
		ranges.emplace_back(middle, high);
		ranges.emplace_back(low, middle);
	}
}

[[nodiscard]] bool IsFinite(const glm::dvec3& a) { return !glm::any(glm::isnan(a)) && !glm::any(glm::isinf(a)); }

// a sphere's polyhedron (its vertices all as far from the origin) whose faces were written with the points opposite their
// corners among them, in every combination, and some vertices on a second sphere: two of geodesic.zip's duals, the one of
// class II 20 20 (faces of 384 corners for a hexagon's 6: 4.6 million triangles through the sphere's center, whose BVH was
// too deep to build and whose rays took seconds a frame) and of class III 20 10 (672 of its faces, 600 of its vertices 1140
// times as far out). each face is given back its corners on its first one's side, once each, facing out, with the
// vertices on the sphere most are on. only where a face passes a corner twice and holds one opposite another, and only if
// each edge then is two faces': any other mesh is left as it is. returns how many faces it changed
size_t RepairSphereFaces(tinyobj::attrib_t& attrib, std::vector<tinyobj::shape_t>& shapes)
{
	constexpr double kTolerance = 1e-4; // of the radius
	const size_t positionCount = attrib.vertices.size() / 3;
	if (positionCount == 0)
		return 0;

	// (most meshes end here, at their first few vertices)
	std::array<double, 2> radii{};
	std::array<size_t, 2> radiusCounts{};
	std::vector<glm::dvec3> directions(positionCount);
	for (size_t positionIt = 0; positionIt < positionCount; positionIt++)
	{
		glm::dvec3 position(glm::make_vec3(&attrib.vertices[3 * positionIt]));
		auto radius = glm::length(position);
		if (!std::isfinite(radius) || radius == 0.0)
			return 0;
		size_t radiusIt = 0;
		while (radiusIt < radii.size() && radiusCounts[radiusIt] > 0 && std::abs(radius - radii[radiusIt]) > kTolerance * radii[radiusIt])
			radiusIt++;
		if (radiusIt == radii.size())
			return 0;
		if (radiusCounts[radiusIt]++ == 0)
			radii[radiusIt] = radius;
		directions[positionIt] = position / radius;
	}

	auto isSame = [&directions](int a, int b) { return glm::distance(directions[a], directions[b]) < kTolerance; };
	auto isOpposite = [&directions](int a, int b) { return glm::distance(directions[a], -directions[b]) < kTolerance; };
	auto forEachFace = [&shapes](auto&& fn)
	{
		for (auto& shape : shapes)
		{
			size_t first = 0;
			for (auto cornerCount : shape.mesh.num_face_vertices)
			{
				fn(shape, std::span<const tinyobj::index_t>(shape.mesh.indices).subspan(first, cornerCount));
				first += cornerCount;
			}
		}
	};

	bool broken = false;
	bool valid = true;
	forEachFace([&](const tinyobj::shape_t& /*shape*/, std::span<const tinyobj::index_t> corners)
	{
		valid = valid && std::ranges::all_of(corners, [positionCount](const auto& corner)
			{ return corner.vertex_index >= 0 && std::cmp_less(corner.vertex_index, positionCount); });
		if (broken || !valid)
			return;
		bool repeats = false;
		bool opposite = false;
		for (size_t a = 0; a < corners.size() && !(repeats && opposite); a++)
			for (size_t b = a + 1; b < corners.size() && !(repeats && opposite); b++)
			{
				repeats = repeats || corners[a].vertex_index == corners[b].vertex_index;
				opposite = opposite || isOpposite(corners[a].vertex_index, corners[b].vertex_index);
			}
		broken = repeats && opposite;
	});
	if (!broken || !valid)
		return 0;

	// one vertex for those at the same place (class II's are there twice), the first in the order of x
	std::vector<int> order(positionCount);
	std::iota(order.begin(), order.end(), 0);
	std::ranges::sort(order, {}, [&directions](int index) { return std::pair(directions[index].x, index); });
	std::vector<int> vertexAt(positionCount);
	for (size_t orderIt = 0; orderIt < order.size(); orderIt++)
	{
		int index = order[orderIt];
		vertexAt[index] = index;
		for (size_t before = orderIt; before-- > 0 && directions[index].x - directions[order[before]].x < kTolerance;)
			if (isSame(index, order[before]))
			{
				vertexAt[index] = vertexAt[order[before]];
				break;
			}
	}

	struct Faces
	{
		std::vector<tinyobj::index_t> indices;
		std::vector<uint32_t> cornerCounts;
	};
	core::UnorderedMap<const tinyobj::shape_t*, Faces> repaired;
	core::UnorderedMap<uint64_t, uint32_t> edgeFaceCounts;
	size_t changedCount = 0;
	forEachFace([&](const tinyobj::shape_t& shape, std::span<const tinyobj::index_t> corners)
	{
		std::vector<tinyobj::index_t> kept;
		for (auto corner : corners)
		{
			corner.vertex_index = vertexAt[corner.vertex_index];
			if (glm::dot(directions[corner.vertex_index], directions[corners.front().vertex_index]) > 0.0 &&
				std::ranges::none_of(kept, [&corner](const auto& other) { return other.vertex_index == corner.vertex_index; }))
				kept.push_back(corner);
		}
		changedCount += kept.size() != corners.size() ? 1 : 0;
		if (kept.size() >= 3)
		{
			const auto& a = directions[kept[0].vertex_index];
			if (glm::dot(glm::cross(directions[kept[1].vertex_index] - a, directions[kept[2].vertex_index] - a), a) < 0.0)
				std::ranges::reverse(kept);
		}
		for (size_t cornerIt = 0; cornerIt < kept.size(); cornerIt++)
		{
			auto from = static_cast<uint32_t>(kept[cornerIt].vertex_index);
			auto to = static_cast<uint32_t>(kept[(cornerIt + 1) % kept.size()].vertex_index);
			edgeFaceCounts[(static_cast<uint64_t>(std::max(from, to)) << 32U) | std::min(from, to)]++;
		}
		auto& faces = repaired[&shape];
		faces.indices.insert(faces.indices.end(), kept.begin(), kept.end());
		faces.cornerCounts.push_back(static_cast<uint32_t>(kept.size()));
	});
	if (std::ranges::any_of(edgeFaceCounts, [](const auto& edge) { return edge.second != 2; }))
		return 0;

	for (auto& shape : shapes)
		if (auto facesIt = repaired.find(&shape); facesIt != repaired.end())
		{
			shape.mesh.indices = std::move(facesIt->second.indices);
			shape.mesh.num_face_vertices.assign(facesIt->second.cornerCounts.begin(), facesIt->second.cornerCounts.end());
		}
	auto radius = radii[radiusCounts[1] > radiusCounts[0] ? 1 : 0];
	for (size_t positionIt = 0; positionIt < positionCount; positionIt++)
		for (int axis = 0; axis < 3; axis++)
			attrib.vertices[(3 * positionIt) + axis] = static_cast<tinyobj::real_t>(directions[positionIt][axis] * radius);
	return changedCount;
}

// an istream's buffer over bytes in memory (a mapped file): tinyobj parses from istreams
class MemoryBuffer final : public std::streambuf
{
public:
	explicit MemoryBuffer(std::span<const std::byte> bytes)
	{
		// the get area is only read
		auto* begin = const_cast<char*>(reinterpret_cast<const char*>(bytes.data())); //NOLINT(cppcoreguidelines-pro-type-const-cast)
		setg(begin, begin, begin + bytes.size());
	}
};

// tinyobj's MaterialFileReader, reading the mtl files mapped (core::file::Map) rather than through ifstreams
class MappedMaterialReader final : public tinyobj::MaterialReader
{
public:
	explicit MappedMaterialReader(std::filesystem::path directory) : myDirectory(std::move(directory)) {}

	bool operator()(
		const std::string& matId,
		std::vector<tinyobj::material_t>* materials,
		std::map<std::string, int>* matMap, //NOLINT(misc-include-cleaner) tinyobj's interface
		std::string* warn,
		std::string* err) override
	{
		auto path = myDirectory / matId;
		auto file = core::file::Map(path);
		if (!file)
		{
			if (warn != nullptr)
				warn->append(std::format("Material file [ {} ] not found in a path : {}\n", matId, myDirectory.string()));
			return false;
		}
		MemoryBuffer buffer(std::span<const std::byte>(file->data(), file->size()));
		std::istream stream(&buffer);
		tinyobj::LoadMtl(matMap, materials, &stream, warn, err);
		return true;
	}

private:
	std::filesystem::path myDirectory;
};

// each texture an obj file's material files name (map_*, bump, norm, disp, decal, refl): fn(keyword, name), the name its
// line's last token (the options before it skipped), as written
template <typename Fn>
void ForEachTextureName(const std::filesystem::path& path, Fn&& fn)
{
	for (const auto& materialFile : MaterialFiles(path))
	{
		auto mapped = core::file::Map(materialFile);
		if (!mapped)
			continue;
		std::string_view text(reinterpret_cast<const char*>(mapped->data()), mapped->size());
		for (auto line : text | std::views::split('\n'))
		{
			std::string_view row(line.begin(), line.end());
			while (!row.empty() && (row.back() == '\r' || row.back() == ' ' || row.back() == '\t'))
				row.remove_suffix(1);
			auto start = row.find_first_not_of(" \t");
			if (start == std::string_view::npos)
				continue;
			row.remove_prefix(start);
			auto keywordEnd = row.find_first_of(" \t");
			if (keywordEnd == std::string_view::npos)
				continue;
			auto keyword = row.substr(0, keywordEnd);
			if (!keyword.starts_with("map_") && keyword != "bump" && keyword != "norm" && keyword != "disp" && keyword != "decal" &&
				keyword != "refl")
				continue;
			fn(keyword, row.substr(row.find_last_of(" \t") + 1));
		}
	}
}

// whether an image file's header says none of its pixels can be transparent: a PNG of gray, rgb or a palette without a
// tRNS chunk (its transparent color or palette entries), or a JPEG. false where they may be (an alpha channel, a tRNS
// chunk, a header cut short, any other format), which only decoding tells (gfx's image::Pixels::alpha)
[[nodiscard]] bool Opaque(std::span<const std::byte> data) noexcept
{
	auto byte = [data](size_t at) { return std::to_integer<uint8_t>(data[at]); };
	auto bytesAre = [data](size_t at, std::string_view text)
	{ return at + text.size() <= data.size() && std::memcmp(data.data() + at, text.data(), text.size()) == 0; };
	if (bytesAre(0, "\xFF\xD8\xFF"))
		return true;
	if (!bytesAre(0, "\x89PNG\r\n\x1A\n"))
		return false;
	// the chunks from the signature on, each its length (big endian), type, data and crc: IHDR first, its color type at
	// its data's 9th byte; tRNS, where there is one, before the first IDAT
	constexpr size_t kChunkOverhead = 12; // length, type, crc
	constexpr size_t kColorTypeAt = 8 + 8 + 9;
	if (!bytesAre(12, "IHDR") || kColorTypeAt >= data.size())
		return false;
	if (auto colorType = byte(kColorTypeAt); colorType != 0 && colorType != 2 && colorType != 3)
		return false;
	for (size_t at = 8; at + 8 <= data.size();)
	{
		size_t length = (size_t{byte(at)} << 24) | (size_t{byte(at + 1)} << 16) | (size_t{byte(at + 2)} << 8) | byte(at + 3);
		if (bytesAre(at + 4, "tRNS"))
			return false;
		if (bytesAre(at + 4, "IDAT"))
			return true;
		at += kChunkOverhead + length;
	}
	return false;
}

// whether a texture (a file found) may hold transparent pixels, by its header (Opaque): one that can't be read, as one
// that may
[[nodiscard]] bool MayBeTransparent(const std::string& path)
{
	auto file = core::file::Map(path);
	return !file || !Opaque(std::span<const std::byte>(file->data(), file->size()));
}

} // namespace detail

std::expected<Mesh, std::string> Import(const std::filesystem::path& path, core::CancelledFn cancelled)
{
	using namespace detail;

	ZoneScopedN("obj::Import");

	auto isCancelled = [&cancelled] { return cancelled(); };

	// as tinyobj::ObjReader::ParseFromFile, but from the files mapped (its mtl files by MappedMaterialReader)
	struct
	{
		tinyobj::attrib_t attrib;
		std::vector<tinyobj::shape_t> shapes;
		std::vector<tinyobj::material_t> materials;
		std::string warning;
		std::string error;
	} reader;
	{
		ZoneScopedN("obj::Import::parse");

		auto file = core::file::Map(path);
		if (!file)
			return std::unexpected(std::format("failed to read {}: {}", path.string(), file.error().message()));
		MemoryBuffer buffer(std::span<const std::byte>(file->data(), file->size()));
		std::istream stream(&buffer);
		MappedMaterialReader materialReader(path.parent_path());
		if (!tinyobj::LoadObj(
				&reader.attrib, &reader.shapes, &reader.materials, &reader.warning, &reader.error, &stream, &materialReader,
				/*triangulate*/ false, /*default_vcols_fallback*/ true))
			return std::unexpected(std::format("failed to parse {}: {}", path.string(), reader.error));
	}

	if (isCancelled())
		return std::unexpected("cancelled");

	auto repairedFaceCount = RepairSphereFaces(reader.attrib, reader.shapes);

	const auto& attrib = reader.attrib;
	const auto& shapes = reader.shapes;
	const auto& objMaterials = reader.materials;

	Mesh mesh;
	auto& stats = mesh.stats;
	stats.repairedFaces = repairedFaceCount;

	for (std::string_view warnings = reader.warning; !warnings.empty();)
	{
		auto end = warnings.find('\n');
		if (auto line = warnings.substr(0, end); !line.empty())
			stats.warnings.emplace_back(line);
		warnings = end == std::string_view::npos ? std::string_view{} : warnings.substr(end + 1);
	}

	TextureResolver textures(path.parent_path());
	auto resolveTexture = [&textures, &stats](const std::string& name, const std::string& material) -> std::filesystem::path
	{
		if (name.empty())
			return {};

		if (auto resolved = textures.Resolve(name))
			return *resolved;

		stats.missingTextures++;
		stats.warnings.emplace_back(std::format("material {}: texture not found: {}", material, name));

		return {};
	};

	mesh.materials.reserve(objMaterials.size());
	for (const auto& objMaterial : objMaterials)
	{
		auto& material = mesh.materials.emplace_back();
		material.name = objMaterial.name;
		material.diffuse = glm::make_vec3(objMaterial.diffuse);
		material.dissolve = objMaterial.dissolve;
		material.diffuseTexture.path = resolveTexture(objMaterial.diffuse_texname, objMaterial.name).string();
		material.alphaTexture.path = resolveTexture(objMaterial.alpha_texname, objMaterial.name).string();
		// alpha tested where a texture it names may hold transparent pixels: a map_d, or a map_Kd whose header says it may
		// (an alpha channel or a transparent color, see detail::Opaque); else opaque. an obj material says nothing of it,
		// and every masked one's triangles are candidates that a ray query's traversal hands back to the shader to read the
		// texture at, which Bistro's diffuse textures without alpha (93 of its 114) always passed
		material.alphaCutoff = !material.alphaTexture.path.empty() ||
				(!material.diffuseTexture.path.empty() && detail::MayBeTransparent(material.diffuseTexture.path))
			? 0.5F
			: 0.0F;
		material.normalTexture.path = resolveTexture(objMaterial.normal_texname, objMaterial.name).string();
		material.emissive = glm::make_vec3(objMaterial.emission);
		material.emissiveTexture.path = resolveTexture(objMaterial.emissive_texname, objMaterial.name).string();
		// a map_Ke with a black Ke is the map alone, as exporters write it (Bistro's lanterns and lamps, all of them):
		// the factor, by the spec, would have none of them emit
		if (!material.emissiveTexture.path.empty() && glm::all(glm::equal(material.emissive, glm::vec3(0.0F))))
			material.emissive = glm::vec3(1.0F);
		material.bumpTexture.path = resolveTexture(objMaterial.bump_texname, objMaterial.name).string();
		material.bumpScale = objMaterial.bump_texopt.bump_multiplier;
		// Ks scales the specular (0: matte), and the Blinn-Phong exponent Ns gives the roughness
		material.specular = std::clamp(std::max({objMaterial.specular[0], objMaterial.specular[1], objMaterial.specular[2]}), 0.0F, 1.0F);
		material.roughness = material.specular > 0.0F ? std::clamp(std::sqrt(2.0F / (std::max(objMaterial.shininess, 0.0F) + 2.0F)), 0.0F, 1.0F) : 1.0F;
		// glass: an illumination model of transparency (illum 4, 6, 7 or 9) with a transmission filter (Tf) that lets
		// some of the light through, the share its largest component says, as gltf's transmission (tinted by Kd, thin
		// walled) and Ni its ior. San Miguel's lanterns' panes (illum 4, Tf 0.3) were opaque, and their bulbs' light (Ke)
		// reached the arcade only through the indirect lighting's voxels, which leaked it, not through its glass (the
		// user's report, 2026-11-20). not a filter of all ones nor all zeros: exporters write Tf 1 1 1 with illum 4 on
		// every material whatever it is (roadBike's paint and metal), and Tf 0 is tinyobjloader's default, none written
		const glm::vec3 filter = glm::make_vec3(objMaterial.transmittance);
		const bool transparency = objMaterial.illum == 4 || objMaterial.illum == 6 || objMaterial.illum == 7 || objMaterial.illum == 9;
		const float share = std::max({filter.x, filter.y, filter.z});
		if (transparency && share > 0.0F && glm::any(glm::lessThan(filter, glm::vec3(1.0F))))
		{
			material.transmission = std::clamp(share, 0.0F, 1.0F);
			if (objMaterial.ior > 1.0F)
				material.ior = objMaterial.ior;
		}
	}

	const auto positionCount = attrib.vertices.size() / 3;
	const auto normalCount = attrib.normals.size() / 3;
	const auto texCoordCount = attrib.texcoords.size() / 2;

	auto position = [&attrib](int32_t index)
	{
		return glm::dvec3(glm::make_vec3(&attrib.vertices[3UL * index]));
	};
	auto normal = [&attrib](int32_t index)
	{
		return glm::dvec3(glm::make_vec3(&attrib.normals[3UL * index]));
	};

	// normals that can't be used (zero length or non-finite) are treated as missing, and generated
	std::vector<bool> normalValid(normalCount);
	for (size_t normalIt = 0; normalIt < normalCount; normalIt++)
	{
		auto n = normal(static_cast<int32_t>(normalIt));
		normalValid[normalIt] = IsFinite(n) && glm::length(n) > 0.0;
	}

	auto hasNormal = [&normalValid, normalCount](int32_t index)
	{
		return index >= 0 && static_cast<size_t>(index) < normalCount && normalValid[index];
	};

	mesh.hasNormals = normalCount > 0;
	mesh.hasTexCoords = texCoordCount > 0;
	// tinyobj fills in white for vertices without a color
	mesh.hasColors = std::ranges::any_of(attrib.colors, [](tinyobj::real_t c) { return c != 1.0F; });

	auto materialOf = [&mesh](int32_t id) { return id >= 0 && static_cast<size_t>(id) < mesh.materials.size() ? id : -1; };

	auto faceNormalOf = [&position](const std::array<tinyobj::index_t, 3>& corners)
	{
		return glm::cross(
			position(corners[1].vertex_index) - position(corners[0].vertex_index),
			position(corners[2].vertex_index) - position(corners[0].vertex_index));
	};

	// parts are flipped (once we know which) by swapping the last two corners of their triangles
	std::vector<bool> partFlipped;
	auto cornersOf = [&shapes, &partFlipped](const TriangleRef& triangle)
	{
		const auto& indices = shapes[triangle.shape].mesh.indices;
		const auto& [a, b, c] = triangle.corners;
		if (triangle.part < partFlipped.size() && partFlipped[triangle.part])
			return std::array{indices[a], indices[c], indices[b]};
		return std::array{indices[a], indices[b], indices[c]};
	};

	auto smoothingGroupOf = [&shapes](const TriangleRef& triangle)
	{
		const auto& ids = shapes[triangle.shape].mesh.smoothing_group_ids;
		return triangle.face < ids.size() ? ids[triangle.face] : 0U;
	};

	// the triangles, by material (-1 last), and how many faces are around each position that has corners without normals
	std::vector<std::vector<TriangleRef>> trianglesByMaterial(mesh.materials.size() + 1);
	std::vector<uint32_t> adjacentFaceOffsets; // per position, then turned into offsets into adjacentFaces
	std::vector<double> partAgreeingArea;
	std::vector<double> partAlignedArea; // the area times the cosine between the face and its vertex normals' mean
	std::vector<double> partNormalArea;
	{
		ZoneScopedN("obj::Import::triangles");

		for (uint32_t shapeIt = 0; shapeIt < shapes.size(); shapeIt++)
		{
			const auto& objMesh = shapes[shapeIt].mesh;
			uint32_t first = 0;
			std::optional<int32_t> partMaterial;
			for (uint32_t faceIt = 0; faceIt < objMesh.num_face_vertices.size(); faceIt++)
			{
				auto cornerCount = static_cast<uint32_t>(objMesh.num_face_vertices[faceIt]);
				auto material = materialOf(faceIt < objMesh.material_ids.size() ? objMesh.material_ids[faceIt] : -1);

				if (partMaterial != material)
				{
					partMaterial = material;
					partAgreeingArea.push_back(0.0);
					partAlignedArea.push_back(0.0);
					partNormalArea.push_back(0.0);
				}
				auto part = static_cast<uint32_t>(partNormalArea.size() - 1);

				// tinyobj leaves faces whole (see LoadObj's triangulate): halved here
				ForEachFaceTriangle(first, cornerCount, [&](const std::array<uint32_t, 3>& faceCorners)
				{
					TriangleRef triangle{.shape = shapeIt, .face = faceIt, .corners = faceCorners, .part = part};
					auto corners = cornersOf(triangle);

					if (std::ranges::any_of(corners, [positionCount](const auto& corner)
						{ return corner.vertex_index < 0 || static_cast<size_t>(corner.vertex_index) >= positionCount; }))
					{
						stats.droppedTriangles++;
						return;
					}

					stats.triangleCount++;
					trianglesByMaterial[material >= 0 ? material : mesh.materials.size()].push_back(triangle);

					auto faceNormal = faceNormalOf(corners);
					auto area = glm::length(faceNormal);
					if (!std::isfinite(area) || area == 0.0)
					{
						stats.degenerateTriangles++;
						return;
					}

					if (std::ranges::all_of(corners, [&hasNormal](const auto& corner) { return hasNormal(corner.normal_index); }))
					{
						glm::dvec3 vertexNormals(0.0);
						for (const auto& corner : corners)
							vertexNormals += glm::normalize(normal(corner.normal_index));
						partNormalArea[part] += area;
						if (glm::dot(faceNormal, vertexNormals) > 0.0)
							partAgreeingArea[part] += area;
						if (auto length = glm::length(vertexNormals); length > 0.0)
							partAlignedArea[part] += glm::dot(faceNormal, vertexNormals) / length;
					}
				});

				first += cornerCount;
			}
		}
	}

	double agreeingArea = 0.0;
	double alignedArea = 0.0;
	double normalArea = 0.0;
	partFlipped.resize(partNormalArea.size());
	// a mesh whose file normals don't follow its faces (the area weighted cosine between a face and its vertex normals,
	// after the flips, below kMinNormalAlignment) has them generated instead, as if the file had none. erato's are turned
	// 90 degrees about y from its faces, exported in another frame than its positions (a face toward +z has a normal along
	// +x): the sign alone agreed on three quarters of its area, the cosine is 0.14, and with them the indirect lighting
	// looked along the normals into the statue, its robe dark and blotched, changing as the camera moved the clips. the
	// rest of the McGuire set is at 0.76 (white_oak) or more, most at 1. the whole mesh, not each part: foliage's normals
	// are bent up and out on purpose, across its faces (scrubPine, San Miguel's trees, 264 of Bistro's parts are below a
	// half)
	std::vector<bool> partGenerated(partNormalArea.size());
	for (size_t partIt = 0; partIt < partNormalArea.size(); partIt++)
	{
		partFlipped[partIt] = partAgreeingArea[partIt] < 0.5 * partNormalArea[partIt];
		if (partFlipped[partIt])
			stats.flippedParts++;

		auto aligned = partFlipped[partIt] ? -partAlignedArea[partIt] : partAlignedArea[partIt];
		normalArea += partNormalArea[partIt];
		agreeingArea += partFlipped[partIt] ? partNormalArea[partIt] - partAgreeingArea[partIt] : partAgreeingArea[partIt];
		alignedArea += aligned;
	}
	if (normalArea > 0.0)
	{
		stats.windingAgreement = agreeingArea / normalArea;
		stats.normalAlignment = alignedArea / normalArea;
	}
	if (normalArea > 0.0 && alignedArea < kMinNormalAlignment * normalArea)
		for (size_t partIt = 0; partIt < partNormalArea.size(); partIt++)
			if (partNormalArea[partIt] > 0.0)
			{
				partGenerated[partIt] = true;
				stats.regeneratedParts++;
			}

	if (isCancelled())
		return std::unexpected("cancelled");

	// whether a corner takes the file's normal: there is one, and its part's follow its faces (partGenerated)
	auto usesFileNormal = [&hasNormal, &partGenerated](const TriangleRef& triangle, const tinyobj::index_t& corner)
	{
		return hasNormal(corner.normal_index) && !(triangle.part < partGenerated.size() && partGenerated[triangle.part]);
	};

	// the faces around the positions of corners whose normals are generated (without one in the file, or of a part whose
	// normals don't follow its faces), which their normals are generated from: every face there, also those with normals
	// of their own, so that a corner without one among corners with one takes its neighborhood's shape
	std::vector<AdjacentFace> adjacentFaces;
	{
		ZoneScopedN("obj::Import::adjacency");

		std::vector<bool> generatedAt;
		for (const auto& triangles : trianglesByMaterial)
			for (const auto& triangle : triangles)
			{
				for (const auto& corner : cornersOf(triangle))
					if (!usesFileNormal(triangle, corner))
					{
						if (generatedAt.empty())
							generatedAt.resize(positionCount);
						generatedAt[corner.vertex_index] = true;
					}
			}

		if (!generatedAt.empty())
		{
			auto forEachFace = [&](auto&& visit)
			{
				for (const auto& triangles : trianglesByMaterial)
					for (const auto& triangle : triangles)
					{
						auto corners = cornersOf(triangle);
						auto faceNormal = faceNormalOf(corners);
						auto area = glm::length(faceNormal);
						if (!std::isfinite(area) || area == 0.0)
							continue;
						for (const auto& corner : corners)
							if (generatedAt[corner.vertex_index])
								visit(triangle, corner, faceNormal);
					}
			};
			adjacentFaceOffsets.resize(positionCount + 1);
			forEachFace([&](const TriangleRef&, const tinyobj::index_t& corner, const glm::dvec3&) { adjacentFaceOffsets[corner.vertex_index]++; });

			uint32_t offset = 0;
			for (auto& count : adjacentFaceOffsets)
				offset += std::exchange(count, offset);

			adjacentFaces.resize(offset);
			auto next = adjacentFaceOffsets;
			forEachFace(
				[&](const TriangleRef& triangle, const tinyobj::index_t& corner, const glm::dvec3& faceNormal)
				{
					adjacentFaces[next[corner.vertex_index]++] =
						AdjacentFace{.normal = glm::vec3(faceNormal), .smoothingGroup = smoothingGroupOf(triangle)};
				});
		}
	}

	// the area weighted sum of the face normals around a corner's position that are in its smoothing group, or for
	// group 0 within the crease angle of its own face
	auto generateNormal = [&](int32_t positionIndex, const glm::dvec3& faceNormal, uint32_t smoothingGroup)
	{
		glm::dvec3 sum(0.0);
		auto faceLength = glm::length(faceNormal);
		for (auto faceIt = adjacentFaceOffsets[positionIndex]; faceIt < adjacentFaceOffsets[positionIndex + 1]; faceIt++)
		{
			const auto& face = adjacentFaces[faceIt];
			if (face.smoothingGroup != smoothingGroup)
				continue;

			glm::dvec3 n(face.normal);
			if (smoothingGroup == 0 && faceLength > 0.0 && glm::dot(n, faceNormal) < kCreaseAngleCos * glm::length(n) * faceLength)
				continue;

			sum += n;
		}
		return sum;
	};

	{
		ZoneScopedN("obj::Import::vertices");

		core::UnorderedMap<VertexKey, uint32_t, VertexKeyHash> vertexIndices;
		vertexIndices.reserve(stats.triangleCount);
		mesh.vertices.reserve(stats.triangleCount); // roughly, for a closed mesh
		mesh.indices.reserve(stats.triangleCount * 3);

		bool firstVertex = true;

		auto addVertex = [&](const tinyobj::index_t& corner, const glm::dvec3& faceNormal, int32_t material, uint32_t smoothingGroup, bool fileNormal) -> uint32_t
		{
			bool fileTexCoord = corner.texcoord_index >= 0 && static_cast<size_t>(corner.texcoord_index) < texCoordCount;

			glm::dvec3 n;
			if (fileNormal)
			{
				n = normal(corner.normal_index);
			}
			else
			{
				n = generateNormal(corner.vertex_index, faceNormal, smoothingGroup);
				if (!(glm::length(n) > 0.0)) // only around degenerate faces
					n = glm::dvec3(0.0, 1.0, 0.0);
			}
			auto unitNormal = glm::vec3(n / glm::length(n));

			VertexKey key{
				.position = corner.vertex_index,
				.normal = fileNormal ? corner.normal_index : -1,
				.texCoord = fileTexCoord ? corner.texcoord_index : -1,
				.material = material,
				.generatedNormal = fileNormal ? std::array<uint32_t, 3>{} : std::bit_cast<std::array<uint32_t, 3>>(unitNormal)};

			auto [it, inserted] = vertexIndices.try_emplace(key, static_cast<uint32_t>(mesh.vertices.size()));
			if (!inserted)
				return it->second;

			auto& vertex = mesh.vertices.emplace_back();

			auto p = position(corner.vertex_index);
			if (!IsFinite(p))
			{
				stats.nonFiniteValues++;
				p = glm::dvec3(0.0);
			}
			auto position32 = glm::vec3(p);
			std::copy_n(glm::value_ptr(position32), 3, vertex.position);

			std::copy_n(glm::value_ptr(unitNormal), 3, vertex.normal);
			if (!fileNormal)
			{
				stats.generatedNormals++;
				if (corner.normal_index >= 0)
					stats.repairedNormals++;
			}

			if (fileTexCoord)
			{
				auto u = attrib.texcoords[2UL * corner.texcoord_index];
				auto v = attrib.texcoords[(2UL * corner.texcoord_index) + 1];
				if (!std::isfinite(u) || !std::isfinite(v))
				{
					stats.nonFiniteValues++;
					u = v = 0.0F;
				}
				vertex.texCoord01[0] = u;
				vertex.texCoord01[1] = 1.0F - v;
			}

			glm::vec4 color(1.0F);
			if (mesh.hasColors && (static_cast<size_t>(corner.vertex_index) * 3) + 2 < attrib.colors.size())
				color = glm::vec4(glm::make_vec3(&attrib.colors[3UL * corner.vertex_index]), 1.0F);
			if (material >= 0)
			{
				const auto& m = mesh.materials[material];
				color = glm::vec4(glm::vec3(color) * m.diffuse, m.dissolve);
			}
			std::copy_n(glm::value_ptr(color), 4, vertex.color);

			if (firstVertex)
			{
				mesh.bounds.SetMin(glm::make_vec3(vertex.position));
				mesh.bounds.SetMax(mesh.bounds.GetMin());
				firstVertex = false;
			}
			else
			{
				mesh.bounds.Merge(glm::make_vec3(vertex.position));
			}

			return it->second;
		};

		for (size_t bucketIt = 0; bucketIt < trianglesByMaterial.size(); bucketIt++)
		{
			auto& triangles = trianglesByMaterial[bucketIt];
			if (triangles.empty())
				continue;

			auto material = bucketIt < mesh.materials.size() ? static_cast<int32_t>(bucketIt) : -1;
			auto& submesh = mesh.submeshes.emplace_back(Submesh{
				.firstIndex = static_cast<uint32_t>(mesh.indices.size()), .indexCount = 0, .material = material});
			// the material is part of the vertex key: its vertices are the ones from here on
			auto firstVertex = static_cast<uint32_t>(mesh.vertices.size());

			for (const auto& triangle : triangles)
			{
				auto corners = cornersOf(triangle);
				auto faceNormal = faceNormalOf(corners);
				auto smoothingGroup = smoothingGroupOf(triangle);

				for (const auto& corner : corners)
					mesh.indices.push_back(addVertex(corner, faceNormal, material, smoothingGroup, usesFileNormal(triangle, corner)));
			}

			submesh.indexCount = static_cast<uint32_t>(mesh.indices.size()) - submesh.firstIndex;

			// a normal or bump map: MikkTSpace tangents (as gltf files without them get), for the vertices of this
			// material, which nothing else shares
			if (material >= 0 && (!mesh.materials[material].normalTexture.empty() || !mesh.materials[material].bumpTexture.empty()))
			{
				std::vector<VertexP3fN3fTa4fT014fC4f> vertices(mesh.vertices.begin() + firstVertex, mesh.vertices.end());
				auto indices = std::span(mesh.indices).subspan(submesh.firstIndex, submesh.indexCount);
				for (auto& index : indices)
					index -= firstVertex;
				auto sources = mesh::GenerateTangents(vertices, indices, 0);
				if (!sources.empty())
				{
					mesh.vertices.resize(firstVertex);
					mesh.vertices.insert(mesh.vertices.end(), vertices.begin(), vertices.end());
					stats.generatedTangents += vertices.size();
				}
				for (auto& index : indices)
					index += firstVertex;
			}

			std::vector<TriangleRef>().swap(triangles);

			if (isCancelled())
				return std::unexpected("cancelled");
		}
	}

	return mesh;
}

std::vector<std::filesystem::path> MaterialFiles(const std::filesystem::path& path)
{
	std::vector<std::filesystem::path> files;

	std::error_code error;
	for (auto it = std::filesystem::directory_iterator(path.parent_path(), error);
		 !error && it != std::filesystem::directory_iterator();
		 it.increment(error))
	{
		auto extension = it->path().extension().string();
		std::ranges::transform(extension, extension.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
		if (extension == ".mtl" && it->is_regular_file(error))
			files.push_back(it->path());
	}

	std::ranges::sort(files);

	return files;
}

std::vector<std::filesystem::path> TextureFiles(const std::filesystem::path& path)
{
	std::vector<std::filesystem::path> files;
	detail::ForEachTextureName(
		path,
		[&files, &path](std::string_view /*keyword*/, std::string_view written)
		{
			std::string name(written);
			std::ranges::replace(name, '\\', '/');
			files.push_back(path.parent_path() / name);
		});

	std::ranges::sort(files);
	files.erase(std::ranges::unique(files).begin(), files.end());

	return files;
}

std::vector<std::filesystem::path> DiffuseTextureFiles(const std::filesystem::path& path)
{
	std::vector<std::filesystem::path> files;
	detail::TextureResolver textures(path.parent_path());
	detail::ForEachTextureName(
		path,
		[&files, &textures](std::string_view keyword, std::string_view name)
		{
			if (keyword != "map_Kd")
				return;
			if (auto resolved = textures.Resolve(std::string(name)))
				files.push_back(std::move(*resolved));
		});

	std::ranges::sort(files);
	files.erase(std::ranges::unique(files).begin(), files.end());

	return files;
}

} // namespace asset::obj
