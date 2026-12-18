#pragma once

// procedural noises that tile, in cells (a point in cells and the period, in cells, it tiles at), and the fractal sums of
// them: the clouds' (clouds.h). slang alone, the gpu's and the cpu's

// a lattice point's three hashes, 0 to 1 (pcg3d)
public float3 NoiseHash(int3 p)
{
	uint3 v = uint3(p) * 1664525u + 1013904223u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	v ^= v >> 16u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	return float3(v >> 8u) * (1.0 / 16777216.0);
}

// a lattice point wrapped into a period (the noises tile). by a floor, exact for the lattices' small integers: the
// remainder of a negative integer (%) isn't C's on every compiler and driver the shaders go through (Vulkan on NVIDIA
// wrapped the simplex noise's corners below a tile's low edge elsewhere: a seam along it, a wall through the clouds at
// the world's origin)
public int3 NoiseWrap(int3 p, int period)
{
	return p - period * int3(floor(float3(p) / float(period)));
}

// a noise over a point in cells that tiles every period cells along each axis. a fractal sum takes its type as a
// generic argument, so that it is made specialized for it, with no dynamic dispatch
public interface ITilingNoise
{
	static float Sample(float3 p, int period);
};

// Worley's (cellular) noise at a point (in cells), tiling every period cells: 1 less the distance to the nearest of the
// cells' points (one at random in each), 0 to 1, 1 at a point
public struct WorleyNoise : ITilingNoise
{
	public static float Sample(float3 p, int period)
	{
		int3 cell = int3(floor(p));
		float3 f = p - float3(cell);
		float nearest = 1.0;
		for (int z = -1; z <= 1; z++)
			for (int y = -1; y <= 1; y++)
				for (int x = -1; x <= 1; x++)
				{
					int3 offset = int3(x, y, z);
					float3 toPoint = float3(offset) + NoiseHash(NoiseWrap(cell + offset, period)) - f;
					nearest = min(nearest, dot(toPoint, toPoint));
				}
		return 1.0 - saturate(sqrt(nearest));
	}
};

// simplex noise at a point (Perlin's of 2001, as Gustavson's: the sum of a kernel at each corner of the tetrahedron the
// point is in, of the skewed cube's lattice, each a random gradient times its falloff), about -1 to 1
// (kSimplexNoiseScale: over it, the largest of 400000 points at random), tiling every period along each axis. a
// translation by the period maps the lattice onto itself where the period is a multiple of 3, and the corners are hashed
// by their place wrapped by it (in sixths of the lattice's units: 6 i - (i.x + i.y + i.z), an integer), so that the noise
// tiles exactly (a point and it moved by the period within 1e-7). the kernels' radius squared is 0.5, within which each
// falls to 0 inside the tetrahedra about its corner (0.6, as is common, leaves seams)
public static const float kSimplexNoiseScale = 108.0;

public struct SimplexNoise : ITilingNoise
{
	public static float Sample(float3 p, int period)
	{
		int3 cell = int3(floor(p + (p.x + p.y + p.z) / 3.0));
		float3 first = p - (float3(cell) - float(cell.x + cell.y + cell.z) / 6.0);
		// (the corners between the first and the last, by the order of first's components)
		int3 greater = int3(first.x >= first.y ? 1 : 0, first.y >= first.z ? 1 : 0, first.z >= first.x ? 1 : 0);
		int3 lesser = 1 - greater;
		int3 corners[4] = {int3(0, 0, 0), min(greater, lesser.zxy), max(greater, lesser.zxy), int3(1, 1, 1)};
		float sum = 0.0;
		for (uint cornerIt = 0; cornerIt < 4u; cornerIt++)
		{
			int3 corner = cell + corners[cornerIt];
			int skew = corner.x + corner.y + corner.z;
			float3 offset = p - (float3(corner) - float(skew) / 6.0);
			float falloff = 0.5 - dot(offset, offset);
			if (!(falloff > 0.0))
				continue;
			float3 gradient = normalize(NoiseHash(NoiseWrap(corner * 6 - skew, period * 6)) * 2.0 - 1.0 + 1e-6);
			falloff *= falloff;
			sum += falloff * falloff * dot(gradient, offset);
		}
		return sum * kSimplexNoiseScale;
	}
};

// the weighted sum of a noise's octaves, each twice as fine (at twice the frequency and period) as the one before, the
// first's weight the first of the weights
public float NoiseFbm<T : ITilingNoise, let octaveCount : int>(float3 p, int period, float weights[octaveCount])
{
	float sum = 0.0;
	for (int octaveIt = 0; octaveIt < octaveCount; octaveIt++)
	{
		sum += weights[octaveIt] * T.Sample(p, period);
		p *= 2.0;
		period *= 2;
	}
	return sum;
}

// three octaves of Worley's, each twice as fine and half as strong (but the first, a little less than two times)
public float WorleyFbm(float3 p, int period)
{
	const float weights[3] = {0.625, 0.25, 0.125};
	return NoiseFbm<WorleyNoise, 3>(p, period, weights);
}

// octaves of simplex noise, each twice as fine and half as strong, 0 to 1
public float SimplexFbm<let octaveCount : int>(float3 p, int period)
{
	float weights[octaveCount];
	float weight = 0.5;
	float total = 0.0;
	for (int octaveIt = 0; octaveIt < octaveCount; octaveIt++)
	{
		weights[octaveIt] = weight;
		total += weight;
		weight *= 0.5;
	}
	return saturate(NoiseFbm<SimplexNoise, octaveCount>(p, period, weights) / total * 0.5 + 0.5);
}
