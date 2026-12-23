#include "environmentfilter.h"

#include <gfx/entrypoints.h>
#include <gfx/shaderloader.h>
#include <gfx/shaders/types/frame.h>
#include <gfx/shaders/types/sky.h>
#include <gfx/texture.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <format>
#include <span>
#include <utility>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

namespace environmentfilter
{

// the layout's compute entry points (see EntryPointName)
enum class Kernel : uint16_t
{
	kSky,
	kDownsample,
	kCopy,
	kSpecular,
	kSheen,
	kIrradiance,
	kSkyTransmittance,
	kSkyMultipleScattering,
	kSkyView,
	kIrradianceRows,
	kCount
};
constexpr auto kKernelNames = std::to_array<EntryPointName<Kernel>>({
	{Kernel::kSky, "EnvironmentSky"},
	{Kernel::kDownsample, "EnvironmentDownsample"},
	{Kernel::kCopy, "EnvironmentCopy"},
	{Kernel::kSpecular, "EnvironmentSpecular"},
	{Kernel::kSheen, "EnvironmentSheen"},
	{Kernel::kIrradiance, "EnvironmentIrradiance"},
	{Kernel::kSkyTransmittance, "EnvironmentSkyTransmittance"},
	{Kernel::kSkyMultipleScattering, "EnvironmentSkyMultipleScattering"},
	{Kernel::kSkyView, "EnvironmentSkyView"},
	{Kernel::kIrradianceRows, "EnvironmentIrradianceRows"},
});
static_assert(InEnumOrder(kKernelNames));
[[nodiscard]] constexpr ComputePipelineVariant KernelVariant(Kernel kernel)
{
	return {.entryPoint = std::to_underlying(kernel)};
}
constexpr ComputePipelineVariant kSky = KernelVariant(Kernel::kSky);
constexpr ComputePipelineVariant kDownsample = KernelVariant(Kernel::kDownsample);
constexpr ComputePipelineVariant kCopy = KernelVariant(Kernel::kCopy);
constexpr ComputePipelineVariant kSpecular = KernelVariant(Kernel::kSpecular);
constexpr ComputePipelineVariant kSheen = KernelVariant(Kernel::kSheen);
constexpr ComputePipelineVariant kIrradiance = KernelVariant(Kernel::kIrradiance);
constexpr ComputePipelineVariant kSkyTransmittance = KernelVariant(Kernel::kSkyTransmittance);
constexpr ComputePipelineVariant kSkyMultipleScattering = KernelVariant(Kernel::kSkyMultipleScattering);
constexpr ComputePipelineVariant kSkyView = KernelVariant(Kernel::kSkyView);
constexpr ComputePipelineVariant kIrradianceRows = KernelVariant(Kernel::kIrradianceRows);
// the irradiance's partials: a column per spherical harmonics coefficient (see EnvironmentIrradianceRows)
constexpr uint32_t kIrradianceCoefficientCount = 9;

// the irradiance is projected from the first mip of the source at most this wide (as the cpu reference)
constexpr uint32_t kIrradianceSourceWidth = 128;

// the descriptor set of the layout's resources (set 0 holds the push constants)
constexpr uint32_t kSet = 1;

} // namespace environmentfilter

ShaderLoader::SlangConfiguration EnvironmentFilter::ShaderConfiguration()
{
	std::vector<std::pair<std::string, SlangStage>> entryPoints;
	for (const auto& kernel : environmentfilter::kKernelNames)
		entryPoints.emplace_back(kernel.name, SLANG_STAGE_COMPUTE);
	return {
		.sourceLanguage = SLANG_SOURCE_LANGUAGE_SLANG,
		.entryPoints = std::move(entryPoints),
		.optimizationLevel = SLANG_OPTIMIZATION_LEVEL_MAXIMAL,
		.debugInfoLevel = ShaderDebugInfoLevel(),
	};
}

