#pragma once

namespace rhi::metal
{

// macOS: gives the process a cache folder of its own for what Metal compiles, the Metal backend's and KosmicKrisp's alike
// (libraries and pipelines, which Metal caches on disk by itself), shared by every client of every profile. to be called
// before the process uses Metal (each backend's instance does, as it is made).
// a program outside an app bundle shares one folder with every other (com.apple.metal in the user's cache folder), whose
// files Metal lets grow to about 1 GB each: a full one loses what was just put in it, so that clients made the same
// pipelines again and again (macOS 27.2). the folder is emptied here as one of its files nears that size, as Vulkan's
// instance empties NVIDIA's
void ConfigureCache();

} // namespace rhi::metal
