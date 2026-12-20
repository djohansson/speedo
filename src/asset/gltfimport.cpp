#include "gltfimport.h"
#include "tangents.h"

#include <core/file.h>
#include <core/math.h>
#include <core/profiling.h>
#include <core/utils.h>

#include <algorithm>
#include <cctype>
#include <charconv>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>
#include <mutex>
#include <memory>
#include <numeric>
#include <optional>
#include <ranges>
#include <span>
#include <string_view>
#include <system_error>
#include <tuple>

#include <asset/libraries.h> // cgltf's declarations, and its implementation's jsmn (asset/libraries.cpp)
#include <draco/compression/decode.h>
#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/quaternion.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <meshoptimizer.h>

#include <xxhash.h>

namespace asset::gltf
{

using mesh::Mesh;
using mesh::Submesh;

namespace detail
{

struct DataDeleter
{
	void operator()(cgltf_data* data) const noexcept { cgltf_free(data); }
};
using DataPtr = std::unique_ptr<cgltf_data, DataDeleter>;

[[nodiscard]] std::string_view ToString(cgltf_result result)
{
	switch (result)
	{
	case cgltf_result_success: return "success";
	case cgltf_result_data_too_short: return "data too short";
	case cgltf_result_unknown_format: return "unknown format";
	case cgltf_result_invalid_json: return "invalid json";
	case cgltf_result_invalid_gltf: return "invalid gltf";
	case cgltf_result_invalid_options: return "invalid options";
	case cgltf_result_file_not_found: return "file not found";
	case cgltf_result_io_error: return "io error";
	case cgltf_result_out_of_memory: return "out of memory";
	case cgltf_result_legacy_gltf: return "legacy (glTF 1.0) file";
	default: return "unknown error";
	}
}

// cgltf's file callbacks: the gltf file and its buffers are mapped (core::file::Map) rather than read with stdio, and
// unmapped when cgltf releases them (cgltf_free releases the buffers too, with the callbacks the data was parsed with)
std::mutex gMappedFilesMutex;
core::UnorderedMap<const void*, core::file::MappedFile> gMappedFiles;

cgltf_result ReadMapped(
	const cgltf_memory_options* /*memoryOptions*/, const cgltf_file_options* /*fileOptions*/, const char* path, cgltf_size* size, void** data)
{
	auto file = core::file::Map(std::filesystem::path(path));
	if (!file)
		return file.error() == std::errc::no_such_file_or_directory ? cgltf_result_file_not_found : cgltf_result_io_error;

	// an empty file maps to nothing, which nothing needs to release
	static std::byte gEmpty{};
	*size = file->size();
	*data = file->empty() ? &gEmpty : const_cast<std::byte*>(file->data()); //NOLINT(cppcoreguidelines-pro-type-const-cast) cgltf only reads it
	if (!file->empty())
	{
		std::lock_guard lock(gMappedFilesMutex);
		gMappedFiles.emplace(*data, std::move(*file));
	}
	return cgltf_result_success;
}

void ReleaseMapped(const cgltf_memory_options* /*memoryOptions*/, const cgltf_file_options* /*fileOptions*/, void* data)
{
	core::file::MappedFile file;
	{
		std::lock_guard lock(gMappedFilesMutex);
		if (auto it = gMappedFiles.find(data); it != gMappedFiles.end())
		{
			file = std::move(it->second);
			gMappedFiles.erase(it);
		}
	}
	// unmapped here, outside the lock
}

[[nodiscard]] cgltf_options Options()
{
	cgltf_options options{};
	options.file.read = ReadMapped;
	options.file.release = ReleaseMapped;
	return options;
}

[[nodiscard]] std::expected<DataPtr, std::string> Parse(const std::filesystem::path& path)
{
	cgltf_options options = Options();
	cgltf_data* data = nullptr;
	if (auto result = cgltf_parse_file(&options, path.string().c_str(), &data); result != cgltf_result_success)
		return std::unexpected(std::format("failed to parse {}: {}", path.string(), ToString(result)));
	return DataPtr(data);
}

// a uri as a relative path: percent decoded (gltf uris are percent encoded)
[[nodiscard]] std::filesystem::path UriPath(const char* uri)
{
	std::string decoded(uri);
	decoded.resize(cgltf_decode_uri(decoded.data()));
	return std::filesystem::path(decoded);
}

[[nodiscard]] bool IsDataUri(const char* uri) { return uri != nullptr && std::string_view(uri).starts_with("data:"); }

// the extensions a file may require: those whose data cgltf reads without help, and those that only add material or
// scene data the renderer ignores
[[nodiscard]] bool IsSupportedRequiredExtension(std::string_view name)
{
	return name == "KHR_mesh_quantization" || name == "KHR_texture_transform" || name.starts_with("KHR_materials_") ||
		   name == "KHR_lights_punctual" || name == "KHR_node_visibility" || name == "EXT_mesh_gpu_instancing" ||
		   name == "KHR_texture_basisu" || name == "EXT_texture_webp" || name == "KHR_draco_mesh_compression" ||
		   name == "EXT_meshopt_compression" || name == "KHR_meshopt_compression" || name == "KHR_physics_rigid_bodies" ||
		   name == "KHR_implicit_shapes";
}

// a number or string value of a flat json object (an extension cgltf leaves as json), without its quotes
[[nodiscard]] std::optional<std::string> JsonValue(std::string_view json, std::string_view key)
{
	std::string compact(json);
	std::erase_if(compact, [](unsigned char c) { return std::isspace(c) != 0; });
	auto at = compact.find(std::format("\"{}\":", key));
	if (at == std::string::npos)
		return std::nullopt;
	auto begin = at + key.size() + 3;
	auto end = compact.find_first_of(",}", begin);
	auto value = compact.substr(begin, end == std::string::npos ? std::string::npos : end - begin);
	if (value.size() >= 2 && value.front() == '"' && value.back() == '"')
		value = value.substr(1, value.size() - 2);
	return value;
}

// buffer views compressed with meshopt (EXT_meshopt_compression, which cgltf parses, or KHR_meshopt_compression,
// which it leaves as json), decoded into memory that cgltf owns (cgltf_buffer_view::data, freed with the data). an
// error message if one can't be.
[[nodiscard]] std::optional<std::string> DecodeMeshopt(cgltf_data& data)
{
	for (cgltf_size viewIt = 0; viewIt < data.buffer_views_count; viewIt++)
	{
		auto& view = data.buffer_views[viewIt];
		cgltf_meshopt_compression compression{};
		std::string filter = "NONE";
		if (view.has_meshopt_compression)
		{
			compression = view.meshopt_compression;
		}
		else
		{
			const char* json = nullptr;
			for (cgltf_size extensionIt = 0; extensionIt < view.extensions_count; extensionIt++)
				if (view.extensions[extensionIt].name != nullptr &&
					std::string_view(view.extensions[extensionIt].name) == "KHR_meshopt_compression")
					json = view.extensions[extensionIt].data;
			if (json == nullptr)
				continue;
			auto number = [json](std::string_view key) -> cgltf_size
			{
				auto value = JsonValue(json, key);
				return value ? std::strtoull(value->c_str(), nullptr, 10) : 0;
			};
			auto buffer = number("buffer");
			if (!JsonValue(json, "buffer") || buffer >= data.buffers_count)
				return std::format("buffer view {}: KHR_meshopt_compression without a valid buffer", viewIt);
			compression.buffer = &data.buffers[buffer];
			compression.offset = number("byteOffset");
			compression.size = number("byteLength");
			compression.stride = number("byteStride");
			compression.count = number("count");
			auto mode = JsonValue(json, "mode").value_or("");
			compression.mode = mode == "ATTRIBUTES"  ? cgltf_meshopt_compression_mode_attributes
							 : mode == "TRIANGLES" ? cgltf_meshopt_compression_mode_triangles
							 : mode == "INDICES"   ? cgltf_meshopt_compression_mode_indices
												   : cgltf_meshopt_compression_mode_invalid;
			filter = JsonValue(json, "filter").value_or("NONE");
		}
		switch (compression.filter)
		{
		case cgltf_meshopt_compression_filter_octahedral: filter = "OCTAHEDRAL"; break;
		case cgltf_meshopt_compression_filter_quaternion: filter = "QUATERNION"; break;
		case cgltf_meshopt_compression_filter_exponential: filter = "EXPONENTIAL"; break;
		default: break;
		}

		if (compression.buffer == nullptr || compression.buffer->data == nullptr ||
			compression.offset + compression.size > compression.buffer->size)
			return std::format("buffer view {}: its meshopt compressed buffer isn't loaded", viewIt);

		const auto* source = static_cast<const unsigned char*>(compression.buffer->data) + compression.offset;
		auto size = compression.count * compression.stride;
		std::unique_ptr<void, void (*)(void*)> decoded(std::malloc(std::max<size_t>(size, 1)), std::free);
		int result = -1;
		switch (compression.mode)
		{
		case cgltf_meshopt_compression_mode_attributes:
			result = meshopt_decodeVertexBuffer(decoded.get(), compression.count, compression.stride, source, compression.size);
			break;
		case cgltf_meshopt_compression_mode_triangles:
			result = meshopt_decodeIndexBuffer(decoded.get(), compression.count, compression.stride, source, compression.size);
			break;
		case cgltf_meshopt_compression_mode_indices:
			result = meshopt_decodeIndexSequence(decoded.get(), compression.count, compression.stride, source, compression.size);
			break;
		default: break;
		}
		if (result != 0)
			return std::format("buffer view {}: its meshopt compressed data doesn't decode", viewIt);

		if (filter == "OCTAHEDRAL")
			meshopt_decodeFilterOct(decoded.get(), compression.count, compression.stride);
		else if (filter == "QUATERNION")
			meshopt_decodeFilterQuat(decoded.get(), compression.count, compression.stride);
		else if (filter == "EXPONENTIAL")
			meshopt_decodeFilterExp(decoded.get(), compression.count, compression.stride);
		else if (filter == "COLOR")
			meshopt_decodeFilterColor(decoded.get(), compression.count, compression.stride);
		else if (filter != "NONE")
			return std::format("buffer view {}: meshopt filter {} isn't supported", viewIt, filter);

		view.data = decoded.release();
	}
	return std::nullopt;
}

// a KHR_draco_mesh_compression primitive, decoded: its triangle list, and the values of its attributes, by the accessor
// they replace (as many floats per vertex as the accessor has components, normalized integers as floats in [0, 1])
struct DracoPrimitive
{
	std::vector<uint32_t> indices;
	core::UnorderedMap<const cgltf_accessor*, std::vector<float>> values;
};

[[nodiscard]] std::expected<DracoPrimitive, std::string> DecodeDraco(const cgltf_primitive& primitive, const cgltf_data& data)
{
	const auto& compression = primitive.draco_mesh_compression;
	const auto* bytes = reinterpret_cast<const char*>(cgltf_buffer_view_data(compression.buffer_view));
	if (bytes == nullptr)
		return std::unexpected("its draco compressed buffer isn't loaded");

	draco::DecoderBuffer buffer;
	buffer.Init(bytes, compression.buffer_view->size);
	draco::Decoder decoder;
	auto decoded = decoder.DecodeMeshFromBuffer(&buffer);
	if (!decoded.ok())
		return std::unexpected(std::format("its draco data doesn't decode: {}", decoded.status().error_msg_string()));
	auto mesh = std::move(decoded).value();

	DracoPrimitive result;
	result.indices.reserve(static_cast<size_t>(mesh->num_faces()) * 3);
	for (draco::FaceIndex faceIt(0); faceIt < mesh->num_faces(); ++faceIt)
		for (auto corner : mesh->face(faceIt))
			result.indices.push_back(corner.value());

	// the extension's attributes name the draco attribute ids (which cgltf turns into accessor pointers by index)
	for (cgltf_size attributeIt = 0; attributeIt < primitive.attributes_count; attributeIt++)
	{
		const auto& attribute = primitive.attributes[attributeIt];
		for (cgltf_size dracoIt = 0; dracoIt < compression.attributes_count; dracoIt++)
		{
			const auto& dracoAttribute = compression.attributes[dracoIt];
			if (dracoAttribute.name == nullptr || attribute.name == nullptr || std::string_view(dracoAttribute.name) != attribute.name)
				continue;
			const auto* source = mesh->GetAttributeByUniqueId(static_cast<uint32_t>(dracoAttribute.data - data.accessors));
			if (source == nullptr)
				return std::unexpected(std::format("its draco data has no attribute {}", attribute.name));
			auto components = cgltf_num_components(attribute.data->type);
			auto& values = result.values[attribute.data];
			values.resize(mesh->num_points() * components);
			for (draco::PointIndex pointIt(0); pointIt < mesh->num_points(); ++pointIt)
				source->ConvertValue<float>(source->mapped_index(pointIt), static_cast<int8_t>(components), &values[pointIt.value() * components]);
		}
	}
	return result;
}

// whether KHR_node_visibility hides a node (and so its descendants). cgltf leaves the extension as json.
[[nodiscard]] bool IsHidden(const cgltf_node& node)
{
	for (cgltf_size extensionIt = 0; extensionIt < node.extensions_count; extensionIt++)
	{
		const auto& extension = node.extensions[extensionIt];
		if (extension.name == nullptr || extension.data == nullptr || std::string_view(extension.name) != "KHR_node_visibility")
			continue;

		std::string json(extension.data);
		std::erase_if(json, [](unsigned char c) { return std::isspace(c) != 0; });
		return json.contains("\"visible\":false");
	}
	return false;
}

[[nodiscard]] bool IsFinite(const glm::dvec3& a) { return !glm::any(glm::isnan(a)) && !glm::any(glm::isinf(a)); }

// a vector into a vertex's floats (its first three)
void Store(float* out, const glm::dvec3& v)
{
	auto f = glm::vec3(v);
	std::copy_n(glm::value_ptr(f), 3, out);
}

// a column major 4x4 matrix, as gltf stores them
using Matrix = glm::mat4;

[[nodiscard]] glm::dvec3 TransformPoint(const Matrix& m, const glm::dvec3& p) { return glm::dvec3(glm::dmat4(m) * glm::dvec4(p, 1.0)); }

// the inverse transpose of the upper 3x3 scaled by the determinant (which keeps it finite for singular matrices): its
// cofactor matrix. a negative determinant (a mirroring transform) flips the normals it transforms
[[nodiscard]] glm::dmat3 NormalMatrix(const Matrix& m)
{
	auto a = [&m](int row, int col) { return static_cast<double>(m[col][row]); };
	glm::dmat3 cofactors{};
	for (int row = 0; row < 3; row++)
		for (int col = 0; col < 3; col++)
		{
			auto r0 = (row + 1) % 3;
			auto r1 = (row + 2) % 3;
			auto c0 = (col + 1) % 3;
			auto c1 = (col + 2) % 3;
			cofactors[col][row] = (a(r0, c0) * a(r1, c1)) - (a(r0, c1) * a(r1, c0));
		}
	return cofactors;
}

[[nodiscard]] double Determinant(const Matrix& m) { return glm::determinant(glm::dmat3(m)); }

// EXT_mesh_gpu_instancing: each instance's transform in its node's space, translation * rotation * scale (each
// attribute optional; normalized integer rotations are unpacked by cgltf). nullopt if an attribute can't be read.
[[nodiscard]] std::optional<std::vector<Matrix>> InstanceTransforms(const cgltf_mesh_gpu_instancing& instancing)
{
	if (instancing.attributes_count == 0)
		return std::nullopt;

	auto count = instancing.attributes[0].data->count;
	std::vector<float> translations(count * 3, 0.0F);
	std::vector<float> rotations(count * 4, 0.0F);
	std::vector<float> scales(count * 3, 1.0F);
	for (size_t i = 0; i < count; i++)
		rotations[(4 * i) + 3] = 1.0F;

	for (cgltf_size attributeIt = 0; attributeIt < instancing.attributes_count; attributeIt++)
	{
		const auto& attribute = instancing.attributes[attributeIt];
		std::string_view name = attribute.name != nullptr ? attribute.name : "";
		auto* values = name == "TRANSLATION" ? &translations : name == "ROTATION" ? &rotations : name == "SCALE" ? &scales : nullptr;
		if (values == nullptr)
			continue; // e.g. _FEATURE_ID_0 (EXT_instance_features)
		if (attribute.data->count != count ||
			cgltf_accessor_unpack_floats(attribute.data, values->data(), values->size()) != values->size())
			return std::nullopt;
	}

	std::vector<Matrix> transforms(count);
	for (size_t i = 0; i < count; i++)
	{
		auto q = glm::make_quat(&rotations[4 * i]);
		auto length = glm::length(q);
		q = length > 0.0F ? q / length : glm::identity<glm::quat>();
		transforms[i] = glm::translate(Matrix(1.0F), glm::make_vec3(&translations[3 * i])) * glm::mat4_cast(q) *
						glm::scale(Matrix(1.0F), glm::make_vec3(&scales[3 * i]));
	}
	return transforms;
}

// a camera node's camera, in world space: it looks along its node's -z, with +y up
[[nodiscard]] SceneCamera SceneCameraOf(const cgltf_node& node, const cgltf_data& data)
{
	const auto& camera = *node.camera;

	Matrix world{};
	cgltf_node_transform_world(&node, glm::value_ptr(world));
	auto unit = [](glm::dvec3 v) -> glm::vec3
	{
		auto length = glm::length(v);
		if (!(length > 0.0) || !IsFinite(v))
			return glm::vec3(0.0F);
		return glm::vec3(v / length);
	};

	SceneCamera result{
		.name = camera.name != nullptr ? camera.name
				: node.name != nullptr ? node.name
									   : std::format("camera {}", &camera - data.cameras),
		.position = glm::vec3(world[3]),
		.forward = unit(-glm::dvec3(world[2])),
		.up = unit(glm::dvec3(world[1])),
		.node = static_cast<int32_t>(&node - data.nodes),
		.source = static_cast<uint32_t>(&camera - data.cameras)};
	result.mirrored = glm::determinant(glm::dmat3(world)) < 0.0;
	if (camera.type == cgltf_camera_type_orthographic)
	{
		result.orthographic = true;
		result.ymag = camera.data.orthographic.ymag;
		if (camera.data.orthographic.xmag > 0.0F && camera.data.orthographic.ymag > 0.0F)
			result.aspectRatio = camera.data.orthographic.xmag / camera.data.orthographic.ymag;
		result.znear = camera.data.orthographic.znear;
		result.zfar = camera.data.orthographic.zfar;
	}
	else
	{
		result.yfov = camera.data.perspective.yfov;
		if (camera.data.perspective.has_aspect_ratio != 0 && camera.data.perspective.aspect_ratio > 0.0F)
			result.aspectRatio = camera.data.perspective.aspect_ratio;
		result.znear = camera.data.perspective.znear;
		result.zfar = camera.data.perspective.has_zfar != 0 ? camera.data.perspective.zfar : 0.0F;
	}
	return result;
}

// a light node's light (KHR_lights_punctual), in world space: it shines along its node's -z
[[nodiscard]] SceneLight SceneLightOf(const cgltf_node& node, const cgltf_data& data)
{
	const auto& light = *node.light;

	Matrix world{};
	cgltf_node_transform_world(&node, glm::value_ptr(world));
	auto direction = -glm::dvec3(world[2]);
	auto length = glm::length(direction);

	SceneLight result{
		.name = light.name != nullptr ? light.name : node.name != nullptr ? node.name : std::format("light {}", &light - data.lights),
		.type = light.type == cgltf_light_type_point  ? SceneLight::Type::kPoint
				: light.type == cgltf_light_type_spot ? SceneLight::Type::kSpot
													  : SceneLight::Type::kDirectional,
		.position = glm::vec3(world[3]),
		.color = glm::make_vec3(light.color),
		.intensity = light.intensity,
		.range = light.range,
		.innerConeAngle = light.spot_inner_cone_angle,
		.outerConeAngle = light.spot_outer_cone_angle,
		.source = static_cast<uint32_t>(&light - data.lights)};
	if (length > 0.0 && IsFinite(direction))
		result.direction = glm::vec3(direction / length);
	return result;
}

// by the upper 3x3 only, for directions such as tangents
[[nodiscard]] glm::dvec3 TransformDirection(const Matrix& m, const glm::dvec3& v) { return glm::dmat3(m) * v; }

// KHR_texture_transform as a 2x3 matrix (see TextureRef::transform): offset * rotation * scale, with the rotation as
// the extension defines it (counter-clockwise in uv space, whose v points down)
[[nodiscard]] std::array<float, 6> TransformMatrix(const cgltf_texture_transform& t)
{
	return TextureTransform(glm::make_vec2(t.offset), t.rotation, glm::make_vec2(t.scale));
}

// a gltf sampler as asset's (default: repeat, linear with mipmaps, anisotropic, as the spec suggests for no sampler)
[[nodiscard]] SamplerDesc SamplerOf(const cgltf_sampler* sampler)
{
	SamplerDesc desc{.maxAnisotropy = TextureRef::kDefaultMaxAnisotropy};
	if (sampler == nullptr)
		return desc;

	auto wrap = [](cgltf_int mode)
	{
		switch (mode)
		{
		case 33071: return AddressMode::kClampToEdge; // CLAMP_TO_EDGE
		case 33648: return AddressMode::kMirroredRepeat; // MIRRORED_REPEAT
		default: return AddressMode::kRepeat; // REPEAT
		}
	};
	desc.addressModeU = wrap(sampler->wrap_s);
	desc.addressModeV = wrap(sampler->wrap_t);

	// filters: 9728 NEAREST, 9729 LINEAR, and for min also 9984 NEAREST_MIPMAP_NEAREST, 9985 LINEAR_MIPMAP_NEAREST,
	// 9986 NEAREST_MIPMAP_LINEAR, 9987 LINEAR_MIPMAP_LINEAR. 0 is undefined: linear (with linear mipmaps)
	if (sampler->mag_filter == 9728)
		desc.magFilter = Filter::kNearest;
	switch (sampler->min_filter)
	{
	case 9728: desc.minFilter = Filter::kNearest; desc.maxLod = 0.0F; break; // no mipmaps
	case 9729: desc.maxLod = 0.0F; break;
	case 9984: desc.minFilter = Filter::kNearest; desc.mipmapFilter = Filter::kNearest; break;
	case 9985: desc.mipmapFilter = Filter::kNearest; break;
	case 9986: desc.minFilter = Filter::kNearest; break;
	default: break;
	}
	// anisotropic filtering only where it filters linearly
	if (desc.magFilter != Filter::kLinear || desc.minFilter != Filter::kLinear)
		desc.maxAnisotropy = 1.0F;
	return desc;
}

// the image files of a file's textures: external ones are resolved next to the file, embedded ones (in a buffer view,
// or a data uri) are written to the embedded image directory, once per image
// an embedded image's bytes (in a buffer view, or a base64 data uri) and its mime type, or why they can't be read. the
// buffers must be loaded.
struct EmbeddedBytes
{
	std::vector<std::byte> bytes;
	std::string mimeType;
};

[[nodiscard]] std::expected<EmbeddedBytes, std::string> ReadEmbedded(const cgltf_image& image)
{
	EmbeddedBytes result{.mimeType = image.mime_type != nullptr ? image.mime_type : ""};
	if (image.buffer_view != nullptr)
	{
		const auto* data = reinterpret_cast<const std::byte*>(cgltf_buffer_view_data(image.buffer_view));
		if (data == nullptr)
			return std::unexpected("its buffer isn't loaded");
		result.bytes.assign(data, data + image.buffer_view->size);
		return result;
	}
	if (image.uri != nullptr && IsDataUri(image.uri))
	{
		std::string_view uri(image.uri);
		auto comma = uri.find(',');
		auto header = uri.substr(0, comma);
		if (comma == std::string_view::npos || !header.ends_with(";base64"))
			return std::unexpected("a data uri that isn't base64");
		result.mimeType = header.substr(5, header.size() - 5 - 7); // between "data:" and ";base64"
		auto base64 = uri.substr(comma + 1);
		auto padding = std::ranges::count(base64.substr(base64.size() >= 2 ? base64.size() - 2 : 0), '=');
		auto size = ((base64.size() / 4) * 3) - static_cast<size_t>(padding);
		cgltf_options options{};
		void* out = nullptr;
		if (cgltf_load_buffer_base64(&options, size, base64.data(), &out) != cgltf_result_success)
			return std::unexpected("its data uri doesn't decode");
		std::unique_ptr<void, void (*)(void*)> decoded(out, std::free);
		result.bytes.assign(static_cast<const std::byte*>(out), static_cast<const std::byte*>(out) + size);
		return result;
	}
	return std::unexpected("it is neither in a buffer view nor a data uri");
}

// the image file of each texture, or for an image the gltf file embeds, the gltf file and the image's index (see
// TextureRef::embeddedImage), which the texture loader reads it from (see EmbeddedImage)
class Images
{
public:
	struct Resolved
	{
		std::filesystem::path path; // empty if it can't be loaded
		std::optional<uint32_t> embeddedImage;
	};

