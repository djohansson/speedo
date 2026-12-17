# writes OceanPier.gltf: a pier's head in open water, a hull moored beside it and a buoy off it, for the ocean's pictures
# (docs/ocean-plan.md, "A test scene"): the sea against things of known size, standing in it and floating on it. y 0 is
# the mean sea's level, 6 m over the floor where the pier's posts stand, and the scene says so (its extras' waterLine, 0:
# on the ocean, SPEEDO_OCEAN=1, the sea stands there, not under the model's lowest point):
# - the pier, along x from -16 to 2 and 3 m wide, its deck 3 m over the water on six pairs of round posts 3 m apart from
#   the floor up, a beam under the deck at each pair, two mooring posts at its head, and a rail along its -z side;
# - a hull 9 m long by the pier's +z side, half a meter of it under the water, with a cabin;
# - a buoy 10 m off the pier's +z side, a red sphere 1.4 m across with a pole and a lamp on it (an emissive sphere: a
#   light over the water by night), half of it under the water.
# the hull and the buoy float on the waves, rigid bodies (KHR_physics_rigid_bodies) of the masses those drafts take in
# still water, the pier a still one they meet (the hull's shape its mesh's and its cabin's convex hull, the buoy's its
# float's sphere, KHR_implicit_shapes), moored: the hull by lines to the pier, the buoy by a chain to the floor (joints:
# docs/ocean-plan.md, step 10).
# its camera is off the pier's +z side, the eye 3 m over the water, looking at the hull with the pier's posts behind it
# and the buoy to its left.
# run it again after changing it: pwsh scripts/test-assets/oceanpier.ps1 (it writes
# resources/test-models/gltf/OceanPier.gltf)
param([string] $Out = (Join-Path $PSScriptRoot '../../resources/test-models/gltf/OceanPier.gltf'))

# a mesh being made: its positions, normals and indices
function NewMesh { @{ Positions = [System.Collections.Generic.List[float]]::new(); Normals = [System.Collections.Generic.List[float]]::new(); Indices = [System.Collections.Generic.List[uint16]]::new() } }

# a box between two corners, its six faces outward (counterclockwise seen from outside)
function AddBox($mesh, [double[]] $low, [double[]] $high)
{
	$faces = @(
		@{ N = @(1, 0, 0); U = @(0, 0, -1); V = @(0, 1, 0) }, @{ N = @(-1, 0, 0); U = @(0, 0, 1); V = @(0, 1, 0) },
		@{ N = @(0, 1, 0); U = @(1, 0, 0); V = @(0, 0, -1) }, @{ N = @(0, -1, 0); U = @(1, 0, 0); V = @(0, 0, 1) },
		@{ N = @(0, 0, 1); U = @(1, 0, 0); V = @(0, 1, 0) }, @{ N = @(0, 0, -1); U = @(-1, 0, 0); V = @(0, 1, 0) }
	)
	foreach ($face in $faces)
	{
		$base = $mesh.Positions.Count / 3
		foreach ($corner in @(@(-1, -1), @(1, -1), @(1, 1), @(-1, 1)))
		{
			for ($axis = 0; $axis -lt 3; $axis++)
			{
				# the face's corner: along each axis the low or the high side, by the sign of the normal, u or v there
				$sign = $face.N[$axis] + $corner[0] * $face.U[$axis] + $corner[1] * $face.V[$axis]
				$mesh.Positions.Add([float]$(if ($sign -gt 0) { $high[$axis] } else { $low[$axis] }))
				$mesh.Normals.Add([float]$face.N[$axis])
			}
		}
		foreach ($i in 0, 1, 2, 0, 2, 3) { $mesh.Indices.Add([uint16]($base + $i)) }
	}
}

