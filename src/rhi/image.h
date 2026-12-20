#pragma once

#include <core/task.h>
#include <rhi/buffer.h>
#include <rhi/deviceobject.h>
#include <rhi/memory.h>

#include <algorithm>
#include <array>
#include <optional>
#include <span>
#include <tuple>
#include <vector>

namespace rhi
{

template <GraphicsApi G>
struct BarrierBatch;

template <GraphicsApi G>
struct ImageCreateDesc final : DeviceObjectCreateDesc<G>
{
	// level 0's, the image's: a depth above 1 makes it a 3D image (a volume), whose views are 3D
	Extent3d extent{};
	Format format{};
	ImageTiling tiling{};
	ImageUsage usageFlags{};
	MemoryProperty memoryFlags{};
	ImageAspect imageAspectFlags{};
	ImageLayout layout{};
	// its mip levels, each half the one above (see LevelExtent): the levels' extents follow from level 0's, which a desc
	// can't choose otherwise
	uint32_t levelCount = 1;
	// where each level starts, in bytes, in what an upload copies from (the constructors that take a staging buffer or
	// initial data), for a source laid out otherwise than packed: one per level, in any order the source has them. none
	// (the default, and for an image that isn't uploaded) is packed: level 0 at 0, and each level right after the one
	// above, its bytes PackedByteCount of the format and its LevelExtent
	std::vector<uint32_t> levelOffsets;

	// a mip level's extent: level 0's halved in every dimension, down to 1 (a non-square image's shorter side, or a
	// volume's depth, reaches 1 before the end of the chain, and stays there)
	[[nodiscard]] constexpr Extent3d LevelExtent(uint32_t level) const noexcept
	{
		return {
			.width = std::max(extent.width >> level, 1U),
			.height = std::max(extent.height >> level, 1U),
			.depth = std::max(extent.depth >> level, 1U)};
	}

	// see DeviceObjectCreateDesc::serialize for why this is needed
	constexpr static auto serialize(auto& archive, auto& self)//NOLINT(readability-identifier-naming)
	{
		using SelfType = std::remove_reference_t<decltype(self)>;
		using BaseType = std::conditional_t<std::is_const_v<SelfType>, const DeviceObjectCreateDesc<G>, DeviceObjectCreateDesc<G>>;
		return archive(
			static_cast<BaseType&>(self),
			self.extent,
			self.format,
			self.tiling,
			self.usageFlags,
			self.memoryFlags,
			self.imageAspectFlags,
			self.layout,
			self.levelCount,
			self.levelOffsets);
	}
};

template <GraphicsApi G>
class Image;

template <GraphicsApi G>
class ImageView;

template <GraphicsApi G>
struct ObjectTraits<Image<G>>
{
	using CreateDescType = ImageCreateDesc<G>;
};

template <GraphicsApi G>
class Image final : public DeviceObject<Image<G>>
{
public:
	using SuperType = DeviceObject<Image<G>>;
	using CreateDescType = ObjectTraits<Image<G>>::CreateDescType;
	using ValueType = std::tuple<ImageHandle<G>, AllocationHandle<G>>;

	constexpr Image() noexcept = default;
	Image(Image&& other) noexcept;
	explicit Image( // creates uninitialized image
		CreateDescType&& desc);
	Image( // creates an uninitialized image placed at offset in memory (see MemoryBlock), which must outlive it. it
		   // aliases whatever else is placed over the same bytes: see Discard.
		CreateDescType&& desc,
		const MemoryBlock<G>& memory,
		uint64_t offset);
	Image( // copies a staging buffer (see Buffer::CreateStaging) into the target, mip level by mip level as desc lays them
		   // out, and releases the staging buffer from timlineCallbackOut. leaves the image in kTransferDestination.
		CreateDescType&& desc,
		Buffer<G>&& staging,
		CommandBufferHandle<G> cmd,
		core::TaskCreateInfo<void>& timlineCallbackOut);
	Image( // copies initialData into the target, using a temporary internal staging buffer if needed.
		CreateDescType&& desc,
		CommandBufferHandle<G> cmd,
		const void* initialData,
		size_t initialDataSize,
		core::TaskCreateInfo<void>& timlineCallbackOut);
	~Image();

	[[maybe_unused]] Image& operator=(Image&& other) noexcept;
	[[nodiscard]] operator auto() const noexcept { return std::get<0>(myImage); }//NOLINT(google-explicit-constructor)

	void Swap(Image& rhs) noexcept;
	friend void Swap(Image& lhs, Image& rhs) noexcept { lhs.Swap(rhs); }

	[[nodiscard]] auto GetMemory() const noexcept { return std::get<1>(myImage); }

	// what an image of desc needs to be placed in a MemoryBlock
	[[nodiscard]] static MemoryRequirements GetMemoryRequirements(const Device<G>& device, const CreateDescType& desc);

	// forgets the image's contents: its next Transition is from kUndefined, which lets the driver discard them (for an
	// image placed over memory another resource used since, whose bytes its contents no longer are)
	void Discard() noexcept { InternalSetImageLayout(ImageLayout::kUndefined); }