	Images(const cgltf_data& data, const std::filesystem::path& path, mesh::Stats& stats)
		: myData(data)
		, myPath(path)
		, myBaseDir(path.parent_path())
		, myStats(stats)
		, myResolved(data.images_count)
		, myErrors(data.images_count)
	{}

	// a texture's image, or an empty path (counted as missing) if it has none that can be loaded
	[[nodiscard]] Resolved Resolve(const cgltf_texture_view& view, std::string_view material)
	{
		const auto* texture = view.texture;
		if (texture == nullptr)
			return {};

		// its plain image if it has one (a fallback for the extensions'), else its KTX2 (KHR_texture_basisu) or WebP
		// (EXT_texture_webp) image, which image::Import decodes too
		const auto* image = texture->image != nullptr ? texture->image : texture->basisu_image != nullptr ? texture->basisu_image : texture->webp_image;
		if (image == nullptr)
		{
			Missing(material, "the texture has no image");
			return {};
		}

		auto index = static_cast<size_t>(image - myData.images);
		if (!myResolved[index])
			myResolved[index] = InternalResolve(*image, index);
		if (myResolved[index]->path.empty())
			Missing(material, myErrors[index]);
		return *myResolved[index];
	}

private:
	void Missing(std::string_view material, std::string_view why)
	{
		myStats.missingTextures++;
		myStats.warnings.emplace_back(std::format("material {}: texture not loaded: {}", material, why));
	}

	[[nodiscard]] Resolved InternalResolve(const cgltf_image& image, size_t index)
	{
		auto& error = myErrors[index];

		if (image.uri != nullptr && !IsDataUri(image.uri))
		{
			auto path = myBaseDir / UriPath(image.uri);
			if (std::error_code ec; !std::filesystem::is_regular_file(path, ec))
			{
				error = std::format("{} not found", path.string());
				return {};
			}
			return {.path = path};
		}

		// embedded: readable, and of a type image::Import decodes
		auto embedded = ReadEmbedded(image);
		if (!embedded)
		{
			error = embedded.error();
			return {};
		}
		static constexpr std::array<std::string_view, 4> kMimeTypes{"image/png", "image/jpeg", "image/webp", "image/ktx2"};
		if (!std::ranges::contains(kMimeTypes, embedded->mimeType))
		{
			error = std::format("embedded {} images aren't supported", embedded->mimeType.empty() ? "untyped" : embedded->mimeType);
			return {};
		}
		return {.path = myPath, .embeddedImage = static_cast<uint32_t>(index)};
	}

