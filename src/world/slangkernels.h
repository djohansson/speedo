#pragma once

#include <core/taskexecutor.h>

#include <slang-cpp-prelude.h>

#include <cstddef>
#include <cstdint>
#include <span>
#include <type_traits>

// world's kernels compiled to C++ by slang's c++ target (world/sea.slang, world/air.slang): their buffers bound to the
// host's memory, and their groups run on the executor. world's own, its sources' alone (it includes slang's prelude)
namespace world::slangkernels
{

// a kernel: it runs its groups from varyingInput's start to its end
using Kernel = void (*)(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);

// a buffer of a kernel's global parameters over values the host holds
template <typename T, typename U>
void Bind(T& buffer, std::span<U> values)
{
	buffer.data = reinterpret_cast<decltype(buffer.data)>(const_cast<std::remove_const_t<U>*>(values.data())); //NOLINT(cppcoreguidelines-pro-type-reinterpret-cast, cppcoreguidelines-pro-type-const-cast)
	buffer.count = values.size();
}

// a kernel's groups along x, on the executor (each group its own copy of the global parameters, which the kernel may
// write to)
template <typename Globals>
void Dispatch(Kernel kernel, uint32_t groupCount, const Globals& globals, core::TaskExecutor& executor)
{
	executor.ForEach(
		groupCount,
		[kernel, &globals](size_t group)
		{
			ComputeVaryingInput input{};
			input.startGroupID = {static_cast<uint32_t>(group), 0, 0};
			input.endGroupID = {static_cast<uint32_t>(group) + 1, 1, 1};
			auto groupGlobals = globals;
			kernel(&input, nullptr, &groupGlobals);
		});
}

} // namespace world::slangkernels