	// the image tracks the layout it is in (its desc's), for the commands that follow it: Transition moves it from there,
	// in the order it is recorded in. what is recorded in another order than the layouts change in (gfx's FrameGraph,
	// whose passes record apart) tracks them ahead of the recording instead: SetLayout says where the image is once
	// everything decided so far has run, with no commands, and the commands take the layouts they need as arguments
	// (TransitionFrom, Clear, GenerateMips), neither reading nor changing what the image tracks. TransitionFrom adds the
	// move to barriers, which CommandEncoder::Barrier records with the rest of the batch
	void Transition(CommandBufferHandle<G> cmd, ImageLayout layout, ImageAspect aspectFlags = {});
	void SetLayout(ImageLayout layout, ImageAspect aspectFlags = {}) noexcept;
	void TransitionFrom(BarrierBatch<G>& barriers, ImageLayout from, ImageLayout to, ImageAspect aspectFlags = {}) const;
	// clears the image, in layout (kTransferDestination, or kGeneral)
	void Clear(
		CommandBufferHandle<G> cmd,
		const ClearValue& value,
		ImageLayout layout,
		const std::optional<ImageSubresourceRange<G>>& range = std::nullopt) const;
	// blits source's level 0 (in kTransferSource) to this image's level 0, scaled (linear) to its size. leaves all of this
	// image's levels in kTransferDestination
	void BlitFrom(CommandBufferHandle<G> cmd, const Image& source);
	// fills levels 1 and up from level 0, each blitted (linear) from the one above, with all levels in
	// kTransferDestination (as BlitFrom leaves them: the caller's to see to). leaves them in layout, which the caller
	// tracks (SetLayout)
	void GenerateMips(CommandBufferHandle<G> cmd, ImageLayout layout) const;
	// the same for each of images, a level of all of them at a time: one barrier a level for them all, the blits between
	// side by side (a barrier each level of each image left the gpu idle, a mip chain after another: 0.4 ms of the sea's
	// 13 images of 256 texels a frame)
	static void GenerateMips(CommandBufferHandle<G> cmd, std::span<const Image* const> images, ImageLayout layout);

private:
	Image( // copies buffer in initialData (byteCount bytes) into the target. initialData buffer gets automatically garbage
		   // collected when copy has finished.
		CreateDescType&& desc,
		CommandBufferHandle<G> cmd,
		core::TaskCreateInfo<void>& timlineCallbackOut,
		std::tuple<BufferHandle<G>, AllocationHandle<G>>&& initialData,
		uint64_t byteCount);
	Image( // takes ownership of provided image handle & allocation
		CreateDescType&& desc,
		ValueType&& data);

	template <GraphicsApi GApi>
	friend class RenderImageSet;

	// these methods are not meant to be used except in very special cases
	// such as for instance to update the image layout after a render pass
	// (which implicitly changes the image layout).
	void InternalSetImageLayout(ImageLayout layout) noexcept { this->InternalGetDesc().layout = layout; }
	void InternalSetAspectFlags(ImageAspect aspectFlags) noexcept { this->InternalGetDesc().imageAspectFlags = aspectFlags; }

	ValueType myImage{};
};

// the image a view is of: its handle, and whether it is a volume (see ImageCreateDesc::extent), whose views are 3D
template <GraphicsApi G>
struct ImageViewSource
{
	constexpr ImageViewSource() noexcept = default;
	// implicit, so that a view's desc is made from the image it views
	ImageViewSource(const Image<G>& image) noexcept//NOLINT(google-explicit-constructor)
		: handle(image)
		, volume(image.GetDesc().extent.depth > 1)
	{}

	ImageHandle<G> handle{};
	bool volume = false;
};

template <GraphicsApi G>
struct ImageViewCreateDesc final : DeviceObjectCreateDesc<G>
{
	ImageViewSource<G> image{};
	Format format{};
	ImageAspect aspectFlags{};
	uint32_t levelCount = 0; // the mip levels it views, from baseLevel: 0 for all of the image's
	// where its r, g, b and a come from (e.g. a texture whose channels the shader expects elsewhere)
	std::array<ComponentSwizzle, 4> components{};
	uint32_t baseLevel = 0; // the first mip level it views (levelCount counts from it), e.g. one level as a storage image
};

template <GraphicsApi G>
class ImageView;

template <GraphicsApi G>
struct ObjectTraits<ImageView<G>>
{
	using CreateDescType = ImageViewCreateDesc<G>;
};

template <GraphicsApi G>
class ImageView final : public DeviceObject<ImageView<G>>
{
public:
	using SuperType = DeviceObject<ImageView<G>>;
	using CreateDescType = ObjectTraits<ImageView<G>>::CreateDescType;

	constexpr ImageView() noexcept = default;
	ImageView(ImageView&& other) noexcept;
	explicit ImageView(CreateDescType&& desc);
	~ImageView() final;

	[[maybe_unused]] ImageView& operator=(ImageView&& other) noexcept;
	[[nodiscard]] operator auto() const noexcept { return myView; }//NOLINT(google-explicit-constructor)

	void SetFormat(Format format) noexcept { this->InternalGetDesc().format = format; }
	void SetAspectFlags(ImageAspect aspectFlags) noexcept { this->InternalGetDesc().aspectFlags = aspectFlags; }

	void Swap(ImageView& rhs) noexcept;
	friend void Swap(ImageView& lhs, ImageView& rhs) noexcept { lhs.Swap(rhs); }

private:
	explicit ImageView( // uses provided image view
		CreateDescType&& desc,
		ImageViewHandle<G>&& view);

	ImageViewHandle<G> myView{};
};

} // namespace rhi

#include "image.inl"