EnvironmentFilter::EnvironmentFilter(Device& device, Pipeline& pipeline, ShaderLoader& loader, const std::filesystem::path& source)
	: myBinding(pipeline)
{
	ZoneScopedN("EnvironmentFilter::EnvironmentFilter");

	myLayout = pipeline.CreateLayout(
		"Environment",
		loader.Load(source, ShaderConfiguration()),
		// the resources' set is pushed at each dispatch (its images change at every one): a redraw took a descriptor set
		// from the pool for each of its 22 kernels, handed back once the gpu was done (see Pipeline::CreateLayout)
		std::array{environmentfilter::kSet});

	mySampler = std::make_unique<SamplerVector>(SamplerVectorCreateDesc{
		device.CreateDeviceObjectCreateDesc("Environment Filter Sampler"),
		{SamplerDesc{
			.addressModeU = AddressMode::kRepeat,
			.addressModeV = AddressMode::kClampToEdge,
			.addressModeW = AddressMode::kClampToEdge}}});

	auto table = [&device](const char* name, uint32_t width, uint32_t height, Format format = Format::kR16G16B16A16Sfloat)
	{
		Texture texture;
		texture.image = std::make_shared<Image>(ImageCreateDesc{
			device.CreateDeviceObjectCreateDesc(name),
			{.width = width, .height = height},
			format,
			ImageTiling::kOptimal,
			ImageUsage::kStorage | ImageUsage::kSampled,
			MemoryProperty::kDeviceLocal,
			ImageAspect::kColor,
			ImageLayout::kUndefined});
		texture.view = std::make_shared<ImageView>(
			ImageViewCreateDesc{device.CreateDeviceObjectCreateDesc(std::format("{} View", name)), *texture.image, format, ImageAspect::kColor});
		return texture;
	};
	mySkyTransmittance = table("Sky Transmittance", SHADER_TYPES_SKY_TRANSMITTANCE_WIDTH, SHADER_TYPES_SKY_TRANSMITTANCE_HEIGHT);
	mySkyMultipleScattering = table("Sky Multiple Scattering", SHADER_TYPES_SKY_MULTIPLE_SCATTERING_SIDE, SHADER_TYPES_SKY_MULTIPLE_SCATTERING_SIDE);
	mySkyView = table("Sky View", SHADER_TYPES_SKY_VIEW_WIDTH, SHADER_TYPES_SKY_VIEW_HEIGHT);
	mySkyMoonView = table("Sky Moon View", SHADER_TYPES_SKY_VIEW_WIDTH, SHADER_TYPES_SKY_VIEW_HEIGHT);
	// the irradiance's partials (in floats: a row's sum of a bright panorama's texels passes a half float), a row per row
	// of the source mip it is projected from, at most kIrradianceSourceWidth wide, so half as tall
	myIrradiancePartials = table(
		"Irradiance Partials",
		environmentfilter::kIrradianceCoefficientCount,
		environmentfilter::kIrradianceSourceWidth / 2,
		Format::kR32G32B32A32Sfloat);
}

EnvironmentFilter::~EnvironmentFilter() = default;

