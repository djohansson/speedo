#pragma once

#include <asset/physics.h>
#include <asset/sceneanimation.h>
#include <asset/scenecamera.h>
#include <asset/scenelight.h>
#include <asset/shaders/vertex.h>
#include <asset/textureref.h>

#include <core/bounds.h>
#include <core/cancelled.h>
#include <core/glm_extra.h>

#include <glm/mat4x4.hpp>
#include <glm/vec3.hpp>

#include <array>
#include <cstdint>
#include <expected>
#include <filesystem>
#include <optional>
#include <string>
#include <vector>

// what the model importers (obj::Import, gltf::Import) produce: a triangle mesh in the renderer's conventions
// (counter-clockwise front faces, y up, v = 0 at the top of the image), with its materials baked into the vertex colors
namespace asset::mesh
{

struct Material
{
	std::string name;
	// the color, already multiplied into the vertex colors: obj Kd and d (or 1 - Tr), gltf baseColorFactor
	glm::vec3 diffuse{1.0F, 1.0F, 1.0F};
	float dissolve = 1.0F;
	// the textures the material names (see TextureRef), empty if it names none
	TextureRef diffuseTexture; // obj map_Kd, gltf baseColorTexture
	TextureRef alphaTexture; // obj map_d
	TextureRef normalTexture; // obj norm, gltf normalTexture: a normal map
	float normalScale = 1.0F; // gltf normalTexture.scale: scales the normal map's x and y (0 flattens it)
	// light the surface gives off, added after lighting: obj Ke, gltf emissiveFactor (times KHR_materials_emissive_strength),
	// times the emissive texture's color if there is one. linear, and may be above 1.
	glm::vec3 emissive{0.0F, 0.0F, 0.0F};
	TextureRef emissiveTexture; // obj map_Ke, gltf emissiveTexture
	// gltf occlusionTexture: ambient occlusion in its red channel, which darkens the ambient (indirect) light, by strength
	TextureRef occlusionTexture;
	float occlusionStrength = 1.0F;
	// gltf metallic-roughness: the factors, times the texture's blue (metallic) and green (roughness) channels. obj
	// materials are dielectrics (metallic 0) as rough as their Ns says (Blinn-Phong to GGX: sqrt(2 / (Ns + 2)))
	float metallic = 0.0F;
	float roughness = 1.0F;
	TextureRef metallicRoughnessTexture;
	// the strength of the dielectric specular (the fresnel term, not metals'): gltf KHR_materials_specular's
	// specularFactor, times its specularTexture's alpha; obj Ks (its largest component: 0 is matte, without even a fresnel
	// rim)
	float specular = 1.0F;
	TextureRef specularTexture;
	// the dielectric specular's color at normal incidence is ((ior - 1) / (ior + 1))^2 (0.04 for the default 1.5,
	// KHR_materials_ior) times this color (KHR_materials_specular's specularColorFactor, times its srgb
	// specularColorTexture), at most 1, times the strength
	glm::vec3 specularColor{1.0F, 1.0F, 1.0F};
	TextureRef specularColorTexture;
	float ior = 1.5F;
	// KHR_materials_pbrSpecularGlossiness, for materials without metallic-roughness: a dielectric whose specular color at
	// normal incidence is specularColor itself, and specularColorTexture's rgb (srgb), whose diffuse is scaled by 1 minus
	// that color's largest component, and whose roughness is 1 - glossiness times the texture's alpha
	bool specularGlossiness = false;
	float glossiness = 1.0F;
	// KHR_materials_clearcoat: a clear dielectric layer (ior 1.5) over the rest, of its strength (factor times the
	// texture's red), roughness (factor times the texture's green) and own normal map (else the geometry's normal)
	float clearcoat = 0.0F;
	TextureRef clearcoatTexture;
	float clearcoatRoughness = 0.0F;
	TextureRef clearcoatRoughnessTexture;
	TextureRef clearcoatNormalTexture;
	float clearcoatNormalScale = 1.0F;
	// KHR_materials_sheen: a velvet-like lobe at grazing angles (Charlie), of its color (factor times the srgb
	// texture; black is none) and roughness (factor times the texture's alpha)
	glm::vec3 sheenColor{};
	TextureRef sheenColorTexture;
	float sheenRoughness = 0.0F;
	TextureRef sheenRoughnessTexture;
	// KHR_materials_transmission: how much of the dielectric's diffuse lets the scene behind through instead (factor
	// times the texture's red), refracted by the ior and blurred by the roughness
	float transmission = 0.0F;
	TextureRef transmissionTexture;
	// KHR_materials_volume: the thickness under the surface, in its mesh's space (factor times the texture's green; 0
	// is thin walled: no refraction offset), and the attenuation of the light through it: attenuationColor after
	// attenuationDistance (0: none)
	float thickness = 0.0F;
	TextureRef thicknessTexture;
	glm::vec3 attenuationColor{1.0F, 1.0F, 1.0F};
	float attenuationDistance = 0.0F;
	// KHR_materials_dispersion: the ior's spread over the colors (20 / Abbe number; 0 none)
	float dispersion = 0.0F;
	// KHR_materials_anisotropy: the specular stretched along a direction in the tangent plane, by its strength (factor
	// times the texture's blue) and direction (the texture's red and green, -1 to 1, along the tangent and bitangent,
	// else the tangent), turned by rotation (radians, toward the bitangent)
	float anisotropy = 0.0F;
	float anisotropyRotation = 0.0F;
	TextureRef anisotropyTexture;
	// KHR_materials_iridescence: a thin film's interference over the specular, by its strength (factor times the
	// texture's red), ior and thickness (nanometers: from min to max by the thickness texture's green, else max)
	float iridescence = 0.0F;
	TextureRef iridescenceTexture;
	float iridescenceIor = 1.3F;
	float iridescenceThicknessMin = 100.0F;
	float iridescenceThicknessMax = 400.0F;
	TextureRef iridescenceThicknessTexture;
	// KHR_materials_diffuse_transmission: how much of the diffuse is light through a thin surface from its back
	// (factor times the texture's alpha), tinted by its color (factor times the srgb texture)
	float diffuseTransmission = 0.0F;
	TextureRef diffuseTransmissionTexture;
	glm::vec3 diffuseTransmissionColor{1.0F, 1.0F, 1.0F};
	TextureRef diffuseTransmissionColorTexture;
	// KHR_materials_retroreflection: how much of the specular lobe is turned back towards the light (factor times the
	// texture's red): a blend between the ordinary and the retroreflective lobe, not an intensity
	float retroreflection = 0.0F;
	TextureRef retroreflectionTexture;
	// KHR_materials_volume_scatter: subsurface scattering, with the volume's attenuation as the extinction; the multiple
	// scattering albedo (factor times the srgb texture). drawn as the Khronos sample viewer does, as a diffusion of the
	// diffuse transmission's light (the phase function's anisotropy isn't read: a diffusion has none)
	bool volumeScatter = false;
	glm::vec3 multiscatterColor{0.0F, 0.0F, 0.0F};
	TextureRef multiscatterColorTexture;
	bool unlit = false; // gltf KHR_materials_unlit: drawn in its base color
	TextureRef bumpTexture; // obj map_bump, bump: a height map, or sometimes a normal map
	float bumpScale = 1.0F; // the bump texture's -bm option
	// fragments whose diffuse texture alpha (or alpha texture value) is below this are discarded: 0 for opaque
	// materials (gltf OPAQUE), which ignore the alpha. obj materials are alpha tested where a texture they name may hold
	// transparent pixels (see obj::Import).
	float alphaCutoff = 0.5F;
	// gltf doubleSided: its back faces are drawn too (not culled), lit as seen from behind. obj materials are single sided.
	bool doubleSided = false;
	// gltf BLEND: drawn blended by its alpha (base color times texture alpha), after the opaque ones, back to front by
	// submesh (see ModelSubmesh::center), without writing depth. alphaCutoff is 0.
	bool blend = false;
};

// the indices of one material and topology, contiguous in Mesh::indices
struct Submesh
{
	uint32_t firstIndex = 0;
	uint32_t indexCount = 0;
	int32_t material = -1; // index into Mesh::materials, or -1 for none
	// triangles, lines (pairs of indices) or points. lines and points without normals in the file keep zero normals,
	// which the shader draws unlit (gltf: base color plus emissive)
	PrimitiveTopology topology = PrimitiveTopology::kTriangleList;
	// the instances it is drawn with (see Mesh::instances): one draw of instanceCount instances. the last
	// mirroredInstanceCount of them mirror (a negative determinant), which reverses the winding, so they are drawn
	// separately, with clockwise front faces
	uint32_t firstInstance = 0;
	uint32_t instanceCount = 1;
	uint32_t mirroredInstanceCount = 0;
	// its skin (an index into SceneAnimationData::skins), whose joints move its vertices (kept in the mesh's space,
	// with Mesh::skinVertices), or -1
	int32_t skin = -1;
	// its animated morph targets (see vertex.h's MorphDelta, and SceneMorph), none if morphTargetCount is 0:
	// a row of morphTargetCount deltas per vertex in Mesh::morphDeltas from morphDeltaBase, for its vertices from
	// morphFirstVertex, weighted by the weights from morphWeightBase. the vertices are then unmorphed
	uint32_t morphTargetCount = 0;
	uint32_t morphDeltaBase = 0;
	uint32_t morphFirstVertex = 0;
	uint32_t morphWeightBase = 0;
	// where it is drawn (see Chunk): its vertices' bounds at each of its instances, in world space, which a view whose
	// frustum it is outside of can skip. unless it moves: skinned, morphed, or its instances follow nodes that animations
	// move (or hide), which are drawn whatever their bounds
	Bounds3f bounds;
	bool moves = false;
};

// a column major 4x4 transform, from a submesh's vertices to world space
using Transform = glm::mat4;
inline const Transform kIdentityTransform{1.0F};

// what the import found in the file, and what it had to repair
struct Stats
{
	size_t triangleCount = 0;
	size_t lineCount = 0; // gltf lines, line strips and loops, as line segments
	size_t pointCount = 0;
	size_t degenerateTriangles = 0; // zero area, kept
	size_t droppedTriangles = 0; // referencing vertex data that doesn't exist (and lines and points that do)
	size_t repairedFaces = 0; // obj: of a sphere, that held the points opposite their corners (see objimport.cpp's RepairSphereFaces)
	size_t generatedNormals = 0; // vertices without a normal in the file, computed from the faces around them
	size_t repairedNormals = 0; // normals in the file that can't be used, replaced: zero length or non-finite, or (obj) of a regenerated part
	size_t invalidTangents = 0; // zero length or non-finite tangents in the file (or w = 0), left for the shader to derive
	// gltf: vertices given MikkTSpace tangents, for normal mapped triangles without TANGENT (split where their corners'
	// tangents differ)
	size_t generatedTangents = 0;
	size_t nonFiniteValues = 0; // non-finite positions or texcoords, replaced by zero
	size_t missingTextures = 0; // textures named by a material that don't exist
	// obj: parts (runs of faces with the same material in a shape) whose winding was reversed, since it was clockwise
	// relative to their normals on most of their area, as when an object has been mirrored on export
	size_t flippedParts = 0;
	// of the triangles with normals from the file, the area weighted fraction whose counter-clockwise winding agrees
	// with them (dot(face normal, vertex normals) > 0), after flipping parts. below 1 means some triangles disagree
	// with their normals, which can be fine (e.g. for two sided surfaces). negative if no triangle has normals from the file.
	double windingAgreement = -1.0;
	// obj: of the triangles with normals from the file, the area weighted cosine between a face and its vertex normals'
	// mean, after flipping parts (near 1 for a mesh whose normals follow its faces), negative if none has; and the parts
	// whose normals were generated instead, the mesh's not following its faces (a cosine below a half: normals exported
	// in another frame than the positions, as erato's)
	double normalAlignment = -1.0;
	size_t regeneratedParts = 0;
	std::vector<std::string> warnings; // from the parser, about textures that couldn't be found, and what was skipped
};

struct Mesh
{
	std::vector<VertexP3fN3fTa4fT014fC4f> vertices;
	std::vector<uint32_t> indices; // triangle list
	std::vector<Submesh> submeshes; // ordered by material
	// the instance transforms submeshes are drawn with. 0 is the identity, which all submeshes but the instanced ones
	// (gltf EXT_mesh_gpu_instancing) use: their vertices are in world space. instanced ones keep their vertices in their
	// node's space, and have a range of their own (the node's transform times each instance's).
	std::vector<Transform> instances{kIdentityTransform};
	// gltf: the file's scenes (their names, or "scene <index>"), and which one was loaded. empty for obj files, and gltf
	// files without scenes (whose root nodes are loaded)
	std::vector<std::string> scenes;
	uint32_t scene = 0;
	// gltf: the height of the sea's mean surface (world space, its units), where a model made for the sea has it: the
	// loaded scene's extras' "waterLine"
	std::optional<float> waterLine;
	// gltf KHR_physics_rigid_bodies: what moves and collides (see asset/physics.h), its bodies on the loaded scene's nodes,
	// at rest. a moving body's meshes follow its node as an animated node's do (see SceneAnimationData)
	physics::Bodies physics;
	// gltf KHR_materials_variants: the file's variants (their names), and which one was loaded (none: the default
	// materials)
	std::vector<std::string> variants;
	std::optional<uint32_t> variant;
	std::vector<SceneCamera> cameras; // gltf: the cameras of the scene's nodes, in the order they are visited
	std::vector<SceneLight> lights; // gltf KHR_lights_punctual: the lights of the scene's nodes
	// what moves: the nodes animations move or skins use, with the instances that follow them (see SceneAnimationData)
	SceneAnimationData animation;
	// parallel to vertices if any submesh is skinned (zero weights for the others), else empty
	std::vector<SkinVertex> skinVertices;
	// the animated morph targets' deltas (see Submesh::morphTargetCount), and every SceneMorph's default weights (the
	// node's, else its mesh's)
	std::vector<MorphDelta> morphDeltas;
	std::vector<float> morphWeights;
	std::vector<Material> materials;
	Bounds3f bounds; // of the vertices, in world space (each instanced submesh's at each of its instances)
	bool hasNormals = false; // in the file, for at least one vertex. missing ones are generated (see Stats)
	bool hasTangents = false; // in the file (gltf), for at least one vertex. without them, w = 0 (see the vertex's tangent)
	bool hasTexCoords = false; // in the file, for at least one vertex. missing ones are zero
	bool hasColors = false; // in the file. vertex colors are 1 otherwise
	Stats stats;
};

struct ImportOptions
{
	// gltf: the scene to load (an index into the file's scenes), else its default scene, or the first
	std::optional<size_t> scene;
	// gltf KHR_materials_variants: the variant whose materials the primitives take (an index into the file's variants),
	// else their own (the default materials)
	std::optional<size_t> variant;
};

// whether path is a model file Import takes, by its extension (.obj, .gltf, .glb)
[[nodiscard]] bool IsModelFile(const std::filesystem::path& path);

// imports a model file with the importer for its extension. returns an error message if the file can't be read or
// parsed, or if cancelled() returns true.
[[nodiscard]] std::expected<Mesh, std::string> Import(
	const std::filesystem::path& path, const ImportOptions& options = {}, core::CancelledFn cancelled = core::NeverCancelled);

// why Import can't load path at all, before trying (a gltf file requiring an unsupported extension), if it can't
[[nodiscard]] std::optional<std::string> Unsupported(const std::filesystem::path& path);

// a model file's material variants' names (a gltf file's KHR_materials_variants, see ImportOptions::variant), cheaply: what
// the client offers to lay out as it opens the file, and SPEEDO_AUTOLOAD_VARIANTS=all takes (see Scene::LoadVariants)
[[nodiscard]] std::vector<std::string> VariantNames(const std::filesystem::path& path);

// whether a model file brings its own camera (a gltf file's nodes carry one: Import's Mesh::cameras, which the views
// look through as it opens), cheaply: the client opens it with the pinhole lens, at the camera's field of view
[[nodiscard]] bool HasCameras(const std::filesystem::path& path);

// whether a model file is made for the sea (a gltf file's scene names its water line: Mesh::waterLine), cheaply: the
// client opens it on the ocean
[[nodiscard]] bool HasWaterLine(const std::filesystem::path& path);

// the other files an import of path reads, which a change to must reimport it: an obj file's material files and diffuse
// textures (their headers, for the materials' alpha test), a gltf file's external buffers (images are loaded separately)
[[nodiscard]] std::vector<std::filesystem::path> Dependencies(const std::filesystem::path& path);

// at most this many triangles in a chunk (see Chunk). each draw costs about a microsecond of gpu time on KosmicKrisp, so
// smaller chunks cull finer but cost more where they are seen: on Bistro, 16384 (272 draws for its 2.8 M triangles)
// beat 4096 (776) with everything in view and lost little from the street (see CLAUDE.md, "Culling")
inline constexpr uint32_t kChunkTriangles = 16384;

// splits mesh's submeshes into chunks for culling, and gives each its bounds (Submesh::bounds and moves). the importers
// make one submesh per material, which can span a whole scene (a building's bricks): the triangles of each one that
// doesn't move are ordered by place (meshopt_spatialSortRemap of their centroids) and cut into runs of at most
// maxTriangles, each a submesh like the one it came from, its triangles back in the file's order (which keeps their
// vertex reuse). lines, points and what moves stay whole. the submeshes stay ordered by material and contiguous
void Chunk(Mesh& mesh, uint32_t maxTriangles = kChunkTriangles);

// the image files a model's materials name (an obj's textures, a gltf file's external images): with Dependencies, every
// file a model's render depends on (e.g. for keying a thumbnail of it)
[[nodiscard]] std::vector<std::filesystem::path> ImageFiles(const std::filesystem::path& path);

// what a model file is imported with (its importer's version and its decoders'): part of its cache key, and of anything
// derived from how it looks (e.g. its thumbnail)
[[nodiscard]] std::string ImportVersion(const std::filesystem::path& path);

} // namespace asset::mesh
