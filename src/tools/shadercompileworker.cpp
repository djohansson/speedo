// shadercompileworker <request file> <response file>: a shader compile in a process of its own (see gfx/shadercompiler.h):
// the serialized request handed to the shader compiler library beside it, the serialized response written. slang isn't
// thread safe, so gfx::ShaderLoader compiles a layout in several of these at once (docs/shader-compile-plan.md, step 2).
// each entry point's code is written to the shader cache as it is made, so that a compile stopped halfway goes on from
// there. exit code 0 once all is written (the response's ok says whether the compile succeeded), otherwise the step that
// failed
#include <core/dynamiclibrary.h>
#include <core/file.h>
#include <core/path.h>
#include <gfx/shadercompiler.h>

#include <cstddef>
#include <filesystem>
#include <print>
#include <span>

int main(int argc, char** argv)
{
	if (argc != 3)
	{
		std::println(stderr, "usage: shadercompileworker <request file> <response file>");
		return 2;
	}
	auto executable = core::file::GetExecutablePath();
	if (!executable)
	{
		std::println(stderr, "shadercompileworker: the executable's path: {}", executable.error().message());
		return 3;
	}
	auto library = core::DynamicLibrary::Load(executable->parent_path() / SPEEDO_SHADERCOMPILER_FILE);
	if (!library)
	{
		std::println(stderr, "shadercompileworker: {}", library.error());
		return 4;
	}
	auto compile = reinterpret_cast<gfx::shadercompiler::CompileFn>(library->Find(gfx::shadercompiler::kCompileSymbol));
	auto free = reinterpret_cast<gfx::shadercompiler::FreeFn>(library->Find(gfx::shadercompiler::kFreeSymbol));
	if (compile == nullptr || free == nullptr)
	{
		std::println(stderr, "shadercompileworker: the shader compiler library has no {} or {}", gfx::shadercompiler::kCompileSymbol, gfx::shadercompiler::kFreeSymbol);
		return 5;
	}
	auto request = core::file::Map(argv[1]);
	if (!request)
	{
		std::println(stderr, "shadercompileworker: {}: {}", argv[1], request.error().message());
		return 6;
	}
	// (a write that fails is no failure where the file is there: another process compiled the same, and may be reading it)
	bool saved = true;
	auto save = [](void* context, const char* path, const std::byte* code, size_t codeSize)
	{
		auto written = core::file::WriteReplacing(path, std::span<const std::byte>(code, codeSize));
		if (written || std::filesystem::exists(path))
			return;
		std::println(stderr, "shadercompileworker: {}: {}", path, written.error().message());
		*static_cast<bool*>(context) = false;
	};
	std::byte* response = nullptr;
	size_t responseSize = 0;
	if (int result = compile(request->data(), request->size(), &response, &responseSize, save, &saved); result != 0)
	{
		std::println(stderr, "shadercompileworker: the shader compiler failed on {} ({})", argv[1], result);
		return 7;
	}
	auto written = core::file::Write(argv[2], std::span<const std::byte>(response, responseSize));
	free(response);
	if (!written)
	{
		std::println(stderr, "shadercompileworker: {}: {}", argv[2], written.error().message());
		return 8;
	}
	return saved ? 0 : 9;
}