std::shared_ptr<void> EnvironmentFilter::Record(
	CommandBufferHandle cmd,
	Pipeline& pipeline,
	const EnvironmentTexture& environment,
	const Buffer& environmentBuffer,
	float skyAerosols,
	GpuProfiler* profiler,
	uint64_t timingGroup)
{
	using namespace environmentfilter;

	ZoneScopedN("EnvironmentFilter::Record");
	// its parts timed with the frame graph's passes (SPEEDO_GPU_TIMINGS), where asked
	static constexpr SourceLocationData kLocation = SOURCE_LOCATION_DATA(skyfilter);
	auto scope = [&](std::string_view name)
	{ return profiler != nullptr && timingGroup != 0 ? profiler->Begin(cmd, name, kLocation, timingGroup) : GpuProfiler::Scope{}; };
	auto wholeScope = scope("Environment Filter");

	ENSURE(&pipeline == &myBinding.GetPipeline());
	auto& binding = myBinding;
	auto& device = pipeline.GetDevice();
	CommandEncoder encoder(cmd);

	// a view of each mip (to write it, or read it by texel), kept with the commands
	auto views = std::make_shared<std::vector<std::shared_ptr<ImageView>>>();
	auto mipView = [&device, &views](const Image& image, uint32_t level)
	{
		return views->emplace_back(std::make_shared<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} Level {}", image.GetName(), level)),
			image,
			image.GetDesc().format,
			ImageAspect::kColor,
			1,
			{},
			level}));
	};
	auto extentOf = [](const Image& image, uint32_t level) { return image.GetDesc().LevelExtent(level).Slice(); };

	auto& source = *environment.source;
	auto& levels = *environment.texture.image;
	auto& sheenLevels = *environment.sheenTexture.image;
	auto sourceLevelCount = source.GetDesc().levelCount;

	// the frames before may still read the levels, the sky's view and gEnvironment (a sky drawn again as the sun moves):
	// what this writes waits for them
	encoder.Barrier(PipelineStage::kFragmentShader | PipelineStage::kComputeShader, Access::kNone, PipelineStage::kComputeShader, Access::kNone);
	// every image in kGeneral throughout: written as storage, read by texel or sampled
	for (auto* image :
		 {&source,
		  &levels,
		  &sheenLevels,
		  mySkyTransmittance.image.get(),
		  mySkyMultipleScattering.image.get(),
		  mySkyView.image.get(),
		  mySkyMoonView.image.get(),
		  myIrradiancePartials.image.get()})
		image->Transition(cmd, ImageLayout::kGeneral, ImageAspect::kColor);
	if (environment.lighting)
		for (const auto* texture : {&environment.lighting, &environment.original})
			texture->image->Transition(cmd, ImageLayout::kGeneral, ImageAspect::kColor);
	// the irradiance is written into gEnvironment, which InstallEnvironment wrote the rest of just before
	encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite);

	binding.BindLayoutAuto(myLayout, PipelineBindPoint::kCompute);
	pipeline.SetDescriptorData(myLayout, "gSampler", ImageBinding{.sampler = (*mySampler)[0]}, kSet);
	pipeline.SetDescriptorData(myLayout, "gEnvironment", BufferBinding{.buffer = environmentBuffer, .offset = 0}, kSet);
	auto sampled = [](const Texture& texture) { return ImageBinding{.sampler = {}, .imageView = *texture.view, .layout = ImageLayout::kGeneral}; };
	pipeline.SetDescriptorData(myLayout, "gSkyTransmittance", sampled(mySkyTransmittance), kSet);
	pipeline.SetDescriptorData(myLayout, "gSkyMultipleScattering", sampled(mySkyMultipleScattering), kSet);
	pipeline.SetDescriptorData(myLayout, "gSkyView", sampled(mySkyView), kSet);
	pipeline.SetDescriptorData(myLayout, "gSkyMoonView", sampled(mySkyMoonView), kSet);

	auto general = [](const ImageView& view) { return ImageBinding{.sampler = {}, .imageView = view, .layout = ImageLayout::kGeneral}; };
	// one kernel over an output level: what it reads (by texel), the roughness it is for, and the light (the sky's views);
	// then a barrier for the next kernel to read what it wrote, unless the next reads none of it (the kernels of a level
	// each read the pyramid alone: on KosmicKrisp a barrier ends the compute encoder, about a tenth of a millisecond
	// each, and a redraw with one after every kernel cost a time lapse 2 ms a frame more than its kernels do)
	auto dispatch = [&](ComputePipelineVariant kernel,
						const ImageView* input,
						const ImageView& output,
						Extent2d extent,
						float roughness,
						uint32_t light = 0,
						bool readNext = true)
	{
		if (input != nullptr)
			pipeline.SetDescriptorData(myLayout, "gInput", general(*input), kSet);
		pipeline.SetDescriptorData(myLayout, "gOutput", general(output), kSet);
		binding.BindDescriptorSetAuto(cmd, kSet);
		binding.BindPipelineAuto(cmd, kernel);
		EnvironmentFilterConstants constants{.roughness = roughness, .sourceLevelCount = sourceLevelCount, .light = light};
		binding.PushConstants(cmd, std::as_bytes(std::span(&constants, 1)));
		encoder.DispatchThreads(binding.GetComputeLaunchParameters(kernel), extent.width, extent.height);
		if (readNext)
			encoder.Barrier(PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite);
	};

	// the source's level 0: the sky drawn, or the file's lighting panorama copied; then its pyramid
	std::vector<std::shared_ptr<ImageView>> sourceMips;
	for (uint32_t level = 0; level < sourceLevelCount; level++)
		sourceMips.push_back(mipView(source, level));
	// every image binding to this run's images before the first dispatch: a dirty set is updated as a whole, and the
	// previous run's views (another panorama's) are destroyed by now. the sky's first kernel reads no input, and gSource
	// is only set for the levels below, so they still named the previous run's (a validation error, loading a panorama
	// and then the sky into one scene, as the file browser's preview does)
	pipeline.SetDescriptorData(myLayout, "gInput", general(*sourceMips[0]), kSet);
	pipeline.SetDescriptorData(myLayout, "gSource", ImageBinding{.sampler = {}, .imageView = *environment.sourceView, .layout = ImageLayout::kGeneral}, kSet);
	if (environment.lighting)
	{
		dispatch(kCopy, environment.lighting.view.get(), *sourceMips[0], extentOf(source, 0), 0.0F);
	}
	else
	{
		// the sky: its tables the first time, and again when its air changes (its aerosols), its view of itself for the sun
		// now, and its panorama from that
		auto extentOfTable = [](const Texture& texture) { return texture.image->GetDesc().extent.Slice(); };
		if (!mySkyTablesMade || mySkyTablesAerosols != skyAerosols)
		{
			dispatch(kSkyTransmittance, nullptr, *mySkyTransmittance.view, extentOfTable(mySkyTransmittance), 0.0F);
			dispatch(kSkyMultipleScattering, nullptr, *mySkyMultipleScattering.view, extentOfTable(mySkyMultipleScattering), 0.0F);
			mySkyTablesMade = true;
			mySkyTablesAerosols = skyAerosols;
		}
		// the sun's view and the moon's, then the panorama from both
		dispatch(kSkyView, nullptr, *mySkyView.view, extentOfTable(mySkyView), 0.0F, 0, false);
		dispatch(kSkyView, nullptr, *mySkyMoonView.view, extentOfTable(mySkyMoonView), 0.0F, 1);
		dispatch(kSky, nullptr, *sourceMips[0], extentOf(source, 0), 0.0F);
	}
	for (uint32_t level = 1; level < sourceLevelCount; level++)
		dispatch(kDownsample, sourceMips[level - 1].get(), *sourceMips[level], extentOf(source, level), 0.0F);

	// the levels: level 0 the panorama as it is (a file's original, dominant lights included; the sky without its sun,
	// which the shader draws), then the filtered ones, sampling the whole pyramid
	pipeline.SetDescriptorData(myLayout, "gSource", ImageBinding{.sampler = {}, .imageView = *environment.sourceView, .layout = ImageLayout::kGeneral}, kSet);
	auto levelCount = levels.GetDesc().levelCount;
	auto roughnessOf = [](uint32_t level, uint32_t count) { return static_cast<float>(level) / static_cast<float>(count - 1); };
	// the levels, the sheen levels and the irradiance's partials each read the pyramid alone (a file's original for level
	// 0): no barrier between them, one before the irradiance's sums
	{
		dispatch(
			kCopy, environment.original ? environment.original.view.get() : sourceMips[0].get(), *mipView(levels, 0), extentOf(levels, 0), 0.0F, 0, false);
		for (uint32_t level = 1; level < levelCount; level++)
			dispatch(kSpecular, nullptr, *mipView(levels, level), extentOf(levels, level), roughnessOf(level, levelCount), 0, false);
	}
	auto sheenLevelCount = sheenLevels.GetDesc().levelCount;
	{
		for (uint32_t level = 0; level < sheenLevelCount; level++)
			dispatch(kSheen, nullptr, *mipView(sheenLevels, level), extentOf(sheenLevels, level), roughnessOf(level, sheenLevelCount), 0, false);
	}

	// the irradiance, from a small mip: its rows' partials (a thread per coefficient and row), then their sums (one group)
	uint32_t irradianceLevel = 0;
	while (irradianceLevel + 1 < sourceLevelCount && extentOf(source, irradianceLevel).width > kIrradianceSourceWidth)
		irradianceLevel++;
	auto irradianceExtent = extentOf(source, irradianceLevel);
	ENSUREF(
		irradianceExtent.height <= myIrradiancePartials.image->GetDesc().extent.height,
		"the irradiance's source mip, {} rows, is taller than its partials hold ({})",
		irradianceExtent.height,
		myIrradiancePartials.image->GetDesc().extent.height);
	dispatch(
		kIrradianceRows,
		sourceMips[irradianceLevel].get(),
		*myIrradiancePartials.view,
		Extent2d{.width = kIrradianceCoefficientCount, .height = irradianceExtent.height},
		0.0F);
	pipeline.SetDescriptorData(myLayout, "gInput", sampled(myIrradiancePartials), kSet);
	pipeline.SetDescriptorData(myLayout, "gOutput", general(*sourceMips[0]), kSet); // unused, but bound
	binding.BindDescriptorSetAuto(cmd, kSet);
	binding.BindPipelineAuto(cmd, kIrradiance);
	EnvironmentFilterConstants constants{.sourceLevelCount = sourceLevelCount};
	binding.PushConstants(cmd, std::as_bytes(std::span(&constants, 1)));
	encoder.Dispatch(1, 1, 1);

	// for the frames that sample the levels and read the irradiance
	encoder.Barrier(
		PipelineStage::kComputeShader,
		Access::kShaderWrite,
		PipelineStage::kFragmentShader | PipelineStage::kComputeShader,
		Access::kShaderRead);
	// (and the sky's tables, which the frames sample too: in a layout every queue reads, where an image in the general
	// layout is one queue's, D3D12's, see rhi::DeviceLimits::generalLayoutShared, while the compute queue's passes sample
	// the sky where their rays meet nothing)
	for (auto* image :
		 {&levels,
		  &sheenLevels,
		  mySkyTransmittance.image.get(),
		  mySkyMultipleScattering.image.get(),
		  mySkyView.image.get(),
		  mySkyMoonView.image.get()})
		image->Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);

	for (auto& view : sourceMips)
		views->push_back(std::move(view));
	// (the descriptors are pushed, see the constructor: none taken from the pool to hand back, TakeDescriptorSets gives
	// nothing for a pushed set)
	return std::make_shared<std::pair<decltype(views), std::shared_ptr<void>>>(views, pipeline.TakeDescriptorSets(myLayout, kSet));
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