# an upright round post about (x, z) from y0 to y1: its side, smooth, and its top (no bottom: it stands in the water)
function AddPost($mesh, [double] $x, [double] $z, [double] $y0, [double] $y1, [double] $radius, [int] $sides)
{
	$base = $mesh.Positions.Count / 3
	for ($side = 0; $side -le $sides; $side++)
	{
		$around = 2.0 * [Math]::PI * $side / $sides
		$n = @([Math]::Cos($around), 0.0, [Math]::Sin($around))
		foreach ($y in $y0, $y1)
		{
			foreach ($value in ($x + $radius * $n[0]), $y, ($z + $radius * $n[2])) { $mesh.Positions.Add([float]$value) }
			foreach ($value in $n) { $mesh.Normals.Add([float]$value) }
		}
	}
	for ($side = 0; $side -lt $sides; $side++)
	{
		$a = $base + 2 * $side
		foreach ($i in $a, ($a + 1), ($a + 3), $a, ($a + 3), ($a + 2)) { $mesh.Indices.Add([uint16]$i) }
	}
	$top = $mesh.Positions.Count / 3
	foreach ($value in $x, $y1, $z) { $mesh.Positions.Add([float]$value) }
	foreach ($value in 0.0, 1.0, 0.0) { $mesh.Normals.Add([float]$value) }
	for ($side = 0; $side -lt $sides; $side++)
	{
		$around = 2.0 * [Math]::PI * $side / $sides
		foreach ($value in ($x + $radius * [Math]::Cos($around)), $y1, ($z + $radius * [Math]::Sin($around))) { $mesh.Positions.Add([float]$value) }
		foreach ($value in 0.0, 1.0, 0.0) { $mesh.Normals.Add([float]$value) }
	}
	for ($side = 0; $side -lt $sides; $side++)
	{
		foreach ($i in $top, ($top + 1 + ($side + 1) % $sides), ($top + 1 + $side)) { $mesh.Indices.Add([uint16]$i) }
	}
}

# a sphere about a center, in rings from its top
function AddSphere($mesh, [double[]] $center, [double] $radius, [int] $segments, [int] $rings)
{
	$base = $mesh.Positions.Count / 3
	for ($ring = 0; $ring -le $rings; $ring++)
	{
		$polar = [Math]::PI * $ring / $rings
		for ($segment = 0; $segment -le $segments; $segment++)
		{
			$around = 2.0 * [Math]::PI * $segment / $segments
			$n = @(([Math]::Sin($polar) * [Math]::Cos($around)), [Math]::Cos($polar), ([Math]::Sin($polar) * [Math]::Sin($around)))
			for ($axis = 0; $axis -lt 3; $axis++) { $mesh.Positions.Add([float]($center[$axis] + $radius * $n[$axis])); $mesh.Normals.Add([float]$n[$axis]) }
		}
	}
	for ($ring = 0; $ring -lt $rings; $ring++)
	{
		for ($segment = 0; $segment -lt $segments; $segment++)
		{
			$a = $base + $ring * ($segments + 1) + $segment
			$b = $a + $segments + 1
			# (none at the poles, where a quad's triangle has no area)
			if ($ring -gt 0) { foreach ($i in $a, ($a + 1), $b) { $mesh.Indices.Add([uint16]$i) } }
			if ($ring -lt $rings - 1) { foreach ($i in ($a + 1), ($b + 1), $b) { $mesh.Indices.Add([uint16]$i) } }
		}
	}
}

# a flat face of a closed shape: a convex polygon's corners in order, either way around; wound outward from a point
# inside the shape
function AddFace($mesh, [double[][]] $points, [double[]] $inside)
{
	$a = @(($points[1][0] - $points[0][0]), ($points[1][1] - $points[0][1]), ($points[1][2] - $points[0][2]))
	$b = @(($points[2][0] - $points[0][0]), ($points[2][1] - $points[0][1]), ($points[2][2] - $points[0][2]))
	$n = @(($a[1] * $b[2] - $a[2] * $b[1]), ($a[2] * $b[0] - $a[0] * $b[2]), ($a[0] * $b[1] - $a[1] * $b[0]))
	$length = [Math]::Sqrt($n[0] * $n[0] + $n[1] * $n[1] + $n[2] * $n[2])
	$out = 0.0
	for ($axis = 0; $axis -lt 3; $axis++)
	{
		$n[$axis] /= $length
		$middle = 0.0
		foreach ($point in $points) { $middle += $point[$axis] / $points.Count }
		$out += $n[$axis] * ($middle - $inside[$axis])
	}
	if ($out -lt 0)
	{
		[Array]::Reverse($points)
		for ($axis = 0; $axis -lt 3; $axis++) { $n[$axis] = -$n[$axis] }
	}
	$base = $mesh.Positions.Count / 3
	foreach ($point in $points)
	{
		for ($axis = 0; $axis -lt 3; $axis++) { $mesh.Positions.Add([float]$point[$axis]); $mesh.Normals.Add([float]$n[$axis]) }
	}
	for ($corner = 1; $corner -lt $points.Count - 1; $corner++)
	{
		foreach ($i in $base, ($base + $corner), ($base + $corner + 1)) { $mesh.Indices.Add([uint16]$i) }
	}
}

