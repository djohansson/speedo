#pragma once

#include <array>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// the frames' statistics, over (at least) half a second at a time: the frame rate, and the gpu submits (and their
// batches) per frame, which the ui shows (gFramesPerSecond, gSubmitsPerFrame, gSubmitBatchesPerFrame); how long the window
// took to show its first frame; and with SPEEDO_GPU_TIMINGS=1 each half second's frame time, whose medians Shutdown prints.
// draw thread
class FrameStats
{
public:
	// a frame submitted (gDrawnFrameCount counts it); warming: the lighting warming up in it (Renderer::IsLightingWarmingUp)
	void Count(bool warming);
	// the frame times' medians (SPEEDO_GPU_TIMINGS=1): the settled frames', and the warm-up's
	void PrintFrameTimes();

	// the draw thread's share of a frame, by what it does (see WindowedApplication::Draw): what it makes before the frame
	// (the window's changes, the scenes'), the swapchain's next image, the wait for the frame's slot (the gpu's frame from
	// as many frames back as there are slots: where the gpu holds the frames back, it shows here and in the acquire), the
	// frame's updates (the draw calls, the per frame buffers), its recording, and its submit and present
	enum class Phase : uint8_t
	{
		kPrepare,
		kAcquire,
		kWait,
		kUpdate,
		kRecord,
		kSubmit,
	};
	static constexpr size_t kPhaseCount = 6;
	// time spent in a phase of the frame being drawn (counted with the frame, see Count)
	void AddPhase(Phase phase, std::chrono::steady_clock::duration time) noexcept { myPhases[std::to_underlying(phase)] += time; }
	// the phases' medians over the settled half seconds (SPEEDO_GPU_TIMINGS=1), milliseconds a frame, and what is left of
	// the frame time: between the draw thread's frames (the application's other work on it, its wait for the next tick)
	void PrintPhaseTimes();
	// how many command pools the queues made (SPEEDO_GPU_TIMINGS=1; see rhi::Queue::GetPoolCount): a queue type that has
	// another's queue has its count
	static void PrintCommandPoolCounts(uint32_t graphicsCount, uint32_t computeCount, uint32_t transferCount);

private:
	bool myStarted = false;
	std::chrono::steady_clock::time_point myTime;
	uint32_t myFrameCount = 0;
	uint64_t mySubmitCount = 0;
	uint64_t mySubmitBatchCount = 0;
	bool myWarming = false;
	// each half second's frame time (milliseconds), and whether the lighting warmed up in it. unthrottled
	// (SPEEDO_PRESENT_MODE=immediate) the gpu's whole frame, where a backend doesn't time every pass (KosmicKrisp, see "GPU
	// timings" in CLAUDE.md)
	std::vector<std::pair<float, bool>> myFrameTimes;
	// the phases' time since the half second began, and each half second's a frame (milliseconds), as myFrameTimes'
	std::array<std::chrono::steady_clock::duration, kPhaseCount> myPhases{};
	std::vector<std::array<float, kPhaseCount>> myPhaseTimes;
};

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
