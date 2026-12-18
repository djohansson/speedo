// shaderprecompile <shader dir> <out dir> [format...]: compiles every shader layout an installed client loads
// (gfx/shaderlayouts.h: the ImGui renderer's and the scene's, with and without the device's ray queries), in each format an
// installed client takes (spir-v, Vulkan's; on macOS MSL, Metal's: SPEEDO_GRAPHICS_API=metal; on Windows DXIL, D3D12's:
// SPEEDO_GRAPHICS_API=d3d12), or those named (spirv, msl, dxil), into <out dir>, as the precompiled sets
// gfx::ShaderLoader::Load reads (<stem>-<parameters hash>.shaderset, the hash naming the format too), the ones there before
// removed. scripts/package.ps1 runs it: a package ships them in place of the shader sources, the shader compiler and
// slang. it compiles through the shader compiler library beside it, as the client does (see gfx/shadercompiler.h)
#include <gfx/shaderlayouts.h>
#include <gfx/shaderloader.h>

#include <algorithm>
#include <filesystem>
#include <format>
#include <iterator>
#include <print>
#include <string_view>
#include <vector>

int main(int argc, char** argv)
{
	if (argc < 3)
	{
		std::println(stderr, "usage: shaderprecompile <shader dir> <out dir> [spirv|msl|dxil...]");
		return 2;
	}
	std::filesystem::path shaderPath = std::filesystem::absolute(argv[1]);
	std::filesystem::path outPath = std::filesystem::absolute(argv[2]);

	std::filesystem::create_directories(outPath);
	for (const auto& entry : std::filesystem::directory_iterator(outPath))
		if (entry.path().extension() == ".shaderset")
			std::filesystem::remove(entry.path());

	std::vector<gfx::ShaderLayout> layouts{gfx::ImGuiShaderLayout(shaderPath)};
	for (bool rayQuery : {false, true})
		std::ranges::move(gfx::SceneShaderLayouts(shaderPath, rayQuery, false), std::back_inserter(layouts));

	// the formats of the clients an install has (the layouts are the same otherwise: the copy of gfx a client is names its
	// format alone, see gfx/graphicsapi.h)
	std::vector<rhi::ShaderFormat> formats{rhi::ShaderFormat::kSpirv16};
#if defined(__APPLE__)
	formats.push_back(rhi::ShaderFormat::kMsl);
#elif defined(_WIN32)
	formats.push_back(rhi::ShaderFormat::kDxil); // the D3D12 client's (SPEEDO_GRAPHICS_API=d3d12)
#endif
	if (argc > 3)
	{
		formats.clear();
		for (int argIt = 3; argIt < argc; argIt++)
		{
			std::string_view name(argv[argIt]);
			if (name == "spirv")
				formats.push_back(rhi::ShaderFormat::kSpirv16);
			else if (name == "msl")
				formats.push_back(rhi::ShaderFormat::kMsl);
			else if (name == "dxil")
				formats.push_back(rhi::ShaderFormat::kDxil);
			else
			{
				std::println(stderr, "shaderprecompile: no format {} (spirv, msl or dxil)", name);
				return 2;
			}
		}
	}

	// (the entry points it compiles kept between runs, as a client's in its profile: see gfx::ShaderLoader::CachePathIn)
	const auto cachePath = gfx::ShaderLoader::CachePathIn(std::filesystem::temp_directory_path() / "speedo-shaderprecompile");
	std::vector<std::filesystem::path> written;
	for (auto format : formats)
		for (auto layout : layouts)
		{
			layout.config.format = format;
			// the flares' and the environment filter's are the same either way
			auto name = gfx::ShaderLoader::PrecompiledPath(layout.file, layout.config).filename();
			if (std::ranges::contains(written, name))
				continue;
			auto shaderSet = gfx::ShaderLoader::Compile(layout.file, layout.config, gfx::ShaderLoader::IncludePaths(shaderPath), cachePath, std::nullopt);
			gfx::ShaderLoader::SavePrecompiled(outPath / name, shaderSet);
			written.push_back(name);
			std::println(
				"{} ({} entry points{})",
				(outPath / name).string(),
				shaderSet.shaders.size(),
				shaderSet.specializations.empty() ? "" : std::format(", {} specializations", shaderSet.specializations.size()));
		}
	std::println("{} precompiled shader sets in {}", written.size(), outPath.string());
	return 0;
}