# the winding: every triangle's cross product along its vertices' normals
function CheckWinding($mesh, [string] $name)
{
	for ($t = 0; $t -lt $mesh.Indices.Count; $t += 3)
	{
		$p = @(0, 1, 2) | ForEach-Object { $k = $mesh.Indices[$t + $_] * 3; , @($mesh.Positions[$k], $mesh.Positions[$k + 1], $mesh.Positions[$k + 2]) }
		$a = @(($p[1][0] - $p[0][0]), ($p[1][1] - $p[0][1]), ($p[1][2] - $p[0][2]))
		$b = @(($p[2][0] - $p[0][0]), ($p[2][1] - $p[0][1]), ($p[2][2] - $p[0][2]))
		$cross = @(($a[1] * $b[2] - $a[2] * $b[1]), ($a[2] * $b[0] - $a[0] * $b[2]), ($a[0] * $b[1] - $a[1] * $b[0]))
		$dot = 0.0
		foreach ($corner in 0, 1, 2) { $k = $mesh.Indices[$t + $corner] * 3; $dot += $cross[0] * $mesh.Normals[$k] + $cross[1] * $mesh.Normals[$k + 1] + $cross[2] * $mesh.Normals[$k + 2] }
		if ($dot -le 0) { throw "$name's triangle $($t / 3) is wound inward" }
	}
}

# the pier: its deck's top 3.2 m over the water, the posts' pairs at z -1.2 and 1.2 every 3 m from x -15 to 0 standing
# on the floor, a beam under the deck at each pair (the boxes meet at their faces, none inside another), the mooring
# posts at its head standing a meter over the deck, and the rail's posts and bar along its -z side
$floor = -6.0
$deckLow = 3.0; $deckTop = 3.2
$wood = NewMesh
AddBox $wood @(-16, $deckLow, -1.5) @(2, $deckTop, 1.5)
foreach ($x in -15, -12, -9, -6, -3, 0)
{
	foreach ($z in -1.2, 1.2) { AddPost $wood $x $z $floor 2.7 0.18 12 }
	AddBox $wood @(($x - 0.15), 2.7, -1.5) @(($x + 0.15), $deckLow, 1.5)
}
foreach ($z in -1.2, 1.2) { AddPost $wood 1.7 $z $deckTop 4.2 0.16 12 }
$rail = NewMesh
foreach ($x in -15.9, -12, -9, -6, -3, 0)
{
	AddBox $rail @(($x - 0.04), $deckTop, -1.46) @(($x + 0.04), 4.2, -1.38)
}
AddBox $rail @(-15.94, 4.2, -1.47) @(0.04, 4.28, -1.37)

# the hull, about its own node's origin (its bow toward +x): the bottom at the water's level, narrower than the gunwale
# 1.4 m over it, the bow rising to 1.6 m; each side two faces either way of the widest station, its triangles flat
$hull = NewMesh
$inside = @(0.0, 0.7, 0.0)
foreach ($side in -1, 1)
{
	$bottomStern = @(-4.2, 0.0, (0.8 * $side)); $bottomWide = @(1.0, 0.0, (0.9 * $side)); $bottomBow = @(3.6, 0.0, 0.0)
	$topStern = @(-4.5, 1.4, (1.3 * $side)); $topWide = @(1.0, 1.4, (1.5 * $side)); $topBow = @(4.5, 1.6, 0.0)
	AddFace $hull @($bottomStern, $bottomWide, $topWide) $inside
	AddFace $hull @($bottomStern, $topWide, $topStern) $inside
	AddFace $hull @($bottomWide, $bottomBow, $topBow) $inside
	AddFace $hull @($bottomWide, $topBow, $topWide) $inside
}
AddFace $hull @(@(-4.2, 0.0, -0.8), @(-4.2, 0.0, 0.8), @(-4.5, 1.4, 1.3), @(-4.5, 1.4, -1.3)) $inside                   # the transom
AddFace $hull @(@(-4.2, 0.0, -0.8), @(-4.2, 0.0, 0.8), @(1.0, 0.0, 0.9), @(3.6, 0.0, 0.0), @(1.0, 0.0, -0.9)) $inside   # the bottom
AddFace $hull @(@(-4.5, 1.4, -1.3), @(-4.5, 1.4, 1.3), @(1.0, 1.4, 1.5), @(1.0, 1.4, -1.5)) $inside                     # the deck
AddFace $hull @(@(1.0, 1.4, -1.5), @(1.0, 1.4, 1.5), @(4.5, 1.6, 0.0)) $inside                                          # and its bow
$cabin = NewMesh
AddBox $cabin @(-2.6, 1.4, -0.9) @(0.2, 2.5, 0.9)