	const cgltf_data& myData;
	std::filesystem::path myPath;
	std::filesystem::path myBaseDir;
	mesh::Stats& myStats;
	std::vector<std::optional<Resolved>> myResolved;
	std::vector<std::string> myErrors;
};

// an unsigned integer of a component type an index can have
[[nodiscard]] std::optional<uint32_t> ReadIndexComponent(const uint8_t* data, cgltf_component_type type)
{
	switch (type)
	{
	case cgltf_component_type_r_8u: return *data;
	case cgltf_component_type_r_16u:
	{
		uint16_t value = 0;
		std::memcpy(&value, data, sizeof(value));
		return value;
	}
	case cgltf_component_type_r_32u:
	{
		uint32_t value = 0;
		std::memcpy(&value, data, sizeof(value));
		return value;
	}
	default: return std::nullopt;
	}
}

// reads an index accessor, sparse ones too (cgltf_accessor_unpack_indices doesn't apply them): the base values (zeros
// without a buffer view), then the sparse ones replacing them. read as integers, which the float path would round
// above 2^24.
[[nodiscard]] bool ReadIndices(const cgltf_accessor& accessor, std::span<uint32_t> out)
{
	if (!accessor.is_sparse)
		return cgltf_accessor_unpack_indices(&accessor, out.data(), sizeof(uint32_t), out.size()) == out.size();

	// cgltf_accessor_read_index refuses sparse accessors (it returns 0), so the base values are read here
	if (accessor.buffer_view != nullptr)
	{
		const auto* base = static_cast<const uint8_t*>(cgltf_buffer_view_data(accessor.buffer_view));
		if (base == nullptr)
			return false;
		base += accessor.offset;
		for (size_t i = 0; i < out.size(); i++)
		{
			auto value = ReadIndexComponent(base + (i * accessor.stride), accessor.component_type);
			if (!value)
				return false;
			out[i] = *value;
		}
	}
	else
	{
		std::ranges::fill(out, 0U);
	}

	const auto& sparse = accessor.sparse;
	const auto* indices = static_cast<const uint8_t*>(cgltf_buffer_view_data(sparse.indices_buffer_view));
	const auto* values = static_cast<const uint8_t*>(cgltf_buffer_view_data(sparse.values_buffer_view));
	if (indices == nullptr || values == nullptr)
		return false;
	indices += sparse.indices_byte_offset;
	values += sparse.values_byte_offset;

	auto indexSize = cgltf_component_size(sparse.indices_component_type);
	auto valueSize = cgltf_component_size(accessor.component_type);
	for (size_t i = 0; i < sparse.count; i++)
	{
		auto element = ReadIndexComponent(indices + (i * indexSize), sparse.indices_component_type);
		auto value = ReadIndexComponent(values + (i * valueSize), accessor.component_type);
		if (!element || !value || *element >= out.size())
			return false;
		out[*element] = *value;
	}
	return true;
}

// a triangle primitive's elements (a list, a strip or a fan) as a triangle list, a strip's odd triangles turned to keep its
// winding; none for lines and points
[[nodiscard]] std::vector<std::array<uint32_t, 3>> TriangleList(cgltf_primitive_type type, std::span<const uint32_t> elements)
{
	std::vector<std::array<uint32_t, 3>> triangles;
	switch (type)
	{
	case cgltf_primitive_type_triangles:
		for (size_t i = 0; i + 2 < elements.size(); i += 3)
			triangles.push_back({elements[i], elements[i + 1], elements[i + 2]});
		break;
	case cgltf_primitive_type_triangle_strip:
		for (size_t i = 0; i + 2 < elements.size(); i++)
			triangles.push_back(i % 2 == 0 ? std::array{elements[i], elements[i + 1], elements[i + 2]}
										   : std::array{elements[i + 1], elements[i], elements[i + 2]});
		break;
	case cgltf_primitive_type_triangle_fan:
		for (size_t i = 1; i + 1 < elements.size(); i++)
			triangles.push_back({elements[0], elements[i], elements[i + 1]});
		break;
	default: break;
	}
	return triangles;
}

// a triangle primitive's positions and triangle list, read as the drawn ones are (draco decoded, sparse indices applied),
// without its morph targets: a mesh collider's (KHR_physics_rigid_bodies' geometry.node)
struct PrimitiveTriangles
{
	std::vector<glm::vec3> positions;
	std::vector<std::array<uint32_t, 3>> triangles;
};

[[nodiscard]] std::expected<PrimitiveTriangles, std::string>
TrianglesOf(const cgltf_primitive& primitive, const cgltf_data& data)
{
	if (primitive.type != cgltf_primitive_type_triangles && primitive.type != cgltf_primitive_type_triangle_strip &&
		primitive.type != cgltf_primitive_type_triangle_fan)
		return std::unexpected("not made of triangles");
	const cgltf_accessor* positions = nullptr;
	for (cgltf_size attributeIt = 0; attributeIt < primitive.attributes_count; attributeIt++)
	{
		const auto& attribute = primitive.attributes[attributeIt];
		if (attribute.type == cgltf_attribute_type_position && attribute.index == 0)
			positions = attribute.data;
	}
	if (positions == nullptr || positions->type != cgltf_type_vec3)
		return std::unexpected("no positions");

	std::vector<float> values;
	std::vector<uint32_t> elements;
	if (primitive.has_draco_mesh_compression != 0)
	{
		auto decoded = DecodeDraco(primitive, data);
		if (!decoded)
			return std::unexpected(decoded.error());
		auto found = decoded->values.find(positions);
		if (found == decoded->values.end() || found->second.size() != positions->count * 3)
			return std::unexpected("its positions can't be decoded");
		values = std::move(found->second);
		elements = std::move(decoded->indices);
	}
	else
	{
		values.resize(positions->count * 3);
		if (cgltf_accessor_unpack_floats(positions, values.data(), values.size()) != values.size())
			return std::unexpected("its positions can't be read");
		if (primitive.indices != nullptr)
		{
			elements.resize(primitive.indices->count);
			if (!ReadIndices(*primitive.indices, elements))
				return std::unexpected("its indices can't be read");
		}
		else
		{
			elements.resize(positions->count);
			std::ranges::iota(elements, 0U);
		}
	}
	if (std::ranges::any_of(elements, [count = positions->count](uint32_t element) { return element >= count; }))
		return std::unexpected("an index is past its positions");

	PrimitiveTriangles result;
	result.positions.reserve(positions->count);
	for (size_t vertexIt = 0; vertexIt < positions->count; vertexIt++)
		result.positions.push_back(glm::make_vec3(&values[vertexIt * 3]));
	result.triangles = TriangleList(primitive.type, elements);
	return result;
}

// a node's transform taken apart: where it is, how it is turned, and its scale along its axes (negative along one where it
// mirrors), assuming no shear
struct Placement
{
	glm::vec3 position{0.0F};
	glm::quat rotation = glm::identity<glm::quat>();
	glm::vec3 scale{1.0F};
};

[[nodiscard]] Placement PlacementOf(const Matrix& matrix)
{
	Placement placement;
	placement.position = glm::vec3(matrix[3]);
	glm::mat3 axes(matrix);
	for (glm::length_t axis = 0; axis < 3; axis++)
	{
		placement.scale[axis] = glm::length(axes[axis]);
		if (placement.scale[axis] > 0.0F)
			axes[axis] /= placement.scale[axis];
	}
	if (glm::determinant(axes) < 0.0F)
	{
		placement.scale.x = -placement.scale.x;
		axes[0] = -axes[0];
	}
	placement.rotation = glm::normalize(glm::quat_cast(axes));
	return placement;
}

// KHR_physics_rigid_bodies and KHR_implicit_shapes (cgltf leaves them as json): an extension's json, null if there is none
[[nodiscard]] const char* ExtensionJson(const cgltf_extension* extensions, cgltf_size count, std::string_view name)
{
	for (cgltf_size extensionIt = 0; extensionIt < count; extensionIt++)
		if (extensions[extensionIt].name != nullptr && extensions[extensionIt].name == name)
			return extensions[extensionIt].data;
	return nullptr;
}

[[nodiscard]] std::optional<float> FloatOf(const libraries::Json::Value& value)
{
	auto number = value.Number();
	return number ? std::optional(static_cast<float>(*number)) : std::nullopt;
}

// an array of numbers as a vector of its length
template <glm::length_t Length>
[[nodiscard]] std::optional<glm::vec<Length, float>> VecOf(const libraries::Json::Value& value)
{
	auto elements = value.Elements();
	if (elements.size() != Length)
		return std::nullopt;
	glm::vec<Length, float> vector(0.0F);
	for (glm::length_t elementIt = 0; elementIt < Length; elementIt++)
	{
		auto number = FloatOf(elements[elementIt]);
		if (!number)
			return std::nullopt;
		vector[elementIt] = *number;
	}
	return vector;
}

// a quaternion as gltf writes them: x, y, z, w
[[nodiscard]] std::optional<glm::quat> QuatOf(const libraries::Json::Value& value)
{
	auto xyzw = VecOf<4>(value);
	if (!xyzw)
		return std::nullopt;
	return glm::normalize(glm::quat(xyzw->w, xyzw->x, xyzw->y, xyzw->z));
}

// KHR_implicit_shapes' shapes, by index: none where a shape's type isn't one of the extension's or its values are degenerate
[[nodiscard]] std::vector<std::optional<physics::Shape>> ImplicitShapes(const cgltf_data& data)
{
	std::vector<std::optional<physics::Shape>> shapes;
	const char* text = ExtensionJson(data.data_extensions, data.data_extensions_count, "KHR_implicit_shapes");
	if (text == nullptr)
		return shapes;
	libraries::Json json(text);
	for (const auto& value : json.Root()["shapes"].Elements())
	{
		auto& shape = shapes.emplace_back();
		auto type = value["type"].String().value_or("");
		auto own = value[type];
		auto number = [&own](std::string_view key, float fallback) { return FloatOf(own[key]).value_or(fallback); };
		auto bothRadii = [&](auto rounded) -> std::optional<physics::Shape>
		{
			rounded.height = number("height", rounded.height);
			rounded.radiusBottom = number("radiusBottom", rounded.radiusBottom);
			rounded.radiusTop = number("radiusTop", rounded.radiusTop);
			if (!(rounded.height > 0.0F) || !(rounded.radiusBottom >= 0.0F) || !(rounded.radiusTop >= 0.0F) ||
				std::max(rounded.radiusBottom, rounded.radiusTop) <= 0.0F)
				return std::nullopt;
			return rounded;
		};
		if (type == "sphere")
		{
			physics::Sphere sphere{.radius = number("radius", physics::Sphere{}.radius)};
			if (sphere.radius > 0.0F)
				shape = sphere;
		}
		else if (type == "box")
		{
			physics::Box box{.size = VecOf<3>(own["size"]).value_or(physics::Box{}.size)};
			if (glm::all(glm::greaterThan(box.size, glm::vec3(0.0F))))
				shape = box;
		}
		else if (type == "capsule")
		{
			shape = bothRadii(physics::Capsule{});
		}
		else if (type == "cylinder")
		{
			shape = bothRadii(physics::Cylinder{});
		}
		else if (type == "plane")
		{
			physics::Plane plane{
				.sizeX = FloatOf(own["sizeX"]),
				.sizeZ = FloatOf(own["sizeZ"]),
				.doubleSided = own["doubleSided"].Bool().value_or(false),
			};
			if (plane.sizeX.value_or(1.0F) > 0.0F && plane.sizeZ.value_or(1.0F) > 0.0F)
				shape = plane;
		}
	}
	return shapes;
}

[[nodiscard]] std::optional<physics::Combine> CombineOf(const libraries::Json::Value& value)
{
	auto text = value.String();
	if (text == "average")
		return physics::Combine::kAverage;
	if (text == "minimum")
		return physics::Combine::kMinimum;
	if (text == "maximum")
		return physics::Combine::kMaximum;
	if (text == "multiply")
		return physics::Combine::kMultiply;
	return std::nullopt;
}

// KHR_physics_rigid_bodies' materials, by index
[[nodiscard]] std::vector<physics::Material> PhysicsMaterials(const cgltf_data& data)
{
	std::vector<physics::Material> materials;
	const char* text = ExtensionJson(data.data_extensions, data.data_extensions_count, "KHR_physics_rigid_bodies");
	if (text == nullptr)
		return materials;
	libraries::Json json(text);
	for (const auto& value : json.Root()["physicsMaterials"].Elements())
	{
		physics::Material material;
		material.staticFriction = FloatOf(value["staticFriction"]).value_or(material.staticFriction);
		material.dynamicFriction = FloatOf(value["dynamicFriction"]).value_or(material.dynamicFriction);
		material.restitution = FloatOf(value["restitution"]).value_or(material.restitution);
		material.frictionCombine = CombineOf(value["frictionCombine"]);
		material.restitutionCombine = CombineOf(value["restitutionCombine"]);
		materials.push_back(material);
	}
	return materials;
}

// KHR_physics_rigid_bodies' joints' definitions, by index: their limits, none where one is unreadable (neither or both of
// its axes' kinds, an axis past z), and whether they have drives, which aren't read
struct JointDefinition
{
	std::optional<std::vector<physics::JointLimit>> limits;
	bool drives = false;
};

[[nodiscard]] std::vector<JointDefinition> PhysicsJoints(const cgltf_data& data)
{
	std::vector<JointDefinition> joints;
	const char* text = ExtensionJson(data.data_extensions, data.data_extensions_count, "KHR_physics_rigid_bodies");
	if (text == nullptr)
		return joints;
	libraries::Json json(text);
	for (const auto& value : json.Root()["physicsJoints"].Elements())
	{
		auto& joint = joints.emplace_back();
		joint.drives = !value["drives"].Elements().empty();
		auto& limits = joint.limits.emplace();
		// the axes as bits, none where one is unreadable
		auto axesOf = [](const libraries::Json::Value& axes) -> std::optional<uint8_t>
		{
			uint8_t bits = 0;
			for (const auto& axis : axes.Elements())
			{
				auto number = axis.Number();
				if (!number || (*number != 0.0 && *number != 1.0 && *number != 2.0))
					return std::nullopt;
				bits |= static_cast<uint8_t>(1U << static_cast<uint32_t>(*number));
			}
			return bits;
		};
		for (const auto& entry : value["limits"].Elements())
		{
			auto linear = axesOf(entry["linearAxes"]);
			auto angular = axesOf(entry["angularAxes"]);
			if (!linear || !angular || (*linear == 0) == (*angular == 0))
			{
				joint.limits.reset();
				break;
			}
			limits.push_back(physics::JointLimit{
				.linearAxes = *linear,
				.angularAxes = *angular,
				.min = FloatOf(entry["min"]),
				.max = FloatOf(entry["max"]),
				.stiffness = FloatOf(entry["stiffness"]),
				.damping = FloatOf(entry["damping"]).value_or(0.0F),
			});
		}
	}
	return joints;
}

// a node's KHR_physics_rigid_bodies: its motion, and its collider's geometry (an implicit shape, or a node's meshes) and
// material
struct NodePhysics
{
	std::optional<physics::Motion> motion;
	bool collider = false;
	std::optional<uint32_t> shape;
	std::optional<uint32_t> geometryNode;
	bool convexHull = false;
	std::optional<uint32_t> material;
	// its joint: its connected node, its definition (into PhysicsJoints'), whether the joined bodies collide
	std::optional<uint32_t> connectedNode;
	std::optional<uint32_t> joint;
	bool enableCollision = false;
	bool unread = false; // a trigger or a collision filter, which aren't read yet
};

[[nodiscard]] NodePhysics NodePhysicsOf(const cgltf_node& node)
{
	NodePhysics result;
	const char* text = ExtensionJson(node.extensions, node.extensions_count, "KHR_physics_rigid_bodies");
	if (text == nullptr)
		return result;
	libraries::Json json(text);
	auto root = json.Root();
	auto index = [](const libraries::Json::Value& value) -> std::optional<uint32_t>
	{
		auto number = value.Number();
		if (!number || *number < 0.0 || *number != std::floor(*number) || *number > std::numeric_limits<uint32_t>::max())
			return std::nullopt;
		return static_cast<uint32_t>(*number);
	};
	if (auto motion = root["motion"]; motion.IsObject())
	{
		auto& out = result.motion.emplace();
		out.kinematic = motion["isKinematic"].Bool().value_or(false);
		out.mass = FloatOf(motion["mass"]);
		out.centerOfMass = VecOf<3>(motion["centerOfMass"]);
		out.inertiaDiagonal = VecOf<3>(motion["inertiaDiagonal"]);
		out.inertiaOrientation = QuatOf(motion["inertiaOrientation"]);
		out.linearVelocity = VecOf<3>(motion["linearVelocity"]).value_or(out.linearVelocity);
		out.angularVelocity = VecOf<3>(motion["angularVelocity"]).value_or(out.angularVelocity);
		out.gravityFactor = FloatOf(motion["gravityFactor"]).value_or(out.gravityFactor);
	}
	if (auto collider = root["collider"]; collider.IsObject())
	{
		result.collider = true;
		auto geometry = collider["geometry"];
		result.shape = index(geometry["shape"]);
		result.geometryNode = index(geometry["node"]);
		result.convexHull = geometry["convexHull"].Bool().value_or(false);
		result.material = index(collider["physicsMaterial"]);
		result.unread |= static_cast<bool>(collider["collisionFilter"]);
	}
	if (auto joint = root["joint"]; joint.IsObject())
	{
		result.connectedNode = index(joint["connectedNode"]);
		result.joint = index(joint["joint"]);
		result.enableCollision = joint["enableCollision"].Bool().value_or(false);
	}
	result.unread |= static_cast<bool>(root["trigger"]);
	return result;
}

// a primitive's triangles, before they are put in the mesh's material order
struct Part
{
	int32_t material = -1;
	PrimitiveTopology topology = PrimitiveTopology::kTriangleList;
	// its instances (see mesh::Submesh::firstInstance): 0, the identity, for parts whose vertices are in world space
	uint32_t firstInstance = 0;
	uint32_t instanceCount = 1;
	uint32_t mirroredInstanceCount = 0;
	int32_t skin = -1; // see mesh::Submesh::skin
	// animated morph targets (see mesh::Submesh::morphTargetCount): a row of morphTargets deltas per vertex
	uint32_t morphTargets = 0;
	uint32_t morphWeightBase = 0;
	std::vector<VertexP3fN3fTa4fT014fC4f> vertices;
	std::vector<SkinVertex> skinVertices; // parallel to vertices if skinned, else empty
	std::vector<MorphDelta> morphDeltas; // morphTargets per vertex, if any
	std::vector<uint32_t> indices;
};

// MikkTSpace tangents for a triangle part (see mesh::GenerateTangents), keeping its skin vertices and morph deltas
// with their vertices. returns how many vertices it has after, or 0 if MikkTSpace failed.
size_t GenerateTangents(Part& part, uint32_t texCoordSet)
{
	auto sources = mesh::GenerateTangents(part.vertices, part.indices, texCoordSet);
	if (sources.empty())
		return 0;

	if (!part.skinVertices.empty())
	{
		std::vector<SkinVertex> skinVertices;
		skinVertices.reserve(sources.size());
		for (auto source : sources)
			skinVertices.push_back(part.skinVertices[source]);
		part.skinVertices = std::move(skinVertices);
	}
	if (part.morphTargets > 0)
	{
		std::vector<MorphDelta> morphDeltas;
		morphDeltas.reserve(sources.size() * part.morphTargets);
		for (auto source : sources)
			std::ranges::copy(
				std::span(part.morphDeltas).subspan(static_cast<size_t>(source) * part.morphTargets, part.morphTargets),
				std::back_inserter(morphDeltas));
		part.morphDeltas = std::move(morphDeltas);
	}
	return part.vertices.size();
}

// what a KHR_animation_pointer pointer targets, of what the renderer can apply
struct ParsedPointer
{
	enum class Kind : uint8_t
	{
		kNone, // not one of those
		kNodeTranslation,
		kNodeRotation,
		kNodeScale,
		kNodeWeights,
		kNodeVisibility,
		kMaterial, // property: a MaterialProperty
		kTextureOffset, // property: a MaterialTexture
		kTextureRotation,
		kTextureScale,
		kLight, // property: a LightProperty
		kCamera, // property: a CameraProperty
	};

