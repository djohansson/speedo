set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_CMAKE_SYSTEM_NAME Linux)

set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE dynamic)

set(VCPKG_BUILD_TYPE release)
set(VCPKG_DISABLE_COMPILER_TRACKING ON)
# tracked in the packages' ABI, for the shared binary cache (see setup.ps1): the C library's version (GLIBC_VERSION, see
# linux.ps1), as the clang triplets track it. The host tools (LLVM) built against a newer glibc fail to load with an
# older one, so without it the cache would hand a machine on an older distribution a clang it can't run
set(VCPKG_ENV_PASSTHROUGH GLIBC_VERSION)
# the system's clang, with lld and LLVM's archiver (linux.ps1 installs them), as Apple's toolchain is on macOS: the flags
# below are clang's, and ThinLTO's bitcode objects take an LLVM linker and archiver (GNU ld and ar don't read them). All
# from one LLVM: clang's own directory (the symlinks resolved, e.g. /usr/lib/llvm-18/bin), where clang also finds ld.lld.
# Given by path, not by name: vcpkg's toolchain puts the installed tools directories on CMAKE_PROGRAM_PATH, so a bare
# clang names the llvm port's once it is installed, whose bitcode an older system archiver can't read. Its version isn't
# tracked: the C library's names the distribution's release, whose default clang is one version. Not REQUIRED: vcpkg
# evaluates the triplet to compute the packages' ABI too, and a setup that restores every package from the binary cache
# installs no port build tools (see setup.ps1); a port built without them fails at its configure (CMAKE_C_COMPILER)
find_program(SPEEDO_HOST_CLANG_ON_PATH NAMES clang)
if(SPEEDO_HOST_CLANG_ON_PATH)
	file(REAL_PATH "${SPEEDO_HOST_CLANG_ON_PATH}" SPEEDO_HOST_CLANG_REAL)
	cmake_path(GET SPEEDO_HOST_CLANG_REAL PARENT_PATH SPEEDO_HOST_LLVM_BIN)
endif()
find_program(SPEEDO_HOST_CLANG NAMES clang PATHS "${SPEEDO_HOST_LLVM_BIN}" NO_DEFAULT_PATH)
find_program(SPEEDO_HOST_CLANGXX NAMES clang++ PATHS "${SPEEDO_HOST_LLVM_BIN}" NO_DEFAULT_PATH)
find_program(SPEEDO_HOST_AR NAMES llvm-ar PATHS "${SPEEDO_HOST_LLVM_BIN}" NO_DEFAULT_PATH)
find_program(SPEEDO_HOST_RANLIB NAMES llvm-ranlib PATHS "${SPEEDO_HOST_LLVM_BIN}" NO_DEFAULT_PATH)
set(
	VCPKG_CMAKE_CONFIGURE_OPTIONS_RELEASE
		-DCMAKE_FASTBUILD_USE_DETERMINISTIC_PATHS=ON
		-DCMAKE_FASTBUILD_USE_LIGHTCACHE=ON
		-DCMAKE_C_COMPILER=${SPEEDO_HOST_CLANG}
		-DCMAKE_CXX_COMPILER=${SPEEDO_HOST_CLANGXX}
		-DCMAKE_AR=${SPEEDO_HOST_AR}
		-DCMAKE_RANLIB=${SPEEDO_HOST_RANLIB}
)
set(VCPKG_C_FLAGS_RELEASE "-O3 -flto=thin -Wno-gnu-line-marker -Wno-missing-format-attribute")
set(VCPKG_CXX_FLAGS_RELEASE "-O3 -flto=thin -Wno-gnu-line-marker -Wno-missing-format-attribute")
set(VCPKG_LINKER_FLAGS_RELEASE "-fuse-ld=lld")
# vcpkg's llvm port: built with Ninja, since CMake's FASTBuild generator can't
# build it (see docs/notes/build.md)
if(PORT STREQUAL "llvm")
	set(VCPKG_CMAKE_GENERATOR Ninja)
endif()
