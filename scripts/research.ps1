# what the glTF research set's scripts share (researchcompare.ps1, researchchart.ps1, dot-sourced): where the scenes are
# and what a scene's conversion.yaml says of its reference render.

# the folder of the set's scenes (each a folder with gltf/conversion.yaml, its glbs and its reference image), under the
# test assets (fetch-test-assets.ps1's; SPEEDO_TEST_ASSETS, else resources/test-assets)
function Get-ResearchScenesRoot([string] $Root)
{
	$assets = if ($env:SPEEDO_TEST_ASSETS) { $env:SPEEDO_TEST_ASSETS } else { Join-Path $Root 'resources/test-assets' }
	return Join-Path $assets 'gltf-research-scenes/scenes/gltf_research_scenes_glb/gltf_research_scenes/scenes'
}

# a conversion.yaml's reference_render: its image, size, environment and its strength, exposure multiplier
function Read-Reference([string] $Yaml)
{
	$reference = @{ Image = $null; Width = 1280; Height = 720; Environment = $null; Strength = 1.0; Exposure = 1.0; Tonemapper = $null; Renderer = $null }
	$inside = $false
	foreach ($line in Get-Content -LiteralPath $Yaml)
	{
		if ($line -match '^reference_render:') { $inside = $true; continue }
		if (-not $inside) { continue }
		if ($line -match '^\S') { break }
		if ($line -match '^  image: "?([^"]+)"?') { $reference.Image = $Matches[1] }
		elseif ($line -match '^  renderer: "?([^"]+)"?') { $reference.Renderer = $Matches[1] }
		elseif ($line -match '^  resolution: \[(\d+), (\d+)\]') { $reference.Width = [int]$Matches[1]; $reference.Height = [int]$Matches[2] }
		elseif ($line -match '^  environment_map: (.+)$') { $value = $Matches[1].Trim().Trim('"'); $reference.Environment = if ($value -eq 'null') { $null } else { $value } }
		elseif ($line -match '^  environment_strength: (.+)$') { $value = $Matches[1].Trim(); if ($value -ne 'null') { $reference.Strength = [double]::Parse($value, [Globalization.CultureInfo]::InvariantCulture) } }
		elseif ($line -match '^  exposure_multiplier: (.+)$') { $reference.Exposure = [double]::Parse($Matches[1].Trim(), [Globalization.CultureInfo]::InvariantCulture) }
		elseif ($line -match '^  tonemapper: "?([^"]+)"?') { $reference.Tonemapper = $Matches[1] }
	}
	return $reference
}