# the buoy, about its own node's origin: the float on the water, the pole from inside it, the lamp on the pole
$buoy = NewMesh
AddSphere $buoy @(0.0, 0.7, 0.0) 0.7 24 12
AddPost $buoy 0.0 0.0 1.3 2.6 0.05 8
$lamp = NewMesh
AddSphere $lamp @(0.0, 2.7, 0.0) 0.12 12 6

$meshes = @(
	@{ Name = 'pier'; Mesh = $wood; Color = @(0.33, 0.24, 0.16); Roughness = 0.85 }, @{ Name = 'rail'; Mesh = $rail; Color = @(0.7, 0.7, 0.68); Roughness = 0.5 },
	@{ Name = 'hull'; Mesh = $hull; Color = @(0.85, 0.85, 0.82); Roughness = 0.4 }, @{ Name = 'cabin'; Mesh = $cabin; Color = @(0.15, 0.25, 0.4); Roughness = 0.5 },
	@{ Name = 'buoy'; Mesh = $buoy; Color = @(0.8, 0.08, 0.05); Roughness = 0.5 },
	# (the lamp: 100 nits per unit of its color, an orange light a few candelas strong)
	@{ Name = 'lamp'; Mesh = $lamp; Color = @(0.1, 0.1, 0.1); Roughness = 0.5; Emissive = @(1.0, 0.45, 0.1); Strength = 100.0 }
)
foreach ($entry in $meshes) { CheckWinding $entry.Mesh $entry.Name }

# the hull by the pier's +z side, its bow a little off the pier's line; the buoy farther out on that side, by the pier's
# foot. each at its draft: the hull's 0.5 m (6.37 m³ of its sections under it, 6370 kg in water of 1000 kg/m³), the
# buoy's float's center at the water (half its sphere's 1.437 m³, 718 kg); their centers of mass low in them, ballasted,
# and the hull's over its center of buoyancy (0.815 m aft of its origin: its stern is the wider, its bow tapers), so that
# it floats level
$hullTranslation = @(-5.0, -0.5, 4.2)
$hullTurn = -8.0 * [Math]::PI / 180.0
$hullRotation = @(0.0, [Math]::Sin($hullTurn / 2), 0.0, [Math]::Cos($hullTurn / 2))
$hullMass = 6370.0
$hullCenterOfMass = @(-0.82, 0.4, 0.0)
$buoyTranslation = @(-9.0, -0.7, 10.0)
$buoyMass = 718.0

# the moorings (KHR_physics_rigid_bodies' joints, a distance between their ends kept under the length: lines that go
# slack): a bow line from the hull's stem to the mooring post at the pier's head (5.25 m at rest), a stern line from its
# transom to the deck's edge by the posts at x -12 (4.08 m), a little slack in each, and the buoy's chain from its float's
# bottom to an anchor on the floor under it (5.3 m). past its length each stretches as a spring, as nylon lines do: the
# hull's two a surge of 6 s on its mass between them (3.5 kN/m each, a fifth of the critical damping), the chain 3 s on
# the buoy's
$bowLineEnd = @(4.4, 1.5, 0.0)
$sternLineEnd = @(-4.4, 1.4, 0.0)
$mooringPost = @(1.7, 4.0, 1.2)
$sternCleat = @(-12.0, 3.2, 1.5)
$anchor = @(-9.0, -6.0, 10.0)
$bowLineLength = 5.5; $sternLineLength = 4.3; $chainLength = 6.0
$lineStiffness = 3500.0; $lineDamping = 1300.0
$chainStiffness = 3150.0; $chainDamping = 600.0
# a joint's definition: a distance kept under length, a spring past it
function MooringLine([double] $length, [double] $stiffness, [double] $damping)
{
	[ordered]@{ limits = @([ordered]@{ linearAxes = @(0, 1, 2); max = $length; stiffness = $stiffness; damping = $damping }) }
}
# a line's end on its node, made fast to another (its joint's connected node) by a joint's definition
function LineEnd([string] $name, [double[]] $translation, [int] $connected, [int] $joint)
{
	[ordered]@{ name = $name; translation = $translation; extensions = [ordered]@{ KHR_physics_rigid_bodies = [ordered]@{ joint = [ordered]@{ connectedNode = $connected; joint = $joint } } } }
}

