set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_CMAKE_SYSTEM_NAME Darwin)

set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE dynamic)

# these needs to be set both in cmake presets as well as here for both regular vcpkg invocation and cmake invocations from presets (e.g. vscode cmake extension)
set(VCPKG_OSX_SYSROOT $ENV{SDKROOT})
set(VCPKG_OSX_ARCHITECTURES "$ENV{CMAKE_APPLE_SILICON_PROCESSOR}")
set(VCPKG_CHAINLOAD_TOOLCHAIN_FILE ${CMAKE_CURRENT_LIST_DIR}/../toolchains/clang.toolchain.cmake)
set(VCPKG_DISABLE_COMPILER_TRACKING ON) # This target is not compiled yet when vcpkg wants to calculate the compiler hash.
# libc++ 23 dropped many transitive includes; keep them for third-party ports that rely on them (e.g. tbb's missing <algorithm>).
# Only effective for ports built as C++23 or older.
set(VCPKG_CXX_FLAGS "-D_LIBCPP_KEEP_TRANSITIVE_INCLUDES_LLVM23")
set(VCPKG_C_FLAGS "") # vcpkg_cmake_configure requires both to be defined
#

# tracked in the packages' ABI, for the shared binary cache (see setup.ps1): the oldest macOS they run on, the SDK's major
# version's first (MACOSX_DEPLOYMENT_TARGET, see osx.ps1, which every compile reads), so a new major SDK rebuilds them,
# though not the SDK's path (SDKROOT, untracked: the same SDK from Xcode and from the Command Line Tools has two paths, and
# the shared cache's packages would match neither); and the compiler, the llvm port's version (the compiler tracking can't
# see it)
set(VCPKG_ENV_PASSTHROUGH MACOSX_DEPLOYMENT_TARGET LLVM_PORT_VERSION)
set(
	VCPKG_ENV_PASSTHROUGH_UNTRACKED
		SDKROOT
		CMAKE_APPLE_SILICON_PROCESSOR
		LLVM_ROOT
		LLVM_TOOLS_BINARY_DIR
		FASTBUILD_TEMP_PATH
		FASTBUILD_BROKERAGE_PATH
		FASTBUILD_WORKER
		FASTBUILD_CACHE_PATH
		FASTBUILD_CACHE_PATH_MOUNT_POINT
		FASTBUILD_CACHE_MODE
)

# these needs to be set both in cmake presets as well as here for both regular vcpkg invocation and cmake invocations from presets (e.g. vscode cmake extension)
set(
	VCPKG_CMAKE_CONFIGURE_OPTIONS
		-DCMAKE_EXPORT_COMPILE_COMMANDS=ON
		-DCMAKE_MAP_IMPORTED_CONFIG_PROFILE='profile;release'
		-DCMAKE_FASTBUILD_USE_DETERMINISTIC_PATHS=ON
		-DCMAKE_FASTBUILD_USE_LIGHTCACHE=ON
)
#

# per-port options, so that the upstream ports can be used without an overlay
if(PORT STREQUAL "capstone")
	# capstone builds a universal (x86_64 + arm64) binary on macOS by default, and -march=native only works for the host arch
	list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS -DCAPSTONE_BUILD_MACOS_THIN=ON)
endif()
if(PORT STREQUAL "spirv-tools")
	# we override the global allocator with mimalloc ourselves
	list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS -DSPIRV_TOOLS_USE_MIMALLOC=OFF)
endif()
if(PORT STREQUAL "mimalloc")
	# as C++, mimalloc statically links its own copy of libc++/libc++abi into the shared library and exports it
	# (__cxa_throw, operator new, ...), giving the process two C++ runtimes ("mi_free: invalid pointer")
	list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS -DMI_USE_CXX=OFF)
endif()
if(PORT STREQUAL "joltphysics")
	# its results the same on every platform, as ours are (docs/notes/core.md: IEEE 754, no fused multiply-add), and
	# static: for a shared build vcpkg's portfile writes defines into its installed Core.h that clang doesn't build the
	# library with (JPH_FLOATING_POINT_EXCEPTIONS_ENABLED, which its CMake sets for MSVC alone), so its users' build
	# configuration would differ from the library's
	set(VCPKG_LIBRARY_LINKAGE static)
	list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS -DCROSS_PLATFORM_DETERMINISTIC=ON)
endif()