	Kind kind = Kind::kNone;
	uint32_t index = 0; // the node, material, light or camera
	uint16_t property = 0;
	int32_t target = -1; // its ScenePointerTarget, for the material and texture ones
};

// the material properties' pointers below /materials/<index>/
constexpr std::array<std::pair<std::string_view, MaterialProperty>, 29> kMaterialPointers{{
	{"extensions/KHR_materials_emissive_strength/emissiveStrength", MaterialProperty::kEmissiveStrength},
	{"extensions/KHR_materials_anisotropy/anisotropyRotation", MaterialProperty::kAnisotropyRotation},
	{"pbrMetallicRoughness/baseColorFactor", MaterialProperty::kBaseColor},
	{"pbrMetallicRoughness/metallicFactor", MaterialProperty::kMetallic},
	{"pbrMetallicRoughness/roughnessFactor", MaterialProperty::kRoughness},
	{"emissiveFactor", MaterialProperty::kEmissive},
	{"alphaCutoff", MaterialProperty::kAlphaCutoff},
	{"normalTexture/scale", MaterialProperty::kNormalScale},
	{"occlusionTexture/strength", MaterialProperty::kOcclusionStrength},
	{"extensions/KHR_materials_specular/specularFactor", MaterialProperty::kSpecular},
	{"extensions/KHR_materials_specular/specularColorFactor", MaterialProperty::kSpecularColor},
	{"extensions/KHR_materials_ior/ior", MaterialProperty::kIor},
	{"extensions/KHR_materials_clearcoat/clearcoatFactor", MaterialProperty::kClearcoat},
	{"extensions/KHR_materials_clearcoat/clearcoatRoughnessFactor", MaterialProperty::kClearcoatRoughness},
	{"extensions/KHR_materials_clearcoat/clearcoatNormalTexture/scale", MaterialProperty::kClearcoatNormalScale},
	{"extensions/KHR_materials_sheen/sheenColorFactor", MaterialProperty::kSheenColor},
	{"extensions/KHR_materials_sheen/sheenRoughnessFactor", MaterialProperty::kSheenRoughness},
	{"extensions/KHR_materials_transmission/transmissionFactor", MaterialProperty::kTransmission},
	{"extensions/KHR_materials_volume/thicknessFactor", MaterialProperty::kThickness},
	{"extensions/KHR_materials_volume/attenuationColor", MaterialProperty::kAttenuationColor},
	{"extensions/KHR_materials_volume/attenuationDistance", MaterialProperty::kAttenuationDistance},
	{"extensions/KHR_materials_dispersion/dispersion", MaterialProperty::kDispersion},
	{"extensions/KHR_materials_anisotropy/anisotropyStrength", MaterialProperty::kAnisotropy},
	{"extensions/KHR_materials_iridescence/iridescenceFactor", MaterialProperty::kIridescence},
	{"extensions/KHR_materials_iridescence/iridescenceIor", MaterialProperty::kIridescenceIor},
	{"extensions/KHR_materials_iridescence/iridescenceThicknessMinimum", MaterialProperty::kIridescenceThicknessMin},
	{"extensions/KHR_materials_iridescence/iridescenceThicknessMaximum", MaterialProperty::kIridescenceThicknessMax},
	{"extensions/KHR_materials_diffuse_transmission/diffuseTransmissionFactor", MaterialProperty::kDiffuseTransmission},
	{"extensions/KHR_materials_diffuse_transmission/diffuseTransmissionColorFactor", MaterialProperty::kDiffuseTransmissionColor},
}};

// a light's or camera's value as the file has it
[[nodiscard]] std::vector<float> LightPropertyRest(const cgltf_light& light, LightProperty property)
{
	switch (property)
	{
	case LightProperty::kColor: return {light.color[0], light.color[1], light.color[2]};
	case LightProperty::kIntensity: return {light.intensity};
	case LightProperty::kRange: return {light.range};
	case LightProperty::kInnerConeAngle: return {light.spot_inner_cone_angle};
	case LightProperty::kOuterConeAngle: return {light.spot_outer_cone_angle};
	}
	return {};
}

[[nodiscard]] std::vector<float> CameraPropertyRest(const cgltf_camera& camera, CameraProperty property)
{
	bool orthographic = camera.type == cgltf_camera_type_orthographic;
	const auto& perspective = camera.data.perspective;
	const auto& ortho = camera.data.orthographic;
	switch (property)
	{
	case CameraProperty::kYfov: return {orthographic ? 0.0F : perspective.yfov};
	case CameraProperty::kAspectRatio: return {!orthographic && perspective.has_aspect_ratio ? perspective.aspect_ratio : 0.0F};
	case CameraProperty::kZnear: return {orthographic ? ortho.znear : perspective.znear};
	case CameraProperty::kZfar: return {orthographic ? ortho.zfar : (perspective.has_zfar ? perspective.zfar : 0.0F)};
	case CameraProperty::kXmag: return {orthographic ? ortho.xmag : 0.0F};
	case CameraProperty::kYmag: return {orthographic ? ortho.ymag : 0.0F};
	}
	return {};
}

// the material textures' pointers below /materials/<index>/, before /extensions/KHR_texture_transform/...
constexpr std::array<std::pair<std::string_view, MaterialTexture>, 19> kTexturePointers{{
	{"pbrMetallicRoughness/baseColorTexture", MaterialTexture::kBaseColor},
	{"pbrMetallicRoughness/metallicRoughnessTexture", MaterialTexture::kMetallicRoughness},
	{"normalTexture", MaterialTexture::kNormal},
	{"occlusionTexture", MaterialTexture::kOcclusion},
	{"emissiveTexture", MaterialTexture::kEmissive},
	{"extensions/KHR_materials_specular/specularTexture", MaterialTexture::kSpecular},
	{"extensions/KHR_materials_specular/specularColorTexture", MaterialTexture::kSpecularColor},
	{"extensions/KHR_materials_clearcoat/clearcoatTexture", MaterialTexture::kClearcoat},
	{"extensions/KHR_materials_clearcoat/clearcoatRoughnessTexture", MaterialTexture::kClearcoatRoughness},
	{"extensions/KHR_materials_clearcoat/clearcoatNormalTexture", MaterialTexture::kClearcoatNormal},
	{"extensions/KHR_materials_sheen/sheenColorTexture", MaterialTexture::kSheenColor},
	{"extensions/KHR_materials_sheen/sheenRoughnessTexture", MaterialTexture::kSheenRoughness},
	{"extensions/KHR_materials_transmission/transmissionTexture", MaterialTexture::kTransmission},
	{"extensions/KHR_materials_volume/thicknessTexture", MaterialTexture::kThickness},
	{"extensions/KHR_materials_anisotropy/anisotropyTexture", MaterialTexture::kAnisotropy},
	{"extensions/KHR_materials_iridescence/iridescenceTexture", MaterialTexture::kIridescence},
	{"extensions/KHR_materials_iridescence/iridescenceThicknessTexture", MaterialTexture::kIridescenceThickness},
	{"extensions/KHR_materials_diffuse_transmission/diffuseTransmissionTexture", MaterialTexture::kDiffuseTransmission},
	{"extensions/KHR_materials_diffuse_transmission/diffuseTransmissionColorTexture", MaterialTexture::kDiffuseTransmissionColor},
}};

[[nodiscard]] ParsedPointer ParsePointer(std::string_view pointer, const cgltf_data& data)
{
	// its segments, unescaped
	std::vector<std::string> segments;
	for (size_t begin = 0; begin <= pointer.size();)
	{
		auto end = std::min(pointer.find('/', begin), pointer.size());
		std::string segment(pointer.substr(begin, end - begin));
		for (size_t at = 0; (at = segment.find('~', at)) != std::string::npos && at + 1 < segment.size(); at++)
			segment.replace(at, 2, segment[at + 1] == '1' ? "/" : "~");
		segments.push_back(std::move(segment));
		begin = end + 1;
	}
	if (segments.size() < 4 || !segments[0].empty())
		return {};
	using Kind = ParsedPointer::Kind;
	// KHR_lights_punctual's lights: /extensions/KHR_lights_punctual/lights/<index>/...
	if (segments.size() >= 6 && segments[1] == "extensions" && segments[2] == "KHR_lights_punctual" && segments[3] == "lights")
	{
		uint32_t light = 0;
		if (auto [end, error] = std::from_chars(segments[4].data(), segments[4].data() + segments[4].size(), light);
			error != std::errc{} || end != segments[4].data() + segments[4].size() || light >= data.lights_count)
			return {};
		std::string property;
		for (size_t segmentIt = 5; segmentIt < segments.size(); segmentIt++)
			property += (segmentIt > 5 ? "/" : "") + segments[segmentIt];
		for (auto [path, value] : std::array{
				 std::pair{std::string_view("color"), LightProperty::kColor},
				 std::pair{std::string_view("intensity"), LightProperty::kIntensity},
				 std::pair{std::string_view("range"), LightProperty::kRange},
				 std::pair{std::string_view("spot/innerConeAngle"), LightProperty::kInnerConeAngle},
				 std::pair{std::string_view("spot/outerConeAngle"), LightProperty::kOuterConeAngle}})
			if (property == path)
				return {.kind = Kind::kLight, .index = light, .property = std::to_underlying(value)};
		return {};
	}
	uint32_t index = 0;
	if (auto [end, error] = std::from_chars(segments[2].data(), segments[2].data() + segments[2].size(), index);
		error != std::errc{} || end != segments[2].data() + segments[2].size())
		return {};
	std::string rest;
	for (size_t segmentIt = 3; segmentIt < segments.size(); segmentIt++)
		rest += (segmentIt > 3 ? "/" : "") + segments[segmentIt];

	if (segments[1] == "nodes" && index < data.nodes_count)
	{
		auto kind = rest == "translation" ? Kind::kNodeTranslation
				  : rest == "rotation"    ? Kind::kNodeRotation
				  : rest == "scale"       ? Kind::kNodeScale
				  : rest == "weights"     ? Kind::kNodeWeights
				  : rest == "extensions/KHR_node_visibility/visible" ? Kind::kNodeVisibility
																	   : Kind::kNone;
		return {.kind = kind, .index = index};
	}
	if (segments[1] == "cameras" && index < data.cameras_count)
	{
		for (auto [path, property] : std::array{
				 std::pair{std::string_view("perspective/yfov"), CameraProperty::kYfov},
				 std::pair{std::string_view("perspective/aspectRatio"), CameraProperty::kAspectRatio},
				 std::pair{std::string_view("perspective/znear"), CameraProperty::kZnear},
				 std::pair{std::string_view("perspective/zfar"), CameraProperty::kZfar},
				 std::pair{std::string_view("orthographic/xmag"), CameraProperty::kXmag},
				 std::pair{std::string_view("orthographic/ymag"), CameraProperty::kYmag},
				 std::pair{std::string_view("orthographic/znear"), CameraProperty::kZnear},
				 std::pair{std::string_view("orthographic/zfar"), CameraProperty::kZfar}})
			if (rest == path)
				return {.kind = Kind::kCamera, .index = index, .property = std::to_underlying(property)};
		return {};
	}
	if (segments[1] == "materials" && index < data.materials_count)
	{
		for (auto [path, property] : kMaterialPointers)
			if (rest == path)
				return {.kind = Kind::kMaterial, .index = index, .property = std::to_underlying(property)};
		for (auto [suffix, kind] : std::array{
				 std::pair{std::string_view("/extensions/KHR_texture_transform/offset"), Kind::kTextureOffset},
				 std::pair{std::string_view("/extensions/KHR_texture_transform/rotation"), Kind::kTextureRotation},
				 std::pair{std::string_view("/extensions/KHR_texture_transform/scale"), Kind::kTextureScale}})
			if (rest.ends_with(suffix))
				for (auto [path, texture] : kTexturePointers)
					if (std::string_view(rest).substr(0, rest.size() - suffix.size()) == path)
						return {.kind = kind, .index = index, .property = std::to_underlying(texture)};
	}
	return {};
}

// a material property's value as the file has it (the spec's default without its extension), and what it is scaled by
[[nodiscard]] std::vector<float> MaterialPropertyRest(const cgltf_material& m, MaterialProperty property)
{
	const auto& pbr = m.pbr_metallic_roughness;
	bool metallicRoughness = m.has_pbr_metallic_roughness != 0;
	switch (property)
	{
	case MaterialProperty::kBaseColor:
		return metallicRoughness ? std::vector<float>(pbr.base_color_factor, pbr.base_color_factor + 4) : std::vector<float>{1, 1, 1, 1};
	case MaterialProperty::kEmissive: return {m.emissive_factor[0], m.emissive_factor[1], m.emissive_factor[2]};
	case MaterialProperty::kEmissiveStrength: return {m.has_emissive_strength ? m.emissive_strength.emissive_strength : 1.0F};
	case MaterialProperty::kAnisotropyRotation: return {m.has_anisotropy ? m.anisotropy.anisotropy_rotation : 0.0F};
	case MaterialProperty::kMetallic: return {metallicRoughness ? pbr.metallic_factor : 1.0F};
	case MaterialProperty::kRoughness: return {metallicRoughness ? pbr.roughness_factor : 1.0F};
	case MaterialProperty::kAlphaCutoff: return {m.alpha_cutoff};
	case MaterialProperty::kNormalScale: return {m.normal_texture.scale};
	case MaterialProperty::kOcclusionStrength: return {m.occlusion_texture.scale};
	case MaterialProperty::kSpecular: return {m.has_specular ? m.specular.specular_factor : 1.0F};
	case MaterialProperty::kSpecularColor:
		return m.has_specular ? std::vector<float>(m.specular.specular_color_factor, m.specular.specular_color_factor + 3) : std::vector<float>{1, 1, 1};
	case MaterialProperty::kIor: return {m.has_ior ? m.ior.ior : 1.5F};
	case MaterialProperty::kClearcoat: return {m.has_clearcoat ? m.clearcoat.clearcoat_factor : 0.0F};
	case MaterialProperty::kClearcoatRoughness: return {m.has_clearcoat ? m.clearcoat.clearcoat_roughness_factor : 0.0F};
	case MaterialProperty::kClearcoatNormalScale: return {m.has_clearcoat ? m.clearcoat.clearcoat_normal_texture.scale : 1.0F};
	case MaterialProperty::kSheenColor:
		return m.has_sheen ? std::vector<float>(m.sheen.sheen_color_factor, m.sheen.sheen_color_factor + 3) : std::vector<float>{0, 0, 0};
	case MaterialProperty::kSheenRoughness: return {m.has_sheen ? m.sheen.sheen_roughness_factor : 0.0F};
	case MaterialProperty::kTransmission: return {m.has_transmission ? m.transmission.transmission_factor : 0.0F};
	case MaterialProperty::kThickness: return {m.has_volume ? m.volume.thickness_factor : 0.0F};
	case MaterialProperty::kAttenuationColor:
		return m.has_volume ? std::vector<float>(m.volume.attenuation_color, m.volume.attenuation_color + 3) : std::vector<float>{1, 1, 1};
	case MaterialProperty::kAttenuationDistance:
		return {m.has_volume && std::isfinite(m.volume.attenuation_distance) && m.volume.attenuation_distance < 1e30F ? m.volume.attenuation_distance : 0.0F};
	case MaterialProperty::kDispersion: return {m.has_dispersion ? m.dispersion.dispersion : 0.0F};
	case MaterialProperty::kAnisotropy: return {m.has_anisotropy ? m.anisotropy.anisotropy_strength : 0.0F};
	case MaterialProperty::kIridescence: return {m.has_iridescence ? m.iridescence.iridescence_factor : 0.0F};
	case MaterialProperty::kIridescenceIor: return {m.has_iridescence ? m.iridescence.iridescence_ior : 1.3F};
	case MaterialProperty::kIridescenceThicknessMin: return {m.has_iridescence ? m.iridescence.iridescence_thickness_min : 100.0F};
	case MaterialProperty::kIridescenceThicknessMax: return {m.has_iridescence ? m.iridescence.iridescence_thickness_max : 400.0F};
	case MaterialProperty::kDiffuseTransmission:
		return {m.has_diffuse_transmission ? m.diffuse_transmission.diffuse_transmission_factor : 0.0F};
	case MaterialProperty::kDiffuseTransmissionColor:
		return m.has_diffuse_transmission ? std::vector<float>(m.diffuse_transmission.diffuse_transmission_color_factor, m.diffuse_transmission.diffuse_transmission_color_factor + 3)
										  : std::vector<float>{1, 1, 1};
	}
	return {};
}

// a material's texture view of a kind, as the file has it
[[nodiscard]] const cgltf_texture_view& MaterialTextureView(const cgltf_material& m, MaterialTexture texture)
{
	switch (texture)
	{
	case MaterialTexture::kBaseColor: return m.pbr_metallic_roughness.base_color_texture;
	case MaterialTexture::kMetallicRoughness: return m.pbr_metallic_roughness.metallic_roughness_texture;
	case MaterialTexture::kNormal: return m.normal_texture;
	case MaterialTexture::kOcclusion: return m.occlusion_texture;
	case MaterialTexture::kEmissive: return m.emissive_texture;
	case MaterialTexture::kSpecular: return m.specular.specular_texture;
	case MaterialTexture::kSpecularColor: return m.specular.specular_color_texture;
	case MaterialTexture::kClearcoat: return m.clearcoat.clearcoat_texture;
	case MaterialTexture::kClearcoatRoughness: return m.clearcoat.clearcoat_roughness_texture;
	case MaterialTexture::kClearcoatNormal: return m.clearcoat.clearcoat_normal_texture;
	case MaterialTexture::kSheenColor: return m.sheen.sheen_color_texture;
	case MaterialTexture::kSheenRoughness: return m.sheen.sheen_roughness_texture;
	case MaterialTexture::kTransmission: return m.transmission.transmission_texture;
	case MaterialTexture::kThickness: return m.volume.thickness_texture;
	case MaterialTexture::kAnisotropy: return m.anisotropy.anisotropy_texture;
	case MaterialTexture::kIridescence: return m.iridescence.iridescence_texture;
	case MaterialTexture::kIridescenceThickness: return m.iridescence.iridescence_thickness_texture;
	case MaterialTexture::kDiffuseTransmission: return m.diffuse_transmission.diffuse_transmission_texture;
	case MaterialTexture::kDiffuseTransmissionColor: return m.diffuse_transmission.diffuse_transmission_color_texture;
	}
	return m.normal_texture;
}

} // namespace detail

std::expected<Mesh, std::string> Import(
	const std::filesystem::path& path, const mesh::ImportOptions& options, core::CancelledFn cancelled)
{
	using namespace detail;

	ZoneScopedN("gltf::Import");

	auto isCancelled = [&cancelled] { return cancelled(); };

	auto parsed = Parse(path);
	if (!parsed)
		return std::unexpected(parsed.error());
	auto& data = **parsed;

	for (cgltf_size extensionIt = 0; extensionIt < data.extensions_required_count; extensionIt++)
		if (std::string_view extension = data.extensions_required[extensionIt]; !IsSupportedRequiredExtension(extension))
			return std::unexpected(std::format("{} requires {}, which isn't supported", path.string(), extension));

	{
		ZoneScopedN("gltf::Import::buffers");

		cgltf_options loadOptions = detail::Options();
		if (auto result = cgltf_load_buffers(&loadOptions, &data, path.string().c_str()); result != cgltf_result_success)
			return std::unexpected(std::format("failed to load the buffers of {}: {}", path.string(), ToString(result)));
		if (auto error = DecodeMeshopt(data))
			return std::unexpected(std::format("{}: {}", path.string(), *error));
	}

	if (auto result = cgltf_validate(&data); result != cgltf_result_success)
		return std::unexpected(std::format("{} is invalid: {}", path.string(), ToString(result)));

	if (isCancelled())
		return std::unexpected("cancelled");

	Mesh mesh;
	auto& stats = mesh.stats;
	auto warn = [&stats]<typename... Args>(std::format_string<Args...> fmt, Args&&... args)
	{ stats.warnings.push_back(std::format(fmt, std::forward<Args>(args)...)); };

	// KHR_animation_pointer: what each channel's pointer targets. the node transforms and weights are channels as any
	// other; the node visibilities, material values and texture transforms get a ScenePointerTarget each (a texture's
	// transform three: offset, rotation and scale, see TextureRef::animatedTransform), with their values at rest
	auto pointers = libraries::AnimationPointers(data);
	std::vector<std::vector<ParsedPointer>> parsedPointers(pointers.size());
	std::vector<uint8_t> visibilityMoves(data.nodes_count, 0);
	std::vector<uint8_t> animatedBaseColor(data.materials_count, 0);
	std::vector<std::string> unsupportedPointers;
	{
		core::UnorderedMap<uint64_t, int32_t> targets; // the first of each, by kind, index and property
		auto addTarget = [&mesh](ScenePointerTarget::Kind kind, uint32_t index, uint16_t property, std::span<const float> rest)
		{
			auto& animation = mesh.animation;
			animation.pointerTargets.push_back(ScenePointerTarget{
				.kind = kind,
				.index = index,
				.property = property,
				.valueCount = static_cast<uint16_t>(rest.size()),
				.valueBase = static_cast<uint32_t>(animation.pointerDefaults.size())});
			animation.pointerDefaults.insert(animation.pointerDefaults.end(), rest.begin(), rest.end());
			return static_cast<int32_t>(animation.pointerTargets.size() - 1);
		};
		for (size_t animationIt = 0; animationIt < pointers.size(); animationIt++)
		{
			parsedPointers[animationIt].resize(pointers[animationIt].size());
			for (size_t channelIt = 0; channelIt < pointers[animationIt].size(); channelIt++)
			{
				const auto& pointer = pointers[animationIt][channelIt];
				if (pointer.empty())
					continue;
				auto& parsedPointer = parsedPointers[animationIt][channelIt];
				parsedPointer = ParsePointer(pointer, data);
				using Kind = ParsedPointer::Kind;
				auto key = (static_cast<uint64_t>(std::to_underlying(parsedPointer.kind)) << 48U) |
						   (static_cast<uint64_t>(parsedPointer.index) << 16U) | parsedPointer.property;
				switch (parsedPointer.kind)
				{
				case Kind::kNone:
					if (!std::ranges::contains(unsupportedPointers, pointer))
						unsupportedPointers.push_back(pointer);
					break;
				case Kind::kNodeVisibility:
				{
					auto [it, inserted] = targets.try_emplace(key, -1);
					if (inserted)
					{
						std::array rest{IsHidden(data.nodes[parsedPointer.index]) ? 0.0F : 1.0F};
						it->second = addTarget(ScenePointerTarget::Kind::kNodeVisibility, parsedPointer.index, 0, rest);
					}
					parsedPointer.target = it->second;
					visibilityMoves[parsedPointer.index] = 1;
					break;
				}
				case Kind::kMaterial:
				{
					// the emissive factor and strength together (the shader's emissive is their product), keyed by the factor's
					auto property = MaterialProperty{parsedPointer.property};
					bool emissive = property == MaterialProperty::kEmissive || property == MaterialProperty::kEmissiveStrength;
					auto emissiveKey = (static_cast<uint64_t>(std::to_underlying(Kind::kMaterial)) << 48U) |
									   (static_cast<uint64_t>(parsedPointer.index) << 16U) | std::to_underlying(MaterialProperty::kEmissive);
					auto [it, inserted] = targets.try_emplace(emissive ? emissiveKey : key, -1);
					if (inserted)
					{
						const auto& material = data.materials[parsedPointer.index];
						auto first = emissive ? MaterialProperty::kEmissive : property;
						it->second = addTarget(
							ScenePointerTarget::Kind::kMaterial, parsedPointer.index, std::to_underlying(first), MaterialPropertyRest(material, first));
						if (emissive)
							addTarget(
								ScenePointerTarget::Kind::kMaterial, parsedPointer.index, std::to_underlying(MaterialProperty::kEmissiveStrength),
								MaterialPropertyRest(material, MaterialProperty::kEmissiveStrength));
					}
					parsedPointer.target = it->second + (property == MaterialProperty::kEmissiveStrength ? 1 : 0);
					if (MaterialProperty{parsedPointer.property} == MaterialProperty::kBaseColor)
						animatedBaseColor[parsedPointer.index] = 1;
					break;
				}
				case Kind::kTextureOffset:
				case Kind::kTextureRotation:
				case Kind::kTextureScale:
				{
					// all three parts, keyed by the offset's
					auto offsetKey = (static_cast<uint64_t>(std::to_underlying(Kind::kTextureOffset)) << 48U) |
									 (static_cast<uint64_t>(parsedPointer.index) << 16U) | parsedPointer.property;
					auto [it, inserted] = targets.try_emplace(offsetKey, -1);
					if (inserted)
					{
						const auto& view = MaterialTextureView(data.materials[parsedPointer.index], MaterialTexture{parsedPointer.property});
						std::array offset{0.0F, 0.0F};
						std::array rotation{0.0F};
						std::array scale{1.0F, 1.0F};
						if (view.has_transform)
						{
							offset = {view.transform.offset[0], view.transform.offset[1]};
							rotation = {view.transform.rotation};
							scale = {view.transform.scale[0], view.transform.scale[1]};
						}
						it->second = addTarget(ScenePointerTarget::Kind::kTextureOffset, parsedPointer.index, parsedPointer.property, offset);
						addTarget(ScenePointerTarget::Kind::kTextureRotation, parsedPointer.index, parsedPointer.property, rotation);
						addTarget(ScenePointerTarget::Kind::kTextureScale, parsedPointer.index, parsedPointer.property, scale);
					}
					parsedPointer.target = it->second + (parsedPointer.kind == Kind::kTextureOffset	  ? 0
														 : parsedPointer.kind == Kind::kTextureRotation ? 1
																										: 2);
					break;
				}
				case Kind::kLight:
				case Kind::kCamera:
				{
					auto [it, inserted] = targets.try_emplace(key, -1);
					if (inserted)
					{
						auto rest = parsedPointer.kind == Kind::kLight
										? LightPropertyRest(data.lights[parsedPointer.index], LightProperty{parsedPointer.property})
										: CameraPropertyRest(data.cameras[parsedPointer.index], CameraProperty{parsedPointer.property});
						it->second = addTarget(
							parsedPointer.kind == Kind::kLight ? ScenePointerTarget::Kind::kLight : ScenePointerTarget::Kind::kCamera,
							parsedPointer.index, parsedPointer.property, rest);
					}
					parsedPointer.target = it->second;
					break;
				}
				default: break; // a node's transform or weights
				}
			}
		}
	}

	// materials, and how their vertices take texcoords
	Images images(data, path, stats);
	std::vector<glm::vec4> baseColorFactors(data.materials_count);
	mesh.materials.reserve(data.materials_count);
	for (cgltf_size materialIt = 0; materialIt < data.materials_count; materialIt++)
	{
		const auto& gltfMaterial = data.materials[materialIt];
		auto& material = mesh.materials.emplace_back();
		material.name = gltfMaterial.name != nullptr ? gltfMaterial.name : std::format("material {}", materialIt);

		// metallic-roughness by default; the (archived) specular-glossiness extension's diffuse otherwise
		const cgltf_texture_view* baseColorTexture = &gltfMaterial.pbr_metallic_roughness.base_color_texture;
		const cgltf_float* baseColorFactor = gltfMaterial.pbr_metallic_roughness.base_color_factor;
		if (!gltfMaterial.has_pbr_metallic_roughness && gltfMaterial.has_pbr_specular_glossiness)
		{
			baseColorTexture = &gltfMaterial.pbr_specular_glossiness.diffuse_texture;
			baseColorFactor = gltfMaterial.pbr_specular_glossiness.diffuse_factor;
		}
		glm::vec4 factor(1.0F);
		if (gltfMaterial.has_pbr_metallic_roughness || gltfMaterial.has_pbr_specular_glossiness)
			factor = glm::make_vec4(baseColorFactor);
		// an animated base color factor is the material's (MaterialData::color), not baked into the vertex colors
		baseColorFactors[materialIt] = animatedBaseColor[materialIt] != 0 ? glm::vec4(1.0F) : factor;
		material.diffuse = glm::vec3(factor);
		material.dissolve = factor.w;

		// each texture with its texcoord set, transform and sampler, which the shader applies (see TextureRef)
		auto textureRef = [&](const cgltf_texture_view& view)
		{
			TextureRef ref;
			auto resolved = images.Resolve(view, material.name);
			ref.path = resolved.path.string();
			ref.embeddedImage = resolved.embeddedImage;
			if (ref.empty())
				return ref;
			ref.texCoord = static_cast<uint32_t>(view.has_transform && view.transform.has_texcoord ? view.transform.texcoord : view.texcoord);
			if (ref.texCoord > 1)
			{
				warn("material {}: texcoord set {} isn't supported, set 0 is used", material.name, ref.texCoord);
				ref.texCoord = 0;
			}
			if (view.has_transform)
				ref.transform = TransformMatrix(view.transform);
			ref.sampler = SamplerOf(view.texture->sampler);
			return ref;
		};
		material.diffuseTexture = textureRef(*baseColorTexture);
		if (gltfMaterial.has_pbr_metallic_roughness)
		{
			const auto& pbr = gltfMaterial.pbr_metallic_roughness;
			material.metallic = pbr.metallic_factor;
			material.roughness = pbr.roughness_factor;
			material.metallicRoughnessTexture = textureRef(pbr.metallic_roughness_texture);
		}
		else if (gltfMaterial.has_pbr_specular_glossiness)
		{
			// a dielectric of its specular color and glossiness (see mesh::Material::specularGlossiness)
			const auto& specularGlossiness = gltfMaterial.pbr_specular_glossiness;
			material.specularGlossiness = true;
			material.metallic = 0.0F;
			material.glossiness = specularGlossiness.glossiness_factor;
			material.roughness = 1.0F - specularGlossiness.glossiness_factor;
			material.specularColor = glm::make_vec3(specularGlossiness.specular_factor);
			material.specularColorTexture = textureRef(specularGlossiness.specular_glossiness_texture);
		}
		else
		{
			// no pbrMetallicRoughness: its defaults, a rough metal
			material.metallic = 1.0F;
			material.roughness = 1.0F;
		}
		material.unlit = gltfMaterial.unlit != 0;
		if (gltfMaterial.has_specular && !material.specularGlossiness)
		{
			const auto& specular = gltfMaterial.specular;
			material.specular = std::clamp(specular.specular_factor, 0.0F, 1.0F);
			material.specularTexture = textureRef(specular.specular_texture);
			material.specularColor = glm::max(glm::make_vec3(specular.specular_color_factor), 0.0F);
			material.specularColorTexture = textureRef(specular.specular_color_texture);
		}
		if (gltfMaterial.has_clearcoat)
		{
			const auto& clearcoat = gltfMaterial.clearcoat;
			material.clearcoat = std::clamp(clearcoat.clearcoat_factor, 0.0F, 1.0F);
			material.clearcoatTexture = textureRef(clearcoat.clearcoat_texture);
			material.clearcoatRoughness = std::clamp(clearcoat.clearcoat_roughness_factor, 0.0F, 1.0F);
			material.clearcoatRoughnessTexture = textureRef(clearcoat.clearcoat_roughness_texture);
			material.clearcoatNormalTexture = textureRef(clearcoat.clearcoat_normal_texture);
			material.clearcoatNormalScale = clearcoat.clearcoat_normal_texture.scale;
		}
		if (gltfMaterial.has_sheen)
		{
			const auto& sheen = gltfMaterial.sheen;
			material.sheenColor = glm::max(glm::make_vec3(sheen.sheen_color_factor), 0.0F);
			material.sheenColorTexture = textureRef(sheen.sheen_color_texture);
			material.sheenRoughness = std::clamp(sheen.sheen_roughness_factor, 0.0F, 1.0F);
			material.sheenRoughnessTexture = textureRef(sheen.sheen_roughness_texture);
		}
		if (gltfMaterial.has_transmission)
		{
			material.transmission = std::clamp(gltfMaterial.transmission.transmission_factor, 0.0F, 1.0F);
			material.transmissionTexture = textureRef(gltfMaterial.transmission.transmission_texture);
		}
		if (gltfMaterial.has_volume)
		{
			const auto& volume = gltfMaterial.volume;
			material.thickness = std::max(volume.thickness_factor, 0.0F);
			material.thicknessTexture = textureRef(volume.thickness_texture);
			material.attenuationColor = glm::clamp(glm::make_vec3(volume.attenuation_color), 0.0F, 1.0F);
			// cgltf's default is FLT_MAX (none), as is the extension's (infinity)
			material.attenuationDistance =
				std::isfinite(volume.attenuation_distance) && volume.attenuation_distance < 1e30F ? std::max(volume.attenuation_distance, 0.0F) : 0.0F;
		}
		if (gltfMaterial.has_dispersion)
			material.dispersion = std::max(gltfMaterial.dispersion.dispersion, 0.0F);
		if (gltfMaterial.has_anisotropy)
		{
			const auto& anisotropy = gltfMaterial.anisotropy;
			material.anisotropy = std::clamp(anisotropy.anisotropy_strength, 0.0F, 1.0F);
			material.anisotropyRotation = anisotropy.anisotropy_rotation;
			material.anisotropyTexture = textureRef(anisotropy.anisotropy_texture);
		}
		if (gltfMaterial.has_iridescence)
		{
			const auto& iridescence = gltfMaterial.iridescence;
			material.iridescence = std::clamp(iridescence.iridescence_factor, 0.0F, 1.0F);
			material.iridescenceTexture = textureRef(iridescence.iridescence_texture);
			material.iridescenceIor = std::max(iridescence.iridescence_ior, 1.0F);
			material.iridescenceThicknessMin = std::max(iridescence.iridescence_thickness_min, 0.0F);
			material.iridescenceThicknessMax = std::max(iridescence.iridescence_thickness_max, 0.0F);
			material.iridescenceThicknessTexture = textureRef(iridescence.iridescence_thickness_texture);
		}
		if (gltfMaterial.has_diffuse_transmission)
		{
			const auto& diffuseTransmission = gltfMaterial.diffuse_transmission;
			material.diffuseTransmission = std::clamp(diffuseTransmission.diffuse_transmission_factor, 0.0F, 1.0F);
			material.diffuseTransmissionTexture = textureRef(diffuseTransmission.diffuse_transmission_texture);
			material.diffuseTransmissionColor = glm::max(glm::make_vec3(diffuseTransmission.diffuse_transmission_color_factor), 0.0F);
			material.diffuseTransmissionColorTexture = textureRef(diffuseTransmission.diffuse_transmission_color_texture);
		}
		// extensions cgltf leaves as json: their numbers, and textures (by index and texcoord; a transform isn't read)
		auto extensionJson = [&gltfMaterial](std::string_view name) -> std::optional<std::string_view>
		{
			for (cgltf_size extensionIt = 0; extensionIt < gltfMaterial.extensions_count; extensionIt++)
			{
				const auto& extension = gltfMaterial.extensions[extensionIt];
				if (extension.name != nullptr && extension.data != nullptr && std::string_view(extension.name) == name)
					return std::string_view(extension.data);
			}
			return std::nullopt;
		};
		auto jsonTexture = [&](std::string_view json, std::string_view key) -> TextureRef
		{
			auto at = json.find(std::format("\"{}\"", key));
			if (at == std::string_view::npos)
				return {};
			auto texture = json.substr(at);
			auto index = JsonValue(texture, "index");
			auto textureIndex = index ? std::strtoull(index->c_str(), nullptr, 10) : data.textures_count;
			if (textureIndex >= data.textures_count)
				return {};
			cgltf_texture_view view{};
			view.texture = &data.textures[textureIndex];
			if (auto texCoord = JsonValue(texture, "texCoord"))
				view.texcoord = static_cast<cgltf_int>(std::strtol(texCoord->c_str(), nullptr, 10));
			view.scale = 1.0F;
			if (texture.substr(0, texture.find('}')).contains("KHR_texture_transform"))
				warn("material {}: the {} transform isn't read", material.name, key);
			return textureRef(view);
		};
		// KHR_materials_retroreflection: a factor, and a texture
		if (auto json = extensionJson("KHR_materials_retroreflection"))
		{
			if (auto factor = JsonValue(*json, "retroreflectionFactor"))
				material.retroreflection = std::clamp(std::strtof(factor->c_str(), nullptr), 0.0F, 1.0F);
			material.retroreflectionTexture = jsonTexture(*json, "retroreflectionTexture");
		}
		// KHR_materials_volume_scatter: the multiple scattering albedo, a color factor and texture
		if (auto json = extensionJson("KHR_materials_volume_scatter"))
		{
			material.volumeScatter = true;
			if (auto at = json->find("\"multiscatterColorFactor\""); at != std::string_view::npos)
			{
				auto values = json->substr(json->find('[', at) + 1);
				for (glm::length_t channel = 0; channel < 3 && !values.empty(); channel++)
				{
					material.multiscatterColor[channel] = std::clamp(std::strtof(std::string(values).c_str(), nullptr), 0.0F, 1.0F);
					auto comma = values.find(',');
					values = comma == std::string_view::npos ? std::string_view{} : values.substr(comma + 1);
				}
			}
			material.multiscatterColorTexture = jsonTexture(*json, "multiscatterColorTexture");
		}
		// an ior of 0 is a perfect reflector's (the dielectric's f0 then 1), as the extension allows
		if (gltfMaterial.has_ior)
			material.ior = std::max(gltfMaterial.ior.ior, 0.0F);
		material.normalTexture = textureRef(gltfMaterial.normal_texture);
		material.normalScale = gltfMaterial.normal_texture.scale;
		auto emissiveStrength = gltfMaterial.has_emissive_strength ? gltfMaterial.emissive_strength.emissive_strength : 1.0F;
		material.emissive = glm::make_vec3(gltfMaterial.emissive_factor) * emissiveStrength;
		material.emissiveTexture = textureRef(gltfMaterial.emissive_texture);
		material.occlusionTexture = textureRef(gltfMaterial.occlusion_texture);
		material.occlusionStrength = gltfMaterial.occlusion_texture.scale; // cgltf keeps the strength as scale

		switch (gltfMaterial.alpha_mode)
		{
		case cgltf_alpha_mode_opaque: material.alphaCutoff = 0.0F; break;
		case cgltf_alpha_mode_mask: material.alphaCutoff = gltfMaterial.alpha_cutoff; break;
		case cgltf_alpha_mode_blend:
			material.alphaCutoff = 0.0F;
			material.blend = true;
			break;
		default: break;
		}

		material.doubleSided = gltfMaterial.double_sided != 0;
	}
	// the textures whose transforms animations move, by their offset's target (see TextureRef::animatedTransform)
	for (size_t targetIt = 0; targetIt < mesh.animation.pointerTargets.size(); targetIt++)
		if (const auto& target = mesh.animation.pointerTargets[targetIt];
			target.kind == ScenePointerTarget::Kind::kTextureOffset && target.index < mesh.materials.size())
			MaterialTextureRef(mesh.materials[target.index], MaterialTexture{target.property}).animatedTransform = static_cast<int32_t>(targetIt);

	// primitives without a material get the spec's default one: white, metallic 1, roughness 1, opaque, single sided
	int32_t defaultMaterial = -1;
	for (cgltf_size meshIt = 0; meshIt < data.meshes_count && defaultMaterial < 0; meshIt++)
		for (cgltf_size primitiveIt = 0; primitiveIt < data.meshes[meshIt].primitives_count && defaultMaterial < 0; primitiveIt++)
			if (data.meshes[meshIt].primitives[primitiveIt].material == nullptr)
			{
				defaultMaterial = static_cast<int32_t>(mesh.materials.size());
				mesh.materials.push_back({.name = "default", .metallic = 1.0F, .roughness = 1.0F, .alphaCutoff = 0.0F});
				baseColorFactors.push_back(glm::vec4(1.0F));
			}
	// KHR_materials_variants: a variant's material for the primitives it maps, else their own
	for (cgltf_size variantIt = 0; variantIt < data.variants_count; variantIt++)
		mesh.variants.push_back(data.variants[variantIt].name != nullptr ? data.variants[variantIt].name : std::format("variant {}", variantIt));
	std::optional<cgltf_size> variant;
	if (options.variant && *options.variant < data.variants_count)
	{
		variant = *options.variant;
		mesh.variant = static_cast<uint32_t>(*variant);
	}
	else if (options.variant)
	{
		warn("there is no variant {}, the default materials are loaded", *options.variant);
	}
	auto materialOf = [&data, defaultMaterial, variant](const cgltf_primitive& primitive)
	{
		const cgltf_material* material = primitive.material;
		if (variant)
			for (cgltf_size mappingIt = 0; mappingIt < primitive.mappings_count; mappingIt++)
				if (primitive.mappings[mappingIt].variant == *variant)
					material = primitive.mappings[mappingIt].material;
		return material != nullptr ? static_cast<int32_t>(material - data.materials) : defaultMaterial;
	};

	// the primitives of the scene's nodes, in their world space
	std::vector<Part> parts;
	size_t skippedPrimitives = 0;
	bool instancingWarned = false;
	bool morphWarned = false; // about weights that can't be applied
	double agreeingArea = 0.0;
	double normalArea = 0.0;

	// weights: the morph target weights (the node's, else the mesh's defaults), see the deltas below
	// instances: the part's instances (see Part), whose vertices are then in their node's space (world is the identity)
	auto addPrimitive = [&](const cgltf_primitive& primitive,
							const Matrix& world,
							std::span<const cgltf_float> weights,
							std::string_view meshName,
							const Part& instances) -> void
	{
		PrimitiveTopology topology{};
		switch (primitive.type)
		{
		case cgltf_primitive_type_triangles:
		case cgltf_primitive_type_triangle_strip:
		case cgltf_primitive_type_triangle_fan: topology = PrimitiveTopology::kTriangleList; break;
		case cgltf_primitive_type_lines:
		case cgltf_primitive_type_line_strip:
		case cgltf_primitive_type_line_loop: topology = PrimitiveTopology::kLineList; break;
		case cgltf_primitive_type_points: topology = PrimitiveTopology::kPointList; break;
		default:
			skippedPrimitives++;
			return;
		}

		const cgltf_accessor* positions = nullptr;
		const cgltf_accessor* normals = nullptr;
		const cgltf_accessor* tangents = nullptr;
		const cgltf_accessor* joints = nullptr;
		const cgltf_accessor* jointWeights = nullptr;
		std::array<const cgltf_accessor*, 2> texCoords{};
		const cgltf_accessor* colors = nullptr;
		for (cgltf_size attributeIt = 0; attributeIt < primitive.attributes_count; attributeIt++)
		{
			const auto& attribute = primitive.attributes[attributeIt];
			switch (attribute.type)
			{
			case cgltf_attribute_type_position:
				if (attribute.index == 0)
					positions = attribute.data;
				break;
			case cgltf_attribute_type_normal:
				if (attribute.index == 0)
					normals = attribute.data;
				break;
			case cgltf_attribute_type_tangent:
				if (attribute.index == 0)
					tangents = attribute.data;
				break;
			case cgltf_attribute_type_joints:
				if (attribute.index == 0)
					joints = attribute.data;
				break;
			case cgltf_attribute_type_weights:
				if (attribute.index == 0)
					jointWeights = attribute.data;
				break;
			case cgltf_attribute_type_texcoord:
				if (attribute.index >= 0 && attribute.index < 2)
					texCoords[attribute.index] = attribute.data;
				break;
			case cgltf_attribute_type_color:
				if (attribute.index == 0)
					colors = attribute.data;
				break;
			default: break;
			}
		}

		if (positions == nullptr || positions->type != cgltf_type_vec3)
		{
			warn("mesh {}: a primitive without positions is skipped", meshName);
			skippedPrimitives++;
			return;
		}

		const auto vertexCount = positions->count;
		// a draco compressed primitive's attributes and indices are decoded first, and read from there
		std::optional<DracoPrimitive> draco;
		if (primitive.has_draco_mesh_compression)
		{
			auto decoded = DecodeDraco(primitive, data);
			if (!decoded)
			{
				warn("mesh {}: a primitive is skipped: {}", meshName, decoded.error());
				skippedPrimitives++;
				return;
			}
			draco = std::move(*decoded);
		}

		auto unpack = [vertexCount, &draco](const cgltf_accessor* accessor, size_t components) -> std::optional<std::vector<float>>
		{
			if (accessor == nullptr || accessor->count != vertexCount)
				return std::nullopt;
			if (draco)
			{
				auto it = draco->values.find(accessor);
				if (it == draco->values.end() || it->second.size() != vertexCount * components)
					return std::nullopt;
				return it->second;
			}
			std::vector<float> values(vertexCount * components);
			if (cgltf_accessor_unpack_floats(accessor, values.data(), values.size()) != values.size())
				return std::nullopt;
			return values;
		};

		auto positionValues = unpack(positions, 3);
		if (!positionValues)
		{
			// e.g. draco or meshopt compressed, without a fallback
			warn("mesh {}: a primitive whose positions can't be read is skipped", meshName);
			skippedPrimitives++;
			return;
		}
		auto normalValues = normals != nullptr && normals->type == cgltf_type_vec3 ? unpack(normals, 3) : std::nullopt;
		// tangents go with the file's normals: when normals are generated, gltf says to ignore them
		auto tangentValues = normalValues && tangents != nullptr && tangents->type == cgltf_type_vec4 ? unpack(tangents, 4) : std::nullopt;

		// morph targets: animated ones (instances.morphTargets) keep each target's position, normal and tangent (xyz)
		// deltas, for the vertex shader to weigh (see MorphDelta). others are applied here, at their weights
		bool animatedMorphs = instances.morphTargets > 0;
		std::vector<std::array<std::optional<std::vector<float>>, 3>> targetDeltas(animatedMorphs ? instances.morphTargets : 0);
		for (cgltf_size targetIt = 0; targetIt < primitive.targets_count; targetIt++)
		{
			auto weight = targetIt < weights.size() ? weights[targetIt] : 0.0F;
			if (weight == 0.0F && !animatedMorphs)
				continue;

			const auto& target = primitive.targets[targetIt];
			for (cgltf_size attributeIt = 0; attributeIt < target.attributes_count; attributeIt++)
			{
				const auto& attribute = target.attributes[attributeIt];
				auto* values = attribute.type == cgltf_attribute_type_position  ? &positionValues
							   : attribute.type == cgltf_attribute_type_normal  ? &normalValues
							   : attribute.type == cgltf_attribute_type_tangent ? &tangentValues
																				  : nullptr;
				if (values == nullptr || !*values || attribute.data->type != cgltf_type_vec3)
					continue;
				size_t stride = attribute.type == cgltf_attribute_type_tangent ? 4 : 3;

				auto deltas = unpack(attribute.data, 3);
				if (!deltas)
				{
					if (!std::exchange(morphWarned, true))
						warn("mesh {}: a morph target can't be read, and is ignored", meshName);
					continue;
				}
				if (animatedMorphs)
				{
					if (targetIt < targetDeltas.size())
						targetDeltas[targetIt][values == &positionValues ? 0 : values == &normalValues ? 1 : 2] = std::move(deltas);
					continue;
				}
				for (size_t i = 0; i < deltas->size(); i++)
					(**values)[((i / 3) * stride) + (i % 3)] += weight * (*deltas)[i];
			}
		}
		std::array<std::optional<std::vector<float>>, 2> texCoordValues;
		for (size_t set = 0; set < texCoords.size(); set++)
			if (texCoords[set] != nullptr && texCoords[set]->type == cgltf_type_vec2)
				texCoordValues[set] = unpack(texCoords[set], 2);
		size_t colorComponents = colors != nullptr && colors->type == cgltf_type_vec4 ? 4 : 3;
		auto colorValues = colors != nullptr && (colors->type == cgltf_type_vec3 || colors->type == cgltf_type_vec4)
							   ? unpack(colors, colorComponents)
							   : std::nullopt;

		mesh.hasNormals |= normalValues.has_value();
		mesh.hasTangents |= tangentValues.has_value();
		mesh.hasTexCoords |= texCoordValues[0].has_value() || texCoordValues[1].has_value();
		mesh.hasColors |= colorValues.has_value();

		// the primitive's elements, in its vertices
		std::vector<uint32_t> elements;
		if (draco)
		{
			elements = std::move(draco->indices);
		}
		else if (primitive.indices != nullptr)
		{
			elements.resize(primitive.indices->count);
			if (!ReadIndices(*primitive.indices, elements))
			{
				warn("mesh {}: a primitive whose indices can't be read is skipped", meshName);
				skippedPrimitives++;
				return;
			}
		}
		else
		{
			elements.resize(vertexCount);
			for (uint32_t i = 0; i < vertexCount; i++)
				elements[i] = i;
		}

		std::vector<std::array<uint32_t, 3>> triangles;
		std::vector<uint32_t> linesOrPoints; // a line list (pairs), or points
		switch (primitive.type)
		{
		case cgltf_primitive_type_triangles:
		case cgltf_primitive_type_triangle_strip:
		case cgltf_primitive_type_triangle_fan: triangles = TriangleList(primitive.type, elements); break;
		case cgltf_primitive_type_lines:
			for (size_t i = 0; i + 1 < elements.size(); i += 2)
				linesOrPoints.insert(linesOrPoints.end(), {elements[i], elements[i + 1]});
			break;
		case cgltf_primitive_type_line_strip:
		case cgltf_primitive_type_line_loop:
			for (size_t i = 0; i + 1 < elements.size(); i++)
				linesOrPoints.insert(linesOrPoints.end(), {elements[i], elements[i + 1]});
			if (primitive.type == cgltf_primitive_type_line_loop && elements.size() > 2)
				linesOrPoints.insert(linesOrPoints.end(), {elements.back(), elements.front()});
			break;
		case cgltf_primitive_type_points: linesOrPoints = std::move(elements); break;
		default: break;
		}

		auto material = materialOf(primitive);
		auto factor = material >= 0 ? baseColorFactors[material] : glm::vec4(1.0F);

		bool mirrored = Determinant(world) < 0.0;
		auto normalMatrix = NormalMatrix(world);
		if (mirrored)
			normalMatrix = -normalMatrix;

		auto& part = parts.emplace_back(Part{
			.material = material,
			.topology = topology,
			.firstInstance = instances.firstInstance,
			.instanceCount = instances.instanceCount,
			.mirroredInstanceCount = instances.mirroredInstanceCount,
			.skin = instances.skin,
			.morphTargets = instances.morphTargets,
			.morphWeightBase = instances.morphWeightBase});

		// a skinned primitive's joints and weights, the weights normalized to sum to 1 (see SkinVertex)
		std::vector<SkinVertex> skinVertices;
		if (instances.skin >= 0)
		{
			skinVertices.resize(vertexCount);
			auto weightValues = jointWeights != nullptr && jointWeights->type == cgltf_type_vec4 ? unpack(jointWeights, 4) : std::nullopt;
			// decoded draco joints are floats, the others are read as they are
			auto jointValues = draco && joints != nullptr ? unpack(joints, 4) : std::nullopt;
			if (joints == nullptr || joints->type != cgltf_type_vec4 || joints->count != vertexCount || !weightValues || (draco && !jointValues))
			{
				warn("mesh {}: a skinned primitive without readable JOINTS_0 and WEIGHTS_0 is drawn in its bind pose", meshName);
				part.skin = -1;
				skinVertices.clear();
			}
			for (size_t vertexIt = 0; vertexIt < skinVertices.size(); vertexIt++)
			{
				std::array<cgltf_uint, 4> jointIndices{};
				if (jointValues)
					std::ranges::transform(std::span(*jointValues).subspan(4 * vertexIt, 4), jointIndices.begin(), [](float v) { return static_cast<cgltf_uint>(std::lround(v)); });
				else
					cgltf_accessor_read_uint(joints, vertexIt, jointIndices.data(), jointIndices.size());
				auto weights = glm::make_vec4(&(*weightValues)[4 * vertexIt]);
				auto sum = weights.x + weights.y + weights.z + weights.w;
				auto& skinVertex = skinVertices[vertexIt];
				for (size_t i = 0; i < 4; i++)
				{
					auto weight = sum > 0.0F && std::isfinite(sum) ? std::clamp(weights[static_cast<glm::length_t>(i)] / sum, 0.0F, 1.0F)
																   : (i == 0 ? 1.0F : 0.0F);
					auto unorm = static_cast<uint32_t>(std::lround(weight * 65535.0F));
					auto joint = std::min<cgltf_uint>(jointIndices[i], 0xffffU);
					skinVertex.joints[i / 2] |= joint << ((i % 2) * 16);
					skinVertex.weights[i / 2] |= unorm << ((i % 2) * 16);
				}
			}
		}

		// the vertices in world space, before normals are generated or repaired
		std::vector<VertexP3fN3fTa4fT014fC4f> vertices(vertexCount);
		std::vector<bool> normalValid(vertexCount, false);
		for (size_t vertexIt = 0; vertexIt < vertexCount; vertexIt++)
		{
			auto& vertex = vertices[vertexIt];

			auto p = TransformPoint(world, glm::make_vec3(&(*positionValues)[3 * vertexIt]));
			if (!IsFinite(p))
			{
				stats.nonFiniteValues++;
				p = glm::dvec3(0.0);
			}
			Store(vertex.position, p);

			if (normalValues)
			{
				auto n = normalMatrix * glm::dvec3(glm::make_vec3(&(*normalValues)[3 * vertexIt]));
				if (auto length = glm::length(n); IsFinite(n) && length > 0.0)
				{
					normalValid[vertexIt] = true;
					Store(vertex.normal, n / length);
				}
			}

			// along +u, transformed like positions. a mirroring transform flips the handedness, as it does the
			// winding. unusable tangents are left at w = 0, which the shader replaces with a derived frame
			if (tangentValues)
			{
				const auto* t = &(*tangentValues)[4 * vertexIt];
				auto w = t[3];
				auto tangent = TransformDirection(world, glm::make_vec3(t));
				if (auto length = glm::length(tangent); IsFinite(tangent) && length > 0.0 && std::isfinite(w) && w != 0.0F)
				{
					Store(vertex.tangent, tangent / length);
					vertex.tangent[3] = (w < 0.0F) != mirrored ? -1.0F : 1.0F;
				}
				else
				{
					stats.invalidTangents++;
				}
			}

			// both sets as they are: each texture reads its set, and transforms it (see TextureRef)
			for (size_t set = 0; set < texCoordValues.size(); set++)
			{
				if (!texCoordValues[set])
					continue;
				auto u = (*texCoordValues[set])[2 * vertexIt];
				auto v = (*texCoordValues[set])[(2 * vertexIt) + 1];
				if (!std::isfinite(u) || !std::isfinite(v))
				{
					stats.nonFiniteValues++;
					u = v = 0.0F;
				}
				vertex.texCoord01[2 * set] = u;
				vertex.texCoord01[(2 * set) + 1] = v;
			}

			glm::vec4 color(1.0F);
			if (colorValues)
				for (size_t i = 0; i < colorComponents; i++)
					color[static_cast<glm::length_t>(i)] = (*colorValues)[(colorComponents * vertexIt) + i];
			color *= factor;
			std::copy_n(glm::value_ptr(color), 4, vertex.color);
		}

		// the animated morph targets' deltas, a row per vertex, transformed as the vertex is: positions' and tangents' by
		// the node's transform, normals' by its cofactor matrix, and both scaled as their vertex's base vector was
		// normalized
		std::vector<MorphDelta> morphDeltas;
		if (animatedMorphs)
		{
			auto targets = static_cast<size_t>(instances.morphTargets);
			morphDeltas.resize(vertexCount * targets);
			auto at = [](const std::vector<float>& values, size_t vertexIt, size_t stride)
			{ return glm::dvec3(glm::make_vec3(&values[stride * vertexIt])); };
			auto store = [](float* out, const glm::dvec3& v, double scale) { Store(out, v * scale); };
			for (size_t vertexIt = 0; vertexIt < vertexCount; vertexIt++)
			{
				double normalScale = 0.0;
				if (normalValues)
					if (auto length = glm::length(normalMatrix * at(*normalValues, vertexIt, 3)); length > 0.0)
						normalScale = 1.0 / length;
				double tangentScale = 0.0;
				if (tangentValues)
					if (auto length = glm::length(TransformDirection(world, at(*tangentValues, vertexIt, 4))); length > 0.0)
						tangentScale = 1.0 / length;
				for (size_t targetIt = 0; targetIt < targets; targetIt++)
				{
					auto& delta = morphDeltas[(vertexIt * targets) + targetIt];
					const auto& [positions, normals, tangents] = targetDeltas[targetIt];
					if (positions)
						store(delta.position, TransformDirection(world, at(*positions, vertexIt, 3)), 1.0);
					if (normals)
						store(delta.normal, normalMatrix * at(*normals, vertexIt, 3), normalScale);
					if (tangents)
						store(delta.tangent, TransformDirection(world, at(*tangents, vertexIt, 3)), tangentScale);
				}
			}
		}
		// rows of a vertex's deltas, for the copies of it the parts make
		auto morphRow = [&morphDeltas, targets = static_cast<size_t>(instances.morphTargets)](size_t vertexIt)
		{ return std::span(morphDeltas).subspan(vertexIt * targets, targets); };

		// lines and points: as they are. without normals in the file they keep zero normals, and are drawn unlit
		if (topology != PrimitiveTopology::kTriangleList)
		{
			size_t size = topology == PrimitiveTopology::kLineList ? 2 : 1;
			for (size_t i = 0; i + size <= linesOrPoints.size(); i += size)
			{
				auto element = std::span(linesOrPoints).subspan(i, size);
				if (std::ranges::any_of(element, [vertexCount](uint32_t index) { return index >= vertexCount; }))
				{
					stats.droppedTriangles++;
					continue;
				}
				part.indices.insert(part.indices.end(), element.begin(), element.end());
				(size == 2 ? stats.lineCount : stats.pointCount)++;
			}
			part.vertices = std::move(vertices);
			part.skinVertices = std::move(skinVertices);
			part.morphDeltas = std::move(morphDeltas);
			return;
		}

		auto faceNormalOf = [&vertices](const std::array<uint32_t, 3>& t)
		{
			auto position = [&vertices](uint32_t i) { return glm::dvec3(glm::make_vec3(vertices[i].position)); };
			return glm::cross(position(t[1]) - position(t[0]), position(t[2]) - position(t[0]));
		};

		std::vector<bool> repaired(vertexCount, false);
		for (auto& triangle : triangles)
		{
			if (std::ranges::any_of(triangle, [vertexCount](uint32_t i) { return i >= vertexCount; }))
			{
				stats.droppedTriangles++;
				continue;
			}
			// a mirroring transform turns counter-clockwise triangles clockwise
			if (mirrored)
				std::swap(triangle[1], triangle[2]);

			stats.triangleCount++;
			auto faceNormal = faceNormalOf(triangle);
			auto area = glm::length(faceNormal);
			bool degenerate = !std::isfinite(area) || area == 0.0;
			if (degenerate)
				stats.degenerateTriangles++;

			if (!normalValues)
			{
				// flat: three vertices of its own
				auto n = degenerate ? glm::dvec3(0.0, 1.0, 0.0) : faceNormal / area;
				for (auto corner : triangle)
				{
					auto vertex = vertices[corner];
					Store(vertex.normal, n);
					part.indices.push_back(static_cast<uint32_t>(part.vertices.size()));
					part.vertices.push_back(vertex);
					if (!skinVertices.empty())
						part.skinVertices.push_back(skinVertices[corner]);
					if (animatedMorphs)
						std::ranges::copy(morphRow(corner), std::back_inserter(part.morphDeltas));
					stats.generatedNormals++;
				}
				continue;
			}

			// unusable normals in the file take the normal of the first face around them
			for (auto corner : triangle)
			{
				if (normalValid[corner] || repaired[corner])
					continue;
				repaired[corner] = true;
				stats.repairedNormals++;
				auto n = degenerate ? glm::dvec3(0.0, 1.0, 0.0) : faceNormal / area;
				Store(vertices[corner].normal, n);
			}

			if (!degenerate)
			{
				glm::dvec3 vertexNormals(0.0);
				for (auto corner : triangle)
					vertexNormals += glm::dvec3(glm::make_vec3(vertices[corner].normal));
				normalArea += area;
				if (glm::dot(faceNormal, vertexNormals) > 0.0)
					agreeingArea += area;
			}

			for (auto corner : triangle)
				part.indices.push_back(corner);
		}
		if (normalValues)
		{
			part.vertices = std::move(vertices);
			part.skinVertices = std::move(skinVertices);
			part.morphDeltas = std::move(morphDeltas);
		}

		// a normal map without tangents in the file: MikkTSpace's, as gltf says, from the normal map's texcoord set
		if (!tangentValues && material >= 0 && !mesh.materials[material].normalTexture.empty())
			stats.generatedTangents += GenerateTangents(part, mesh.materials[material].normalTexture.texCoord);
	};

	// the scene asked for, else the default scene (or the first), or all root nodes if there are no scenes
	for (cgltf_size sceneIt = 0; sceneIt < data.scenes_count; sceneIt++)
		mesh.scenes.push_back(data.scenes[sceneIt].name != nullptr ? data.scenes[sceneIt].name : std::format("scene {}", sceneIt));
	const cgltf_scene* scene = nullptr;
	if (options.scene && *options.scene < data.scenes_count)
		scene = &data.scenes[*options.scene];
	else if (options.scene && data.scenes_count > 0)
		warn("there is no scene {}, {} is loaded", *options.scene, data.scene != nullptr ? "the default one" : "the first");
	if (scene == nullptr)
		scene = data.scene != nullptr ? data.scene : data.scenes_count > 0 ? &data.scenes[0] : nullptr;
	std::vector<const cgltf_node*> roots;
	if (scene != nullptr)
	{
		mesh.scene = static_cast<uint32_t>(scene - data.scenes);
		for (cgltf_size nodeIt = 0; nodeIt < scene->nodes_count; nodeIt++)
			roots.push_back(scene->nodes[nodeIt]);
		// (a model made for the sea says where its mean surface is: {"extras": {"waterLine": <y>}} on the scene)
		if (scene->extras.data != nullptr)
		{
			if (auto value = JsonValue(scene->extras.data, "waterLine"))
			{
				float height = 0.0F;
				if (auto [end, error] = std::from_chars(value->data(), value->data() + value->size(), height);
					error == std::errc{} && end == value->data() + value->size() && std::isfinite(height))
					mesh.waterLine = height;
				else
					warn("the scene's waterLine isn't a number: {}", *value);
			}
		}
	}
	else
	{
		for (cgltf_size nodeIt = 0; nodeIt < data.nodes_count; nodeIt++)
			if (data.nodes[nodeIt].parent == nullptr)
				roots.push_back(&data.nodes[nodeIt]);
	}

	// the nodes animations move (their translation, rotation or scale), and their descendants: their meshes keep their
	// vertices in the node's space, drawn with instances that follow the node (see SceneAnimationData)
	std::vector<uint8_t> moves(data.nodes_count, 0);
	// the nodes whose morph target weights animations move: their meshes' targets are weighed on the gpu
	std::vector<uint8_t> morphsMove(data.nodes_count, 0);
	for (cgltf_size animationIt = 0; animationIt < data.animations_count; animationIt++)
	{
		const auto& animation = data.animations[animationIt];
		for (cgltf_size channelIt = 0; channelIt < animation.channels_count; channelIt++)
		{
			const auto& channel = animation.channels[channelIt];
			if (channel.target_node != nullptr &&
				(channel.target_path == cgltf_animation_path_type_translation ||
				 channel.target_path == cgltf_animation_path_type_rotation || channel.target_path == cgltf_animation_path_type_scale))
				moves[channel.target_node - data.nodes] = 1;
			if (channel.target_node != nullptr && channel.target_path == cgltf_animation_path_type_weights)
				morphsMove[channel.target_node - data.nodes] = 1;
			// KHR_animation_pointer's: a node whose visibility animates is kept in its space too, as is what is below it
			if (animationIt < parsedPointers.size() && channelIt < parsedPointers[animationIt].size())
			{
				const auto& parsedPointer = parsedPointers[animationIt][channelIt];
				switch (parsedPointer.kind)
				{
				case ParsedPointer::Kind::kNodeTranslation:
				case ParsedPointer::Kind::kNodeRotation:
				case ParsedPointer::Kind::kNodeScale:
				case ParsedPointer::Kind::kNodeVisibility: moves[parsedPointer.index] = 1; break;
				case ParsedPointer::Kind::kNodeWeights: morphsMove[parsedPointer.index] = 1; break;
				default: break;
				}
			}
		}
	}
	// KHR_physics_rigid_bodies: a node with a motion is a body the simulation moves, and its descendants with it: kept in
	// its space as an animated node is
	std::vector<NodePhysics> nodePhysics(data.nodes_count);
	for (cgltf_size nodeIt = 0; nodeIt < data.nodes_count; nodeIt++)
	{
		nodePhysics[nodeIt] = NodePhysicsOf(data.nodes[nodeIt]);
		if (nodePhysics[nodeIt].motion)
			moves[nodeIt] = 1;
	}
	auto nodeMoves = [&data, &moves](const cgltf_node* node)
	{
		for (; node != nullptr; node = node->parent)
			if (moves[node - data.nodes] != 0)
				return true;
		return false;
	};

	// each skin a mesh uses, once: its joints (as node indices) and inverse bind matrices, and where its joint
	// matrices start
	core::UnorderedMap<size_t, int32_t> skinIndices;
	auto skinOf = [&](const cgltf_skin& gltfSkin) -> int32_t
	{
		auto key = static_cast<size_t>(&gltfSkin - data.skins);
		if (auto it = skinIndices.find(key); it != skinIndices.end())
			return it->second;

		SceneSkin skin;
		skin.jointBase = mesh.animation.jointCount;
		for (cgltf_size jointIt = 0; jointIt < gltfSkin.joints_count; jointIt++)
			skin.joints.push_back(static_cast<uint32_t>(gltfSkin.joints[jointIt] - data.nodes));
		skin.inverseBindMatrices.assign(skin.joints.size(), mesh::kIdentityTransform);
		if (const auto* accessor = gltfSkin.inverse_bind_matrices; accessor != nullptr && accessor->type == cgltf_type_mat4)
		{
			std::vector<float> values(accessor->count * 16);
			if (cgltf_accessor_unpack_floats(accessor, values.data(), values.size()) == values.size())
				for (size_t jointIt = 0; jointIt < std::min<size_t>(accessor->count, skin.joints.size()); jointIt++)
					skin.inverseBindMatrices[jointIt] = glm::make_mat4(&values[jointIt * 16]);
		}
		mesh.animation.jointCount += static_cast<uint32_t>(skin.joints.size());

		auto index = static_cast<int32_t>(mesh.animation.skins.size());
		mesh.animation.skins.push_back(std::move(skin));
		skinIndices.emplace(key, index);
		return index;
	};

	{
		ZoneScopedN("gltf::Import::nodes");

		std::vector<const cgltf_node*> stack(roots.rbegin(), roots.rend());
		while (!stack.empty())
		{
			const auto* node = stack.back();
			stack.pop_back();
			// hidden, unless an animation shows it (see NodeVisibility)
			if (IsHidden(*node) && visibilityMoves[node - data.nodes] == 0)
				continue;
			for (auto childIt = node->children_count; childIt > 0; childIt--)
				stack.push_back(node->children[childIt - 1]);

			if (node->camera != nullptr)
			{
				// animated where its node moves, or its values do
				auto& camera = mesh.cameras.emplace_back(SceneCameraOf(*node, data));
				camera.animated = nodeMoves(node) || std::ranges::any_of(mesh.animation.pointerTargets, [&camera](const ScenePointerTarget& target)
				{ return target.kind == ScenePointerTarget::Kind::kCamera && target.index == camera.source; });
			}
			if (node->light != nullptr)
			{
				// a light under a node that moves follows it (and its visibility)
				if (nodeMoves(node))
					mesh.animation.lightLinks.push_back(
						{.light = static_cast<uint32_t>(mesh.lights.size()), .node = static_cast<uint32_t>(node - data.nodes)});
				mesh.lights.push_back(SceneLightOf(*node, data));
			}

			if (node->mesh == nullptr)
				continue;

			auto nodeIndex = static_cast<uint32_t>(node - data.nodes);

			// a skinned mesh is placed by its joints, not its node: its vertices stay in the mesh's space
			Matrix world = mesh::kIdentityTransform;
			Part instances{};
			if (node->skin != nullptr)
				instances.skin = skinOf(*node->skin);
			else
				cgltf_node_transform_world(node, glm::value_ptr(world));

			// a node's morph target weights override its mesh's defaults
			auto weights = node->weights_count > 0 ? std::span<const cgltf_float>(node->weights, node->weights_count)
												   : std::span<const cgltf_float>(node->mesh->weights, node->mesh->weights_count);

			std::string meshName = node->mesh->name != nullptr ? node->mesh->name : std::format("{}", node->mesh - data.meshes);

			// animated weights: the node's morph weights (its defaults, padded with zeros), and its primitives' deltas, which
			// the vertex shader weighs
			if (morphsMove[nodeIndex] != 0)
			{
				cgltf_size targetCount = 0;
				for (cgltf_size primitiveIt = 0; primitiveIt < node->mesh->primitives_count; primitiveIt++)
					targetCount = std::max(targetCount, node->mesh->primitives[primitiveIt].targets_count);
				if (targetCount > 0)
				{
					instances.morphTargets = static_cast<uint32_t>(targetCount);
					instances.morphWeightBase = static_cast<uint32_t>(mesh.morphWeights.size());
					mesh.animation.morphs.push_back(
						{.node = nodeIndex, .weightBase = instances.morphWeightBase, .weightCount = instances.morphTargets});
					for (cgltf_size targetIt = 0; targetIt < targetCount; targetIt++)
						mesh.morphWeights.push_back(targetIt < weights.size() ? weights[targetIt] : 0.0F);
				}
			}

			// instanced meshes (EXT_mesh_gpu_instancing) are drawn instanced: their vertices once, in the node's space, and
			// a transform per instance (the node's times the instance's), the mirroring ones last (see mesh::Submesh). so
			// is a mesh an animation moves, with one instance, linked to its node.
			auto transforms = node->has_mesh_gpu_instancing && instances.skin < 0 ? InstanceTransforms(node->mesh_gpu_instancing)
																				   : std::nullopt;
			if (node->has_mesh_gpu_instancing && !transforms && !std::exchange(instancingWarned, true))
				warn("mesh {}: its instances (EXT_mesh_gpu_instancing) can't be read, it is drawn once", meshName);
			bool moving = instances.skin < 0 && nodeMoves(node);
			// a volume's thickness (KHR_materials_volume) is in the mesh's units, so it scales with the node: the shader
			// scales it by its instance's transform, so a scaled node with a volume material is drawn as an instance of
			// it rather than flattened (DragonAttenuation's dragon, at a quarter of its size, came out four times as thick)
			bool scaledVolume = false;
			if (instances.skin < 0 && !moving && !transforms)
			{
				bool hasVolume = false;
				for (cgltf_size primitiveIt = 0; primitiveIt < node->mesh->primitives_count; primitiveIt++)
					if (const auto* material = node->mesh->primitives[primitiveIt].material; material != nullptr && material->has_volume)
						hasVolume = true;
				scaledVolume = hasVolume && std::abs(core::Cbrt(std::abs(Determinant(world))) - 1.0) > 1e-4;
			}
			if (moving || scaledVolume || (transforms && !transforms->empty()))
			{
				// each instance's transform within the node, and at rest in world space
				auto locals = transforms && !transforms->empty() ? std::move(*transforms) : std::vector<Matrix>{mesh::kIdentityTransform};
				std::vector<size_t> order(locals.size());
				std::iota(order.begin(), order.end(), 0);
				auto mirrored = std::ranges::stable_partition(
					order, [&](size_t i) { return Determinant(world * locals[i]) >= 0.0; });
				instances.firstInstance = static_cast<uint32_t>(mesh.instances.size());
				instances.instanceCount = static_cast<uint32_t>(order.size());
				instances.mirroredInstanceCount = static_cast<uint32_t>(mirrored.size());
				for (auto i : order)
				{
					if (moving)
						mesh.animation.instanceLinks.push_back(SceneInstanceLink{
							.instance = static_cast<uint32_t>(mesh.instances.size()), .node = nodeIndex, .local = locals[i]});
					mesh.instances.push_back(world * locals[i]);
				}
				world = mesh::kIdentityTransform;
			}

			for (cgltf_size primitiveIt = 0; primitiveIt < node->mesh->primitives_count; primitiveIt++)
				addPrimitive(node->mesh->primitives[primitiveIt], world, weights, meshName, instances);

			if (isCancelled())
				return std::unexpected("cancelled");
		}
	}

	if (skippedPrimitives > 0)
		warn("{} primitives skipped (unreadable data)", skippedPrimitives);
	// the loaded scene's bodies (KHR_physics_rigid_bodies), parents before children: a moving one per node with a motion,
	// and a still one per collider with no motion above it; a collider joins the nearest body above it, or its own node's
	if (std::ranges::any_of(nodePhysics, [](const NodePhysics& node) { return node.motion || node.collider; }))
	{
		ZoneScopedN("gltf::Import::physics");

		auto shapes = ImplicitShapes(data);
		mesh.physics.materials = PhysicsMaterials(data);
		auto worldOf = [](const cgltf_node& node)
		{
			Matrix world;
			cgltf_node_transform_world(&node, glm::value_ptr(world));
			return world;
		};
		std::vector<int32_t> bodyOf(data.nodes_count, -1); // a moving node's body
		// a body at its node, its scale left to its colliders, and to its motion's center and velocity (from its node's
		// space to its own)
		auto bodyAt = [&](const cgltf_node& node, std::optional<physics::Motion> motion)
		{
			auto placement = PlacementOf(worldOf(node));
			if (motion)
			{
				if (motion->centerOfMass)
					*motion->centerOfMass *= placement.scale;
				motion->linearVelocity *= placement.scale;
			}
			return physics::Body{
				.node = static_cast<uint32_t>(&node - data.nodes),
				.position = placement.position,
				.rotation = placement.rotation,
				.scale = placement.scale,
				.motion = std::move(motion),
			};
		};
		size_t unread = 0;
		size_t skippedColliders = 0;
		std::vector<size_t> jointNodes; // (made once every body is)
		std::vector<const cgltf_node*> stack(roots.rbegin(), roots.rend());
		while (!stack.empty())
		{
			const auto* node = stack.back();
			stack.pop_back();
			for (auto childIt = node->children_count; childIt > 0; childIt--)
				stack.push_back(node->children[childIt - 1]);

			auto nodeIndex = static_cast<size_t>(node - data.nodes);
			const auto& own = nodePhysics[nodeIndex];
			unread += own.unread ? 1 : 0;
			if (own.joint || own.connectedNode)
				jointNodes.push_back(nodeIndex);
			if (own.motion)
			{
				bodyOf[nodeIndex] = static_cast<int32_t>(mesh.physics.bodies.size());
				mesh.physics.bodies.push_back(bodyAt(*node, own.motion));
			}
			if (!own.collider)
				continue;

			// the body it joins, or a still one of its own, added once the collider is made
			int32_t body = -1;
			for (const auto* above = node; above != nullptr && body < 0; above = above->parent)
				body = bodyOf[above - data.nodes];
			auto still = body < 0 ? std::optional(bodyAt(*node, std::nullopt)) : std::nullopt;
			auto& owner = still ? *still : mesh.physics.bodies[static_cast<size_t>(body)];
			// the collider's node in its body's space: the body's scale is its colliders'
			Matrix local = glm::inverse(glm::translate(Matrix(1.0F), owner.position) * glm::mat4_cast(owner.rotation)) * worldOf(*node);

			physics::Collider collider{.node = static_cast<uint32_t>(nodeIndex)};
			if (own.material && *own.material < mesh.physics.materials.size())
				collider.material = static_cast<int32_t>(*own.material);
			else if (own.material)
				warn("node {}: its physics material {} doesn't exist, it takes the default", nodeIndex, *own.material);
			if (own.shape && *own.shape < shapes.size() && shapes[*own.shape])
			{
				auto placement = PlacementOf(local);
				// a node scaled to nothing disables its shape (not a skipped one: the extension's way to turn it off)
				if (placement.scale == glm::vec3(0.0F))
					continue;
				collider.shape = *shapes[*own.shape];
				collider.position = placement.position;
				collider.rotation = placement.rotation;
				collider.scale = glm::abs(placement.scale);
			}
			else if (!own.shape && own.geometryNode && *own.geometryNode < data.nodes_count)
			{
				// the node's meshes and its descendants', at rest, in the collider's node's space, then its body's
				physics::Triangles triangles{.convexHull = own.convexHull};
				std::vector<std::pair<const cgltf_node*, Matrix>> meshNodes{{&data.nodes[*own.geometryNode], local}};
				while (!meshNodes.empty())
				{
					auto [meshNode, transform] = meshNodes.back();
					meshNodes.pop_back();
					for (cgltf_size childIt = 0; childIt < meshNode->children_count; childIt++)
					{
						Matrix child;
						cgltf_node_transform_local(meshNode->children[childIt], glm::value_ptr(child));
						meshNodes.emplace_back(meshNode->children[childIt], transform * child);
					}
					if (meshNode->mesh == nullptr)
						continue;
					bool mirrored = Determinant(transform) < 0.0;
					for (cgltf_size primitiveIt = 0; primitiveIt < meshNode->mesh->primitives_count; primitiveIt++)
					{
						auto read = TrianglesOf(meshNode->mesh->primitives[primitiveIt], data);
						if (!read)
						{
							warn("node {}: a primitive of its collider's mesh is skipped: {}", nodeIndex, read.error());
							continue;
						}
						auto base = static_cast<uint32_t>(triangles.positions.size());
						for (const auto& position : read->positions)
							triangles.positions.emplace_back(transform * glm::vec4(position, 1.0F));
						for (const auto& [first, second, third] : read->triangles)
							triangles.indices.insert(
								triangles.indices.end(),
								{base + first, base + (mirrored ? third : second), base + (mirrored ? second : third)});
					}
				}
				if (triangles.indices.empty())
				{
					skippedColliders++;
					continue;
				}
				collider.shape = std::move(triangles);
			}
			else
			{
				skippedColliders++;
				continue;
			}
			owner.colliders.push_back(std::move(collider));
			if (still)
				mesh.physics.bodies.push_back(std::move(*still));
		}
		// the joints: each frame its node's in the space of the nearest moving body above it, else in the world. one whose frames
		// are both the world's (nothing to move) or both one body's joins nothing
		auto definitions = PhysicsJoints(data);
		auto frameOf = [&](size_t nodeIndex)
		{
			int32_t body = physics::Joint::kWorld;
			for (const auto* above = &data.nodes[nodeIndex]; above != nullptr && body < 0; above = above->parent)
				body = bodyOf[above - data.nodes];
			Matrix frame = worldOf(data.nodes[nodeIndex]);
			if (body >= 0)
			{
				const auto& owner = mesh.physics.bodies[static_cast<size_t>(body)];
				frame = glm::inverse(glm::translate(Matrix(1.0F), owner.position) * glm::mat4_cast(owner.rotation)) * frame;
			}
			return std::pair(body, PlacementOf(frame));
		};
		size_t skippedJoints = 0;
		size_t drivenJoints = 0;
		for (size_t nodeIndex : jointNodes)
		{
			const auto& own = nodePhysics[nodeIndex];
			if (!own.connectedNode || *own.connectedNode >= data.nodes_count || !own.joint || *own.joint >= definitions.size() ||
				!definitions[*own.joint].limits)
			{
				skippedJoints++;
				continue;
			}
			drivenJoints += definitions[*own.joint].drives ? 1 : 0;
			auto [body, frame] = frameOf(nodeIndex);
			auto [connectedBody, connectedFrame] = frameOf(*own.connectedNode);
			if (body == connectedBody)
				continue;
			mesh.physics.joints.push_back(physics::Joint{
				.node = static_cast<uint32_t>(nodeIndex),
				.body = body,
				.position = frame.position,
				.rotation = frame.rotation,
				.connectedBody = connectedBody,
				.connectedPosition = connectedFrame.position,
				.connectedRotation = connectedFrame.rotation,
				.limits = *definitions[*own.joint].limits,
				.collide = own.enableCollision,
			});
		}
		if (unread > 0)
			warn("{} nodes' physics triggers or collision filters (KHR_physics_rigid_bodies) aren't read", unread);
		if (skippedJoints > 0)
			warn("{} joints skipped: no connected node, or a joint that doesn't exist or whose limits can't be read", skippedJoints);
		if (drivenJoints > 0)
			warn("{} joints' drives aren't read (their limits are)", drivenJoints);
		if (skippedColliders > 0)
			warn("{} colliders skipped: their geometry names no shape or mesh that can be read", skippedColliders);
	}

	// what moves: all the nodes (by their gltf index), and the animations' translation, rotation and scale channels, and
	// the physics' moving bodies'
	auto bodyMoves = [](const physics::Body& body) { return body.motion.has_value(); };
	if (!mesh.animation.Empty() || std::ranges::any_of(mesh.physics.bodies, bodyMoves))
	{
		for (cgltf_size nodeIt = 0; nodeIt < data.nodes_count; nodeIt++)
		{
			const auto& gltfNode = data.nodes[nodeIt];
			auto& node = mesh.animation.nodes.emplace_back();
			node.parent = gltfNode.parent != nullptr ? static_cast<int32_t>(gltfNode.parent - data.nodes) : -1;
			if (gltfNode.has_matrix)
			{
				node.hasMatrix = true;
				node.matrix = glm::make_mat4(gltfNode.matrix);
			}
			if (gltfNode.has_translation)
				node.translation = glm::make_vec3(gltfNode.translation);
			if (gltfNode.has_rotation)
				node.rotation = glm::make_quat(gltfNode.rotation);
			if (gltfNode.has_scale)
				node.scale = glm::make_vec3(gltfNode.scale);
		}
	}
	size_t ignoredChannels = 0;
	for (cgltf_size animationIt = 0; animationIt < data.animations_count && !mesh.animation.Empty(); animationIt++)
	{
		const auto& gltfAnimation = data.animations[animationIt];
		auto& animation = mesh.animation.animations.emplace_back();
		animation.name = gltfAnimation.name != nullptr ? gltfAnimation.name : std::format("animation {}", animationIt);
		for (cgltf_size channelIt = 0; channelIt < gltfAnimation.channels_count; channelIt++)
		{
			const auto& gltfChannel = gltfAnimation.channels[channelIt];
			SceneAnimationChannel channel;
			size_t components = 3;
			// KHR_animation_pointer's channels have no target node or path in cgltf: the pointer's, or a ScenePointerTarget
			const cgltf_node* targetNode = gltfChannel.target_node;
			auto targetPath = gltfChannel.target_path;
			std::optional<int32_t> pointerTarget;
			if (animationIt < parsedPointers.size() && channelIt < parsedPointers[animationIt].size())
			{
				const auto& parsedPointer = parsedPointers[animationIt][channelIt];
				switch (parsedPointer.kind)
				{
				case ParsedPointer::Kind::kNodeTranslation: targetPath = cgltf_animation_path_type_translation; break;
				case ParsedPointer::Kind::kNodeRotation: targetPath = cgltf_animation_path_type_rotation; break;
				case ParsedPointer::Kind::kNodeScale: targetPath = cgltf_animation_path_type_scale; break;
				case ParsedPointer::Kind::kNodeWeights: targetPath = cgltf_animation_path_type_weights; break;
				case ParsedPointer::Kind::kNone: break;
				default: pointerTarget = parsedPointer.target; break;
				}
				if (parsedPointer.kind != ParsedPointer::Kind::kNone && !pointerTarget)
					targetNode = &data.nodes[parsedPointer.index];
			}
			if (pointerTarget && *pointerTarget >= 0)
			{
				channel.path = SceneAnimationChannel::Path::kPointer;
				components = mesh.animation.pointerTargets[*pointerTarget].valueCount;
				targetPath = cgltf_animation_path_type_invalid;
			}
			else switch (targetPath)
			{
			case cgltf_animation_path_type_translation: channel.path = SceneAnimationChannel::Path::kTranslation; break;
			case cgltf_animation_path_type_rotation:
				channel.path = SceneAnimationChannel::Path::kRotation;
				components = 4;
				break;
			case cgltf_animation_path_type_scale: channel.path = SceneAnimationChannel::Path::kScale; break;
			case cgltf_animation_path_type_weights:
			{
				// a node whose morphs are weighed on the gpu (see SceneMorph)
				channel.path = SceneAnimationChannel::Path::kWeights;
				auto morph = std::ranges::find(
					mesh.animation.morphs, targetNode != nullptr ? static_cast<uint32_t>(targetNode - data.nodes) : ~0U, &SceneMorph::node);
				components = morph != mesh.animation.morphs.end() ? morph->weightCount : 0;
				break;
			}
			default: components = 0; break;
			}
			const auto* sampler = gltfChannel.sampler;
			if (components == 0 || (targetNode == nullptr && !pointerTarget) || sampler == nullptr || sampler->input == nullptr ||
				sampler->output == nullptr)
			{
				ignoredChannels++;
				continue;
			}
			channel.node = pointerTarget ? static_cast<uint32_t>(*pointerTarget) : static_cast<uint32_t>(targetNode - data.nodes);
			channel.interpolation = sampler->interpolation == cgltf_interpolation_type_step ? SceneAnimationChannel::Interpolation::kStep
								  : sampler->interpolation == cgltf_interpolation_type_cubic_spline
									  ? SceneAnimationChannel::Interpolation::kCubicSpline
									  : SceneAnimationChannel::Interpolation::kLinear;
			channel.times.resize(sampler->input->count);
			// by the accessor's own type: weights are scalars, weightCount of them per key
			channel.values.resize(sampler->output->count * cgltf_num_components(sampler->output->type));
			auto valuesPerKey = components * (channel.interpolation == SceneAnimationChannel::Interpolation::kCubicSpline ? 3 : 1);
			if (cgltf_accessor_unpack_floats(sampler->input, channel.times.data(), channel.times.size()) != channel.times.size() ||
				cgltf_accessor_unpack_floats(sampler->output, channel.values.data(), channel.values.size()) != channel.values.size() ||
				channel.values.size() != channel.times.size() * valuesPerKey)
			{
				ignoredChannels++;
				continue;
			}
			if (!channel.times.empty())
				animation.duration = std::max(animation.duration, channel.times.back());
			animation.channels.push_back(std::move(channel));
		}
	}
	if (data.animations_count > 0 && mesh.animation.Empty())
		warn("{} animations are ignored (they move nothing drawn)", data.animations_count);
	if (ignoredChannels > 0)
		warn("{} animation channels are ignored (unreadable, or KHR_animation_pointer to what isn't drawn)", ignoredChannels);
	if (!unsupportedPointers.empty())
		warn(
			"{} KHR_animation_pointer targets aren't supported, e.g. {}", unsupportedPointers.size(),
			unsupportedPointers.front());
	if (normalArea > 0.0)
		stats.windingAgreement = agreeingArea / normalArea;

	// the parts in material order (-1 last), then by topology: one submesh per material and topology
	{
		ZoneScopedN("gltf::Import::merge");

		size_t vertexTotal = 0;
		size_t indexTotal = 0;
		for (const auto& part : parts)
		{
			vertexTotal += part.vertices.size();
			indexTotal += part.indices.size();
		}
		mesh.vertices.reserve(vertexTotal);
		mesh.indices.reserve(indexTotal);

		auto bucketOf = [&mesh](int32_t material) { return material >= 0 ? static_cast<size_t>(material) : mesh.materials.size(); };
		std::ranges::stable_sort(
			parts, {},
			[&bucketOf](const Part& part)
			{
				return std::tuple(
					bucketOf(part.material), part.topology, part.firstInstance, part.skin, part.morphTargets, part.morphWeightBase);
			});

		bool anySkinned = std::ranges::any_of(parts, [](const Part& part) { return part.skin >= 0; });
		// skinned vertices are bounded where their joints put them at rest, not in the mesh's (bind) space
		auto restJoints = anySkinned ? RestJoints(mesh.animation) : std::vector<SceneMatrix>{};
		bool firstVertex = true;
		for (auto& part : parts)
		{
			if (part.indices.empty())
				continue;

			// parts with the same morph weights share a submesh: their delta rows follow their vertices
			if (mesh.submeshes.empty() || mesh.submeshes.back().material != part.material ||
				mesh.submeshes.back().topology != part.topology || mesh.submeshes.back().firstInstance != part.firstInstance ||
				mesh.submeshes.back().skin != part.skin || mesh.submeshes.back().morphTargetCount != part.morphTargets ||
				mesh.submeshes.back().morphWeightBase != part.morphWeightBase)
				mesh.submeshes.push_back(Submesh{
					.firstIndex = static_cast<uint32_t>(mesh.indices.size()),
					.indexCount = 0,
					.material = part.material,
					.topology = part.topology,
					.firstInstance = part.firstInstance,
					.instanceCount = part.instanceCount,
					.mirroredInstanceCount = part.mirroredInstanceCount,
					.skin = part.skin,
					.morphTargetCount = part.morphTargets,
					.morphDeltaBase = static_cast<uint32_t>(mesh.morphDeltas.size()),
					.morphFirstVertex = static_cast<uint32_t>(mesh.vertices.size()),
					.morphWeightBase = part.morphWeightBase});
			if (part.morphTargets > 0)
				mesh.morphDeltas.insert(mesh.morphDeltas.end(), part.morphDeltas.begin(), part.morphDeltas.end());

			auto vertexOffset = static_cast<uint32_t>(mesh.vertices.size());
			for (auto index : part.indices)
				mesh.indices.push_back(vertexOffset + index);
			mesh.submeshes.back().indexCount += static_cast<uint32_t>(part.indices.size());

			auto addToBounds = [&mesh, &firstVertex](const glm::vec3& position)
			{
				if (std::exchange(firstVertex, false))
				{
					mesh.bounds.SetMin(position);
					mesh.bounds.SetMax(mesh.bounds.GetMin());
				}
				else
				{
					mesh.bounds.Merge(position);
				}
			};
			// where a vertex can go: at rest, and with animated morph targets, as far as their weights (0 to 1) take it
			// each way
			auto reach = [&part](size_t vertexIt, auto&& visit)
			{
				auto position = glm::make_vec3(part.vertices[vertexIt].position);
				visit(position);
				if (part.morphTargets == 0)
					return;
				auto low = position;
				auto high = position;
				for (uint32_t targetIt = 0; targetIt < part.morphTargets; targetIt++)
				{
					auto delta = glm::make_vec3(part.morphDeltas[(vertexIt * part.morphTargets) + targetIt].position);
					low += glm::min(delta, 0.0F);
					high += glm::max(delta, 0.0F);
				}
				visit(low);
				visit(high);
			};
			if (part.skin >= 0 && part.skinVertices.size() == part.vertices.size())
			{
				auto jointBase = mesh.animation.skins[part.skin].jointBase;
				for (size_t vertexIt = 0; vertexIt < part.vertices.size(); vertexIt++)
					reach(vertexIt, [&](const auto& position) { addToBounds(SkinPosition(restJoints, jointBase, part.skinVertices[vertexIt], position)); });
			}
			else if (part.firstInstance == 0)
			{
				for (size_t vertexIt = 0; vertexIt < part.vertices.size(); vertexIt++)
					reach(vertexIt, addToBounds);
			}
			else if (!part.vertices.empty())
			{
				// the corners of its bounds at each instance
				glm::dvec3 min(std::numeric_limits<double>::max());
				glm::dvec3 max(std::numeric_limits<double>::lowest());
				for (size_t vertexIt = 0; vertexIt < part.vertices.size(); vertexIt++)
					reach(
						vertexIt,
						[&](const glm::vec3& position)
						{
							min = glm::min(min, glm::dvec3(position));
							max = glm::max(max, glm::dvec3(position));
						});
				for (uint32_t instanceIt = part.firstInstance; instanceIt < part.firstInstance + part.instanceCount; instanceIt++)
					for (uint32_t corner = 0; corner < 8; corner++)
					{
						glm::dvec3 p{(corner & 1U) != 0 ? max.x : min.x, (corner & 2U) != 0 ? max.y : min.y, (corner & 4U) != 0 ? max.z : min.z};
						addToBounds(glm::vec3(TransformPoint(mesh.instances[instanceIt], p)));
					}
			}
			mesh.vertices.insert(mesh.vertices.end(), part.vertices.begin(), part.vertices.end());
			// skin vertices for all vertices if any are skinned (zero weights for the others)
			if (anySkinned)
			{
				if (part.skinVertices.size() == part.vertices.size())
					mesh.skinVertices.insert(mesh.skinVertices.end(), part.skinVertices.begin(), part.skinVertices.end());
				else
					mesh.skinVertices.resize(mesh.skinVertices.size() + part.vertices.size());
			}

			std::vector<VertexP3fN3fTa4fT014fC4f>().swap(part.vertices);
			std::vector<SkinVertex>().swap(part.skinVertices);
			std::vector<MorphDelta>().swap(part.morphDeltas);
			std::vector<uint32_t>().swap(part.indices);
		}
	}

	return mesh;
}

std::expected<std::vector<std::byte>, std::string> EmbeddedImage(const std::filesystem::path& path, uint32_t index)
{
	auto parsed = detail::Parse(path);
	if (!parsed)
		return std::unexpected(parsed.error());
	auto& data = **parsed;
	if (index >= data.images_count)
		return std::unexpected(std::format("{} has no image {}", path.string(), index));

	cgltf_options options = detail::Options();
	if (auto result = cgltf_load_buffers(&options, &data, path.string().c_str()); result != cgltf_result_success)
		return std::unexpected(std::format("failed to load the buffers of {}: {}", path.string(), detail::ToString(result)));

	auto embedded = detail::ReadEmbedded(data.images[index]);
	if (!embedded)
		return std::unexpected(std::format("{}: image {}: {}", path.string(), index, embedded.error()));
	return std::move(embedded->bytes);
}

std::optional<std::string> UnsupportedRequiredExtension(const std::filesystem::path& path)
{
	auto parsed = detail::Parse(path);
	if (!parsed)
		return std::nullopt; // Import reports it

	const auto& data = **parsed;
	for (cgltf_size extensionIt = 0; extensionIt < data.extensions_required_count; extensionIt++)
		if (std::string_view extension = data.extensions_required[extensionIt]; !detail::IsSupportedRequiredExtension(extension))
			return std::string(extension);
	return std::nullopt;
}

std::vector<std::string> VariantNames(const std::filesystem::path& path)
{
	std::vector<std::string> names;
	if (auto parsed = detail::Parse(path))
		for (cgltf_size variantIt = 0; variantIt < (**parsed).variants_count; variantIt++)
			names.emplace_back((**parsed).variants[variantIt].name != nullptr ? (**parsed).variants[variantIt].name : std::format("Variant {}", variantIt));
	return names;
}

bool HasCameras(const std::filesystem::path& path)
{
	auto parsed = detail::Parse(path);
	return parsed && std::ranges::any_of(std::span((**parsed).nodes, (**parsed).nodes_count), [](const cgltf_node& node) { return node.camera != nullptr; });
}

bool HasWaterLine(const std::filesystem::path& path)
{
	auto parsed = detail::Parse(path);
	return parsed && std::ranges::any_of(
						 std::span((**parsed).scenes, (**parsed).scenes_count),
						 [](const cgltf_scene& scene) { return scene.extras.data != nullptr && detail::JsonValue(scene.extras.data, "waterLine").has_value(); });
}

std::vector<std::filesystem::path> BufferFiles(const std::filesystem::path& path)
{
	std::vector<std::filesystem::path> files;

	auto parsed = detail::Parse(path);
	if (!parsed)
		return files;

	const auto& data = **parsed;
	for (cgltf_size bufferIt = 0; bufferIt < data.buffers_count; bufferIt++)
		if (const char* uri = data.buffers[bufferIt].uri; uri != nullptr && !detail::IsDataUri(uri))
			files.push_back(path.parent_path() / detail::UriPath(uri));

	std::ranges::sort(files);
	files.erase(std::ranges::unique(files).begin(), files.end());

	return files;
}

std::vector<std::filesystem::path> ImageFiles(const std::filesystem::path& path)
{
	std::vector<std::filesystem::path> files;

	auto parsed = detail::Parse(path);
	if (!parsed)
		return files;

	const auto& data = **parsed;
	for (cgltf_size imageIt = 0; imageIt < data.images_count; imageIt++)
		if (const char* uri = data.images[imageIt].uri; uri != nullptr && !detail::IsDataUri(uri))
			files.push_back(path.parent_path() / detail::UriPath(uri));

	std::ranges::sort(files);
	files.erase(std::ranges::unique(files).begin(), files.end());

	return files;
}

} // namespace asset::gltf
