#pragma once

// the materials (MaterialData): their textures' views (TextureView) and flags; and the model's instances (ModelInstance)

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// gMaterialData's size to begin with: the installed model's materials are 1 and up (0 is the default material), and it
// grows to hold them (see Scene's GrowMaterials)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_COUNT, 1024u);

SHADER_CONSTANT(SHADER_TYPES_TEXTURE_VIEW_INDEX_BITS, 12u);
SHADER_CONSTANT(SHADER_TYPES_TEXTURE_VIEW_COUNT, (1u << SHADER_TYPES_TEXTURE_VIEW_INDEX_BITS));

// a texture as a material samples it (see gfx::TextureRef): gTextures[textureId] with gSamplers[samplerId], at its
// texcoord set (texCoord01.xy or .zw) transformed: (u', v') = (dot(uTransform.xyz, (u, v, 1)), dot(vTransform.xyz, (u, v, 1)))
// a normal map whose y points up the image (a KTX2 file's, kept as it is: see gfx::image::Image::normalYUp), which the
// shader flips to the renderer's convention (y down the image, as sampled)
SHADER_CONSTANT(SHADER_TYPES_TEXTURE_VIEW_FLAG_NORMAL_Y_UP, 1u);

SHADER_PUBLIC struct TextureView
{
	alignas(16) FLOAT4(uTransform);
	alignas(16) FLOAT4(vTransform);
	alignas(4) UINT1(textureId);
	alignas(4) UINT1(samplerId);
	alignas(4) UINT1(texCoordSet); // 0 or 1
	alignas(4) UINT1(flags); // SHADER_TYPES_TEXTURE_VIEW_FLAG_*
};

// which of a material's textures it has, each sampled through its view (an index into gTextureViews)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_TEXTURE, 1u); // baseColorView: an srgb color (and alpha), multiplied in, and alpha tested against alphaCutoff
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_ALPHA_TEXTURE, 2u); // alphaView: a mask in r, tested against alphaCutoff
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_NORMAL_TEXTURE, 4u); // normalView: a tangent space normal map, x and y in rg
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_EMISSIVE_TEXTURE, 8u); // emissiveView: an srgb color, times emissive
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_OCCLUSION_TEXTURE, 16u); // occlusionView: ambient occlusion in r, by emissive.w
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE, 32u); // metallicRoughnessView: roughness in r, metallic in g, times the factors
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_UNLIT, 64u); // gltf KHR_materials_unlit: drawn in its base color, without lighting
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SPECULAR_TEXTURE, 128u); // specularView: the specular strength in r, times specular
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SPECULAR_COLOR_TEXTURE, 256u); // specularColorView: an srgb color times specularColor (and glossiness in a)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS, 512u); // specular-glossiness: specularColor is f0, roughness the glossiness
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT, 1024u); // a clearcoat layer (see clearcoat)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_TEXTURE, 2048u); // clearcoatView: the strength in r, times clearcoat.x
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_ROUGHNESS_TEXTURE, 4096u); // clearcoatRoughnessView: the roughness in r, times clearcoat.y
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_NORMAL_TEXTURE, 8192u); // clearcoatNormalView: the layer's normal map, by clearcoat.z
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SHEEN, 16384u); // a sheen lobe (see sheen)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SHEEN_COLOR_TEXTURE, 32768u); // sheenColorView: an srgb color times sheen.rgb
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_SHEEN_ROUGHNESS_TEXTURE, 65536u); // sheenRoughnessView: the roughness in r, times sheen.a
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION, 131072u); // transmission (see transmission)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION_TEXTURE, 262144u); // transmissionView: the factor in r, times transmission.x
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_THICKNESS_TEXTURE, 524288u); // thicknessView: the thickness in r, times transmission.y
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY, 1048576u); // anisotropy (see anisotropy)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY_TEXTURE, 2097152u); // anisotropyView: the direction in rg (0 to 1), the strength in b
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE, 4194304u); // iridescence (see iridescence)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_TEXTURE, 8388608u); // iridescenceView: the factor in r, times iridescence.x
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_THICKNESS_TEXTURE, 16777216u); // iridescenceThicknessView: in r, from iridescence.z to .w
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION, 33554432u); // diffuse transmission (see diffuseTransmission)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_TEXTURE, 67108864u); // diffuseTransmissionView: the factor in r, times .a
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_COLOR_TEXTURE, 134217728u); // diffuseTransmissionColorView: srgb, times .rgb
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION, 268435456u); // retroreflection (see retroreflection)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION_TEXTURE, 536870912u); // retroreflectionView: the weight in r, times retroreflection
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER, 1073741824u); // subsurface scattering (see multiscatterColor)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER_TEXTURE, 2147483648u); // multiscatterColorView: an srgb color times multiscatterColor.rgb
// the layers SHADER_TYPES_LAYERS_EXTENDED's pipelines skip (see Layer): a material with any of them is drawn by the generic
// ones (and shaded by the visibility buffer's generic kernel, see ComputeMainVisibilityClassify)
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_FLAGS_EXTENDED,
	(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT | SHADER_TYPES_MATERIAL_FLAG_SHEEN | SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION | SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY | SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE |
	 SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION | SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION | SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER));
