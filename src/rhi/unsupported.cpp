// rhi's handling of a device that can't run a backend (see unsupported.h): every backend's, compiled once
#include <rhi/unsupported.h>

#include <atomic>
#include <cstdio>
#include <cstdlib>
#include <print>

namespace rhi
{

namespace
{

std::atomic<UnsupportedHandler> gUnsupportedHandler{nullptr};

} // namespace

void SetUnsupportedHandler(UnsupportedHandler handler) noexcept
{
	gUnsupportedHandler.store(handler, std::memory_order_release);
}

void Unsupported(std::string_view message)
{
	std::println(stderr, "{}", message);
	std::fflush(nullptr);
	if (auto* handler = gUnsupportedHandler.load(std::memory_order_acquire); handler != nullptr)
		handler(message);
	std::_Exit(EXIT_FAILURE);
}

} // namespace rhi