# the camera: off the pier's +z side past its head, the eye 3 m over the water, looking back at the hull and the pier (a
# node looks along its -z: turned about +y, then pitched)
$eye = @(9.0, 3.0, 13.0)
$target = @(-5.0, 1.2, 0.0)
$forward = @(($target[0] - $eye[0]), ($target[1] - $eye[1]), ($target[2] - $eye[2]))
$length = [Math]::Sqrt($forward[0] * $forward[0] + $forward[1] * $forward[1] + $forward[2] * $forward[2])
$yaw = [Math]::Atan2(-$forward[0], -$forward[2])
$pitch = [Math]::Asin($forward[1] / $length)
$cameraRotation = @(
	([Math]::Cos($yaw / 2) * [Math]::Sin($pitch / 2)), ([Math]::Sin($yaw / 2) * [Math]::Cos($pitch / 2)),
	(-[Math]::Sin($yaw / 2) * [Math]::Sin($pitch / 2)), ([Math]::Cos($yaw / 2) * [Math]::Cos($pitch / 2)))

# the buffer: each mesh's positions, normals and indices (padded to 4 bytes)
$stream = [System.IO.MemoryStream]::new()
$writer = [System.IO.BinaryWriter]::new($stream)
$views = [System.Collections.Generic.List[object]]::new()
$accessors = [System.Collections.Generic.List[object]]::new()
function AddFloats([float[]] $values, [bool] $bounds)
{
	$offset = $stream.Position
	foreach ($value in $values) { $writer.Write([float]$value) }
	$views.Add([ordered]@{ buffer = 0; byteOffset = $offset; byteLength = $values.Count * 4; target = 34962 })
	$accessor = [ordered]@{ bufferView = $views.Count - 1; componentType = 5126; count = $values.Count / 3; type = 'VEC3' }
	if ($bounds)
	{
		$low = [float[]]::new(3)
		$high = [float[]]::new(3)
		for ($c = 0; $c -lt 3; $c++) { $low[$c] = $values[$c]; $high[$c] = $values[$c] }
		for ($i = 0; $i -lt $values.Count; $i++)
		{
			$c = $i % 3
			if ($values[$i] -lt $low[$c]) { $low[$c] = $values[$i] }
			if ($values[$i] -gt $high[$c]) { $high[$c] = $values[$i] }
		}
		$accessor.min = $low
		$accessor.max = $high
	}
	$accessors.Add($accessor)
	return $accessors.Count - 1
}
function AddIndices([uint16[]] $values)
{
	$offset = $stream.Position
	foreach ($value in $values) { $writer.Write([uint16]$value) }
	while ($stream.Position % 4 -ne 0) { $writer.Write([byte]0) }
	$views.Add([ordered]@{ buffer = 0; byteOffset = $offset; byteLength = $values.Count * 2; target = 34963 })
	$accessors.Add([ordered]@{ bufferView = $views.Count - 1; componentType = 5123; count = $values.Count; type = 'SCALAR' })
	return $accessors.Count - 1
}
$gltfMeshes = @()
$materials = @()
$triangles = 0
foreach ($entry in $meshes)
{
	$position = AddFloats $entry.Mesh.Positions.ToArray() $true
	$normal = AddFloats $entry.Mesh.Normals.ToArray() $false
	$index = AddIndices $entry.Mesh.Indices.ToArray()
	$gltfMeshes += [ordered]@{ name = $entry.Name; primitives = @([ordered]@{ attributes = [ordered]@{ POSITION = $position; NORMAL = $normal }; indices = $index; material = $materials.Count }) }
	$material = [ordered]@{ name = $entry.Name; pbrMetallicRoughness = [ordered]@{ baseColorFactor = @($entry.Color[0], $entry.Color[1], $entry.Color[2], 1.0); metallicFactor = 0.0; roughnessFactor = $entry.Roughness } }
	if ($entry.Emissive)
	{
		$material.emissiveFactor = $entry.Emissive
		$material.extensions = [ordered]@{ KHR_materials_emissive_strength = [ordered]@{ emissiveStrength = $entry.Strength } }
	}
	$materials += $material
	$triangles += $entry.Mesh.Indices.Count / 3
}
$writer.Flush()
$bytes = $stream.ToArray()

