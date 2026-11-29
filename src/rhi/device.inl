#include <core/uuids_extra.h>

namespace rhi
{

// the create descs: the same for every backend

template <GraphicsApi G>
DeviceObjectCreateDesc<G> Device<G>::CreateDeviceObjectCreateDesc(std::string_view name) const noexcept
{
	return DeviceObjectCreateDesc<G>{
		ObjectCreateDesc<G>{
			.uuid = uuids::NewUuid(),
			.instance = this->GetDesc().instance,
			.name = std::string(name),
		},
		myDevice};
}

} // namespace rhi
