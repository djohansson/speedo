#pragma once

#include <format>
#include <string_view>

// what a device or its driver lacks that a backend needs: a requirement of the hardware, not a bug (which ENSUREF is
// for). The message says what is missing and what runs Speedo, for the person who launched it: printed, handed to the
// handler (the client's alert, see SetUnsupportedHandler), and the process ends with status 1, without a trap or a crash
// report. Lazy as ENSUREF is: the message's arguments are evaluated only where the requirement isn't met
#define REQUIREF(A, M, ...) \
	if (!(A)) \
	{ \
		::rhi::Unsupported(std::format(M __VA_OPT__(,) __VA_ARGS__)); \
	}

namespace rhi
{

using UnsupportedHandler = void (*)(std::string_view message);

// the handler Unsupported hands its message to before the process ends (none, the default: printed alone)
void SetUnsupportedHandler(UnsupportedHandler handler) noexcept;

// the message printed, the handler's (if one is set), then the process's end (std::_Exit: the executor's threads and
// the window end with it)
[[noreturn]] void Unsupported(std::string_view message);

} // namespace rhi