$gltf = [ordered]@{
	asset = [ordered]@{ version = '2.0'; generator = 'speedo test assets' }
	extensionsUsed = @('KHR_materials_emissive_strength', 'KHR_physics_rigid_bodies', 'KHR_implicit_shapes')
	extensions = [ordered]@{
		KHR_implicit_shapes = [ordered]@{ shapes = @([ordered]@{ type = 'sphere'; sphere = [ordered]@{ radius = 0.7 } }) }
		KHR_physics_rigid_bodies = [ordered]@{ physicsJoints = @(
			(MooringLine $bowLineLength $lineStiffness $lineDamping), (MooringLine $sternLineLength $lineStiffness $lineDamping),
			(MooringLine $chainLength $chainStiffness $chainDamping)) }
	}
	scene = 0
	scenes = @([ordered]@{ name = 'OceanPier'; nodes = @(0, 1, 2, 4, 6, 13); extras = [ordered]@{ waterLine = 0.0 } })
	# the cabin rides on the hull and the lamp on the buoy, their children; the buoy's float a child of its own, its sphere's
	# center; the lines' and the chain's ends children of what they are made fast to (the pier's: still, so the world's)
	nodes = @(
		[ordered]@{
			name = 'pier'; mesh = 0; children = @(10, 11)
			extensions = [ordered]@{ KHR_physics_rigid_bodies = [ordered]@{ collider = [ordered]@{ geometry = [ordered]@{ node = 0 } } } }
		},
		[ordered]@{ name = 'rail'; mesh = 1 },
		[ordered]@{
			name = 'hull'; mesh = 2; translation = $hullTranslation; rotation = $hullRotation; children = @(3, 8, 9)
			extensions = [ordered]@{ KHR_physics_rigid_bodies = [ordered]@{
				motion = [ordered]@{ mass = $hullMass; centerOfMass = $hullCenterOfMass }
				collider = [ordered]@{ geometry = [ordered]@{ node = 2; convexHull = $true } } } }
		},
		[ordered]@{ name = 'cabin'; mesh = 3 },
		[ordered]@{
			name = 'buoy'; mesh = 4; translation = $buoyTranslation; children = @(5, 7, 12)
			extensions = [ordered]@{ KHR_physics_rigid_bodies = [ordered]@{ motion = [ordered]@{ mass = $buoyMass; centerOfMass = @(0.0, 0.4, 0.0) } } }
		},
		[ordered]@{ name = 'lamp'; mesh = 5 },
		[ordered]@{ name = 'camera'; camera = 0; translation = $eye; rotation = $cameraRotation },
		[ordered]@{ name = 'buoy float'; translation = @(0.0, 0.7, 0.0); extensions = [ordered]@{ KHR_physics_rigid_bodies = [ordered]@{ collider = [ordered]@{ geometry = [ordered]@{ shape = 0 } } } } },
		(LineEnd 'bow line' $bowLineEnd 10 0), (LineEnd 'stern line' $sternLineEnd 11 1),
		[ordered]@{ name = 'mooring post'; translation = $mooringPost }, [ordered]@{ name = 'stern cleat'; translation = $sternCleat },
		(LineEnd 'chain' @(0.0, 0.0, 0.0) 13 2), [ordered]@{ name = 'anchor'; translation = $anchor }
	)
	cameras = @([ordered]@{ type = 'perspective'; perspective = [ordered]@{ yfov = 0.9; znear = 0.1; zfar = 5000.0 } })
	meshes = $gltfMeshes
	materials = $materials
	buffers = @([ordered]@{ byteLength = $bytes.Length; uri = 'data:application/octet-stream;base64,' + [Convert]::ToBase64String($bytes) })
	bufferViews = $views.ToArray()
	accessors = $accessors.ToArray()
}
$gltf | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Out -Encoding utf8
Write-Host "wrote $Out ($triangles triangles, $($bytes.Length) bytes of buffer)"
