#pragma once

// the real spherical harmonics' first three bands, nine functions of a direction, the basis the environment's irradiance
// is kept in (EnvironmentData::irradiance, as gfx::environment's): their constants and their values at a direction. in
// gfx's shared module (gfx/shaders/shared.slang)

// band 0's: 1 / (2 sqrt(pi))
public static const float kShL0 = 0.282095;
// band 1's (y, z, x): sqrt(3 / (4 pi))
public static const float kShL1 = 0.488603;
// band 2's products (xy, yz, xz): sqrt(15 / (4 pi)), its zonal one's (3 z^2 - 1): sqrt(5 / (16 pi)), and its squares'
// (x^2 - y^2): sqrt(15 / (16 pi))
public static const float kShL2 = 1.092548;
public static const float kShL2Zonal = 0.315392;
public static const float kShL2Squares = 0.546274;

// the nine at a direction (a unit vector)
public float[9] ShBasis(float3 d)
{
	return {
		kShL0,
		kShL1 * d.y,
		kShL1 * d.z,
		kShL1 * d.x,
		kShL2 * d.x * d.y,
		kShL2 * d.y * d.z,
		kShL2Zonal * (3.0 * d.z * d.z - 1.0),
		kShL2 * d.x * d.z,
		kShL2Squares * (d.x * d.x - d.y * d.y),
	};
}

// one of them at a direction, by its index (a switch, not an array indexed at run time)
public float ShBasisAt(uint index, float3 d)
{
	switch (index)
	{
	case 0: return kShL0;
	case 1: return kShL1 * d.y;
	case 2: return kShL1 * d.z;
	case 3: return kShL1 * d.x;
	case 4: return kShL2 * d.x * d.y;
	case 5: return kShL2 * d.y * d.z;
	case 6: return kShL2Zonal * (3.0 * d.z * d.z - 1.0);
	case 7: return kShL2 * d.x * d.z;
	default: return kShL2Squares * (d.x * d.x - d.y * d.y);
	}
}
