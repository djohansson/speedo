#pragma once

#include <gfx/shaders/types/ocean.h>

#include <core/std_extra.h>

#include <array>
#include <cstdint>
#include <span>
#include <vector>

// the ocean's simulation (world/shaders/waves.h, shaders/ocean.h) runs on the cpu (src/tools/oceankernels.slang, compiled
// to c++), behind an interface of plain types, as the environment kernels' (see environmentkernelsbridge.h): slang's
// prelude declares many names globally
namespace oceankernels::bridge
{

using Complex = std::array<float, 2>;

// calls body(index) for each index below count, on several threads (the other side's core::TaskExecutor::ForEach)
using ForEach = core::std_extra::function_ref<void(uint32_t count, core::std_extra::function_ref<void(uint32_t index)> body)>;

// the cascades' mean square amplitudes (OceanAmplitude2) per texel, the cascades one after the other, SHADER_TYPES_OCEAN_SIZE
// each way
[[nodiscard]] std::vector<float> Amplitudes(const OceanData& ocean, ForEach forEach);
// rows of size complex numbers each (a power of 2, at most SHADER_TYPES_OCEAN_SIZE), inverse transformed in place as the gpu's
// stages do (OceanButterfly): x_j = sum of X_k e^(2 pi i jk / size)
void Transform(std::span<Complex> rows, uint32_t size);

// a texel of a surface (OceanSurface): its displacement (x, up, z), its height's slopes (x, z), and its horizontal
// displacement's derivatives (xx, zz, xz) and their Jacobian
struct SurfaceTexel
{
	std::array<float, 3> displacement{};
	std::array<float, 2> slope{};
	std::array<float, 3> derivatives{};
	float jacobian = 0.0F;
};
// the surface of the first cascade's patch, size texels each way (a power of 2, at most 16), at the ocean's time, from its
// texels' initial amplitudes and their mirrors' conjugates (gOceanSpectrum's), as the gpu's passes make it
[[nodiscard]] std::vector<SurfaceTexel> Surface(const OceanData& ocean, std::span<const std::array<float, 4>> spectrum, uint32_t size);

// a level of the surface's clipmap past the finest about an eye (its place across the sea, m) at a finest spacing (m), as its
// vertices place it (OceanPlaceVertex): its ring's quads (each's first grid point, each way in the level's spacing from the
// world's origin), and the grid points around the edge of the level inside it and around its own hole's edge, each moved toward
// its coarser level's place (x, z in its level's spacing, then how far: OceanMorph)
struct ClipmapLevel
{
	std::vector<std::array<int32_t, 2>> quads;
	std::vector<std::array<float, 3>> innerEdge;
	std::vector<std::array<float, 3>> holeEdge;
};
[[nodiscard]] ClipmapLevel Clipmap(std::array<float, 2> eye, float finestSpacing, uint32_t level);

// the water's light by angle over a flat surface (its normal up, y), seen along a view from a light along toLight (unit vectors
// above it), over its light straight down with the light overhead, per channel (OceanWaterAngles, by the ocean's waterPure
// and waterMany)
struct WaterRay
{
	std::array<float, 3> view{};
	std::array<float, 3> toLight{};
};
[[nodiscard]] std::vector<std::array<float, 3>> WaterAngles(const OceanData& ocean, std::span<const WaterRay> rays);
// the sea's lobe (OceanLobeDistribution, OceanLobeSeen; Beckmann's of the alphas along its frame's x and y): its density
// of a facet's normal (per steradian) and Smith's share of a direction's facets that the others don't hide, a pair each
struct LobeCase
{
	std::array<float, 3> facet{0.0F, 0.0F, 1.0F};
	std::array<float, 3> direction{0.0F, 0.0F, 1.0F};
	std::array<float, 2> alphas{};
};
[[nodiscard]] std::vector<std::array<float, 2>> Lobes(std::span<const LobeCase> cases);
// the water's light through a sea's waves (OceanWaterLit): seen along a view through a facet of normal seen, from a light
// along toLight that comes in through a surface of normal into whose shorter waves' slopes along the light's azimuth have
// the given deviation (unit vectors; a flat sea's by default), per unit of the light's irradiance across its way, over the
// water's light straight down with the light overhead, per channel
struct WaterLitRay
{
	std::array<float, 3> view{};
	std::array<float, 3> toLight{};
	std::array<float, 3> seen{0.0F, 1.0F, 0.0F};
	std::array<float, 3> into{0.0F, 1.0F, 0.0F};
	float deviation = 0.0F;
};
[[nodiscard]] std::vector<std::array<float, 3>> WaterLit(const OceanData& ocean, std::span<const WaterLitRay> rays);
// the water's light under a sky alike in every direction (OceanWaterSkyAt) at cosines of the eye's way under the surface from
// the mean surface's normal, apart: a water's whose light straight down is all pure water's, one's whose is all the
// particles', and what a unit of the light scattered many times (waterMany) adds
[[nodiscard]] std::vector<std::array<float, 3>> WaterSkies(std::span<const float> seenUps);
// a cascade's tiles (OceanTilesAt) at places across the sea (m, the place's x and z) for cascades of the given index and size
// (m): the triangle's corners (in the lattice's skewed coordinates), their copies' weights and the weights' gradients (a m,
// along x and z)
struct TilesCase
{
	std::array<float, 2> place{};
	uint32_t cascade = 0;
	float size = 0.0F;
};
struct Tiles
{
	std::array<std::array<int32_t, 2>, 3> corners{};
	std::array<float, 3> weights{};
	std::array<std::array<float, 2>, 3> gradients{};
};
[[nodiscard]] std::vector<Tiles> TilesAt(std::span<const TilesCase> cases);
// what the reference's paths scatter by (shaders/ocean.h): per case the particles' phase function as a scattering sees it
// and how densely their angles are drawn (OceanParticlePhaseSeen and OceanParticleDrawn, per steradian) at the cosine of an
// angle from the way the light goes, and the cosines drawn for a number, the particles' and pure water's
// (OceanParticleCosine, OceanPureCosine); a water's optics (as OceanData::waterOptics') as a scattering sees them
// (OceanSeenOptics); and the particles' table (kOceanParticleCumulative, its first kMostScatterNodeCount nodes) with its
// node count, and the cone's angle (rad), node and share (kOceanParticleCone, ConeNode and ConeShare)
struct ScatterCase
{
	float cosine = 0.0F;
	float number = 0.0F;
};
struct Scatter
{
	struct Case
	{
		float phase = 0.0F;
		float drawn = 0.0F;
		float particleCosine = 0.0F;
		float pureCosine = 0.0F;
	};
	std::vector<Case> cases;
	std::array<float, 3> optics{};
	std::vector<float> cumulative;
	uint32_t nodeCount = 0;
	float cone = 0.0F;
	uint32_t coneNode = 0;
	float coneShare = 0.0F;
};
constexpr uint32_t kMostScatterNodeCount = 128;
[[nodiscard]] Scatter ScatterOf(std::span<const ScatterCase> cases, std::array<float, 3> optics);

} // namespace oceankernels::bridge