// MaterialData::ocean: the scene's own surfaces of the ocean (gfx's sea material and the seabed's, see Scene), none (0) a
// model's
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_OCEAN_SEA, 1u);
SHADER_CONSTANT(SHADER_TYPES_MATERIAL_OCEAN_SEABED, 2u);

SHADER_PUBLIC struct MaterialData
{
	alignas(16) FLOAT4(color);
	// rgb: linear light added after lighting (may be above 1), times the emissive texture. a: the occlusion strength
	alignas(16) FLOAT4(emissive);
	// rgb: the dielectric specular color (see asset::mesh::Material::specularColor), or with
	// SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS the color at normal incidence itself. a: the index of refraction
	alignas(16) FLOAT4(specularColor);
	// KHR_materials_clearcoat: x the strength, y the roughness, z the normal map's scale
	alignas(16) FLOAT4(clearcoat);
	// KHR_materials_sheen: rgb the color, a the roughness
	alignas(16) FLOAT4(sheen);
	// KHR_materials_transmission, volume and dispersion: x the transmission, y the thickness, z the attenuation
	// distance (0: none), w the dispersion
	alignas(16) FLOAT4(transmission);
	alignas(16) FLOAT4(attenuationColor); // rgb
	// KHR_materials_anisotropy: x the strength, y and z the cosine and sine of the rotation
	alignas(16) FLOAT4(anisotropy);
	// KHR_materials_iridescence: x the factor, y the film's ior, z and w the thickness range (nanometers)
	alignas(16) FLOAT4(iridescence);
	// KHR_materials_diffuse_transmission: rgb the color, a the factor
	alignas(16) FLOAT4(diffuseTransmission);
	alignas(4) UINT1(flags);
	alignas(4) FLOAT1(alphaCutoff); // fragments with a lower texture alpha are discarded: 0 for opaque materials
	alignas(4) FLOAT1(normalScale); // scales the normal map's x and y (gltf normalTexture.scale)
	alignas(4) UINT1(baseColorView);
	alignas(4) UINT1(alphaView);
	alignas(4) UINT1(normalView);
	alignas(4) UINT1(emissiveView);
	alignas(4) UINT1(occlusionView);
	// the glTF metallic-roughness model: 0 to 1 each (perceptual roughness, squared for the brdf). 1 and 0 for obj
	// materials, which are matte. with SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS, roughness is the glossiness
	alignas(4) FLOAT1(metallic);
	alignas(4) FLOAT1(roughness);
	alignas(4) UINT1(metallicRoughnessView);
	alignas(4) FLOAT1(specular); // the dielectric specular's strength (see mesh::Material::specular): 1 by default
	alignas(4) UINT1(specularView);
	alignas(4) UINT1(specularColorView);
	alignas(4) UINT1(clearcoatView);
	alignas(4) UINT1(clearcoatRoughnessView);
	alignas(4) UINT1(clearcoatNormalView);
	alignas(4) UINT1(sheenColorView);
	alignas(4) UINT1(sheenRoughnessView);
	alignas(4) UINT1(transmissionView);
	alignas(4) UINT1(thicknessView);
	alignas(4) UINT1(anisotropyView);
	alignas(4) UINT1(iridescenceView);
	alignas(4) UINT1(iridescenceThicknessView);
	alignas(4) UINT1(diffuseTransmissionView);
	alignas(4) UINT1(diffuseTransmissionColorView);
	// KHR_materials_retroreflection: the blend from the specular lobe to its retroreflective one (see Shade)
	alignas(4) FLOAT1(retroreflection);
	alignas(4) UINT1(retroreflectionView);
	// KHR_materials_volume_scatter: rgb the multiple scattering albedo (with the volume's attenuation, which is the
	// extinction, see SingleScatterAlbedo)
	alignas(16) FLOAT4(multiscatterColor);
	alignas(4) UINT1(multiscatterColorView);
	// the ground plane's pattern (see gfx::model's AddGround): the base color times 1 + checker on its light parts and
	// 1 - checker on its dark ones, box filtered over the pixel (see GroundPattern). 0: none
	alignas(4) FLOAT1(checker);
	// SHADER_TYPES_MATERIAL_OCEAN_SEA: the ocean's surface (see OceanPixelAt): its normal and roughness per pixel from the
	// cascades at its texcoords, its undisplaced place (m across the sea), as its footprint there filters them;
	// SHADER_TYPES_MATERIAL_OCEAN_SEABED: the seabed (see SeabedNormal): its ripples per pixel at its texcoords, its place
	alignas(4) UINT1(ocean);
	// which pattern checker draws (gfx::GroundPattern): 0 squares of a meter, 1 a zigzag's bands
	alignas(4) UINT1(groundPattern);
};

SHADER_PUBLIC struct ModelInstance
{
	alignas(16) FLOAT4X4(modelTransform);
	alignas(16) FLOAT4X4(inverseTransposeModelTransform);
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
