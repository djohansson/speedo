###############################################################################

cmake_minimum_required(VERSION 3.10)
# $<LINK_ONLY:...> in a target's own link libraries links a library without its usage requirements, as CMake 3.27 has it
# (the client executable's copies of gfx and the client, below): under the old behavior this minimum version picks, both
# copies' definitions reached the executable's sources (macOS's SPEEDO_GRAPHICS_API_NAMESPACE, metal and then vk)
cmake_policy(SET CMP0131 NEW)

set(SPEEDO_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/src)

# the version: src/version.h's, the one place it's written (scripts/release.ps1 changes it). this reads it for the
# project, the packages and the crash reports; the scripts read it through scripts/version.ps1, the same way; the
# client's About text includes the header. vcpkg.json has none
message("Parsing ${SPEEDO_SOURCE_DIR}/version.h file")

file(READ "${SPEEDO_SOURCE_DIR}/version.h" version)

string(REGEX MATCH "Major = ([0-9]+)" _ ${version})
set(SPEEDO_VERSION_MAJOR ${CMAKE_MATCH_1})

string(REGEX MATCH "Minor = ([0-9]+)" _ ${version})
set(SPEEDO_VERSION_MINOR ${CMAKE_MATCH_1})

string(REGEX MATCH "Patch = ([0-9]+)" _ ${version})
set(SPEEDO_VERSION_PATCH ${CMAKE_MATCH_1})

set(SPEEDO_VERSION_STRING "${SPEEDO_VERSION_MAJOR}.${SPEEDO_VERSION_MINOR}.${SPEEDO_VERSION_PATCH}")

message("SPEEDO - VERSION ${SPEEDO_VERSION_STRING}")

###############################################################################

# configured only through a preset (cmake --preset <name>, or VS Code's CMake Tools, which applies them): they carry the
# environment setup.ps1 generated (CMakeUserPresets.json's llvm-build: LLVM_ROOT, LLVM_TOOLS_BINARY_DIR and the rest),
# which the toolchain and vcpkg's package hashes depend on. without it, a raw cmake command, or a build that reconfigures
# by itself (a bare cmake --build after another preset's vcpkg install changed the shared install/ tree, or FASTBuild's
# regenerate during a build), had vcpkg compute other hashes, remove every package from install/ and start building LLVM
# (2026-11-08, three times in a day): stop here, before project() runs vcpkg's install
if(NOT DEFINED ENV{LLVM_ROOT} OR NOT DEFINED ENV{LLVM_TOOLS_BINARY_DIR})
	message(FATAL_ERROR
		"Configure with a preset, then build: cmake --preset <name> && cmake --build build/<name>\n"
		"(this build directory needs to reconfigure, and without the preset's environment vcpkg would remove the shared "
		"install/ tree's packages and rebuild them, LLVM included; see CLAUDE.md, \"Always configure via cmake --preset\")")
endif()

# SDKROOT is baked into CMakeUserPresets.json by setup.ps1. Fail before vcpkg install runs if the
# installed macOS SDK has changed since then (e.g. after an OS or Command Line Tools update).
if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Darwin" AND DEFINED ENV{SDKROOT})
	execute_process(
		COMMAND xcrun --sdk macosx --show-sdk-path
		OUTPUT_VARIABLE SPEEDO_CURRENT_SDKROOT
		OUTPUT_STRIP_TRAILING_WHITESPACE)
	file(REAL_PATH "${SPEEDO_CURRENT_SDKROOT}" SPEEDO_CURRENT_SDKROOT)
	file(REAL_PATH "$ENV{SDKROOT}" SPEEDO_CONFIGURED_SDKROOT)
	if(NOT SPEEDO_CURRENT_SDKROOT STREQUAL SPEEDO_CONFIGURED_SDKROOT)
		message(FATAL_ERROR
			"macOS SDK has changed since setup.ps1 was last run:\n"
			"  configured: ${SPEEDO_CONFIGURED_SDKROOT}\n"
			"  installed:  ${SPEEDO_CURRENT_SDKROOT}\n"
			"Run `pwsh ./setup.ps1` to regenerate presets and clear stale build caches.")
	endif()
endif()

###############################################################################

# option(BUILD_DEPENDENCIES "Build dependencies" ON)
# if(BUILD_DEPENDENCIES)
#   list(APPEND VCPKG_MANIFEST_FEATURES client server)
# endif()

###############################################################################

project(speedo LANGUAGES C CXX VERSION ${SPEEDO_VERSION_STRING})

# the flags are cached from the toolchain's (CMAKE_<LANG>_FLAGS_<CONFIG>_INIT) at a build directory's first configure,
# never again: one configured before a change to them kept building with the old ones, whatever the toolchain or
# SPEEDO_TARGET_CPU says now. -march=native, from a directory configured while the presets set native (until
# 2026-11-11); -ffast-math's finite math (2026-11-14), which the toolchain's change left in every configured directory,
# so the local tests ran the old code. refused, rather than built so (nothing else sets these, the presets neither)
set(SPEEDO_STALE_FLAGS "")
foreach(SPEEDO_FLAGS IN ITEMS C_FLAGS CXX_FLAGS EXE_LINKER_FLAGS SHARED_LINKER_FLAGS MODULE_LINKER_FLAGS)
	foreach(SPEEDO_CONFIG IN ITEMS "" _DEBUG _PROFILE _RELEASE)
		set(SPEEDO_FLAGS_NAME CMAKE_${SPEEDO_FLAGS}${SPEEDO_CONFIG})
		if(DEFINED CACHE{${SPEEDO_FLAGS_NAME}} AND DEFINED ${SPEEDO_FLAGS_NAME}_INIT)
			string(STRIP "${${SPEEDO_FLAGS_NAME}_INIT}" SPEEDO_FLAGS_INIT) # as CMake caches it
			if(NOT "$CACHE{${SPEEDO_FLAGS_NAME}}" STREQUAL SPEEDO_FLAGS_INIT)
				string(APPEND SPEEDO_STALE_FLAGS "\n  ${SPEEDO_FLAGS_NAME}: \"$CACHE{${SPEEDO_FLAGS_NAME}}\", the toolchain's \"${SPEEDO_FLAGS_INIT}\"")
			endif()
		endif()
	endforeach()
endforeach()
if(SPEEDO_STALE_FLAGS)
	cmake_path(GET CMAKE_BINARY_DIR FILENAME SPEEDO_PRESET)
	message(FATAL_ERROR
		"${CMAKE_BINARY_DIR}'s cached flags aren't the toolchain's now:${SPEEDO_STALE_FLAGS}\n"
		"configure it afresh: cmake --preset ${SPEEDO_PRESET} --fresh")
endif()

# FASTBuild's cache keys hold each compile's command line, its paths too: relative ones (the presets'
# CMAKE_FASTBUILD_USE_RELATIVE_PATHS) give a checkout anywhere the keys of one elsewhere (CI's runners, another machine),
# but for the libc++ headers, which the toolchain names by LLVM_ROOT's absolute path (and can't name otherwise: its text
# is in every package's ABI, and the ports build in other directories). the project's own compiles take them relative to
# the build directory, where FASTBuild runs them: a checkout elsewhere had 2 of 97 objects from the cache, 93 of 97 so
# (2026-11-11)
# macOS: the project's binaries without the toolchain's rpath to the host LLVM's lib (libc++ is linked statically there, so
# they load nothing from the host tree), which came before their own packages': since the host tree has curl, zlib and
# OpenSSL too (FASTBuild's cache plugin's), a client from the build tree loaded the host's curl, and the bundle's install
# found its libraries twice ("Multiple conflicting paths found for libz.1.3.2.dylib", v1.0.1's first macOS package).
# not in the toolchain, whose text is in every package's ABI
if(APPLE AND LLVM_ROOT)
	foreach(SPEEDO_LINK_KIND IN ITEMS EXE SHARED MODULE)
		string(REPLACE "-Wl,-rpath,\"${LLVM_ROOT}/lib\"" "" CMAKE_${SPEEDO_LINK_KIND}_LINKER_FLAGS "${CMAKE_${SPEEDO_LINK_KIND}_LINKER_FLAGS}")
	endforeach()
endif()

if(CMAKE_GENERATOR STREQUAL "FASTBuild" AND CMAKE_FASTBUILD_USE_RELATIVE_PATHS AND LLVM_ROOT)
	file(RELATIVE_PATH SPEEDO_LLVM_ROOT_RELATIVE "${CMAKE_BINARY_DIR}" "${LLVM_ROOT}")
	foreach(SPEEDO_LANGUAGE IN ITEMS C CXX OBJC OBJCXX)
		string(REPLACE "\"${LLVM_ROOT}/include" "\"${SPEEDO_LLVM_ROOT_RELATIVE}/include" CMAKE_${SPEEDO_LANGUAGE}_FLAGS
			"${CMAKE_${SPEEDO_LANGUAGE}_FLAGS}")
	endforeach()
endif()

# use -std=c++26 / -std=c23 rather than the gnu++26 / gnu23 dialects
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_CXX_EXTENSIONS OFF)

# the toolchain's debug flags use -Og (shared with vcpkg dependencies via the triplets' chainload toolchain);
# fully disable optimizations for our own targets so they are easier to step through in the debugger.
# appended after CMAKE_<LANG>_FLAGS_DEBUG, so this -O0 wins over the toolchain's -Og.
add_compile_options($<$<CONFIG:debug>:-O0>)

# sanitizers (-fsanitize=, e.g. address,undefined or thread) for our own targets: the vcpkg packages aren't instrumented.
# they replace malloc themselves, so the executables are built without mimalloc (whose dylib interposes malloc)
set(SPEEDO_SANITIZE "" CACHE STRING "Sanitizers for our own targets (-fsanitize=), e.g. address,undefined or thread")
if(SPEEDO_SANITIZE)
	add_compile_options(
		-fsanitize=${SPEEDO_SANITIZE}
		-fsanitize-ignorelist=${CMAKE_CURRENT_SOURCE_DIR}/sanitize-ignorelist.txt
		-fno-sanitize-recover=all
		-fno-omit-frame-pointer)
	add_link_options(-fsanitize=${SPEEDO_SANITIZE})
	add_compile_definitions(SPEEDO_SANITIZE)
	set(SPEEDO_USE_MIMALLOC OFF)
	set(SPEEDO_MIMALLOC "")
else()
	set(SPEEDO_USE_MIMALLOC ON)
	set(SPEEDO_MIMALLOC $<IF:$<TARGET_EXISTS:mimalloc-static>,mimalloc-static,mimalloc>)
endif()

find_package(Vulkan REQUIRED)
if(TARGET Vulkan::Vulkan)
	# FindVulkan.cmake only sets a generic IMPORTED_LOCATION, which CMake's config-mapping
	# lookup (CMAKE_MAP_IMPORTED_CONFIG_PROFILE -> release) does not fall back to, leaving
	# Vulkan::Vulkan as -NOTFOUND for the profile config.
	set_property(TARGET Vulkan::Vulkan PROPERTY IMPORTED_LOCATION_RELEASE "${Vulkan_LIBRARIES}")
endif()
find_package(cpptrace CONFIG REQUIRED)
find_package(stduuid CONFIG REQUIRED)
find_package(xxHash CONFIG REQUIRED)
find_package(SHA-Intrinsics CONFIG REQUIRED)
find_package(Tracy CONFIG REQUIRED)
find_package(cppzmq CONFIG REQUIRED)
find_package(imgui CONFIG REQUIRED)
find_package(glm CONFIG REQUIRED)
find_package(glfw3 CONFIG REQUIRED)
find_package(slang CONFIG REQUIRED)
find_package(Cargs CONFIG REQUIRED)
find_package(mimalloc CONFIG REQUIRED)
find_package(WebP CONFIG REQUIRED)
find_package(Ktx CONFIG REQUIRED)
find_package(draco CONFIG REQUIRED)
find_package(meshoptimizer CONFIG REQUIRED)
find_package(mikktspace CONFIG REQUIRED)
find_package(libdeflate CONFIG REQUIRED)
find_package(CURL CONFIG REQUIRED)
find_package(Jolt CONFIG REQUIRED) # rigid bodies (docs/ocean-plan.md, step 10): static and cross-platform deterministic, by the triplets

if(DEFINED CMAKE_SYSTEM_NAME AND (CMAKE_SYSTEM_NAME STREQUAL "Windows" OR CMAKE_SYSTEM_NAME STREQUAL "") AND SPEEDO_USE_MIMALLOC)
	find_program(MINJECT NAMES minject.exe minject32.exe HINTS ENV PATH REQUIRED)
endif()

###############################################################################

set(CORE_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/core/application.cpp
	${SPEEDO_SOURCE_DIR}/core/childprocess.cpp
	${SPEEDO_SOURCE_DIR}/core/dynamiclibrary.cpp
	${SPEEDO_SOURCE_DIR}/core/eventhandlers.cpp
	${SPEEDO_SOURCE_DIR}/core/file.cpp
	${SPEEDO_SOURCE_DIR}/core/math.cpp
	${SPEEDO_SOURCE_DIR}/core/nodegraph.cpp
	${SPEEDO_SOURCE_DIR}/core/process.cpp
	${SPEEDO_SOURCE_DIR}/core/runtimings.cpp
	${SPEEDO_SOURCE_DIR}/core/std_extra.cpp
	${SPEEDO_SOURCE_DIR}/core/task.cpp
	${SPEEDO_SOURCE_DIR}/core/taskexecutor.cpp
	${SPEEDO_SOURCE_DIR}/core/time.cpp
	${SPEEDO_SOURCE_DIR}/core/upgradablesharedmutex.cpp
	${SPEEDO_SOURCE_DIR}/core/zip.cpp)
add_library(core STATIC	${CORE_SOURCE_FILES})
target_compile_features(
	core
	PUBLIC
		cxx_std_26
)
target_compile_definitions(
	core
	PUBLIC
		SPEEDO_PROFILING_LEVEL=$<IF:$<CONFIG:release>,0,1>
		SPEEDO_VERSION="${SPEEDO_VERSION_STRING}" # crash reports name it
		$<$<BOOL:${SPEEDO_USE_MIMALLOC}>:SPEEDO_USE_MIMALLOC>
)
target_include_directories(
	core
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
# LLVM libc's math functions (the llvm-libc-math port), by their paths from libc/ as they include each other: for
# core/math.cpp, the only source that includes them
target_include_directories(core SYSTEM PRIVATE ${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/include/llvm-libc-math)
target_link_libraries(
	core
	PRIVATE
		$<IF:$<TARGET_EXISTS:libdeflate::libdeflate_shared>,libdeflate::libdeflate_shared,libdeflate::libdeflate_static>
		cargs # the executables' arguments (ParseArguments)
	PUBLIC
		SHA-Intrinsics
		cpptrace::cpptrace
		stduuid
		$<$<NOT:$<CONFIG:release>>:Tracy::TracyClient>
)
# Tracy in the builds that profile (debug and profile); release has its headers alone, whose macros its profiling level
# compiles away (core/profiling.h), so the library (whose worker thread starts as it loads) isn't linked, nor packaged
get_target_property(SPEEDO_TRACY_INCLUDE_DIRS Tracy::TracyClient INTERFACE_INCLUDE_DIRECTORIES)
target_include_directories(
	core
	SYSTEM PUBLIC
		$<$<CONFIG:release>:$<BUILD_INTERFACE:${SPEEDO_TRACY_INCLUDE_DIRS}>>
)

###############################################################################

# the assets (docs/ocean-plan.md, step 10): the importers and what they make, the models' (glTF and OBJ: meshes,
# materials, nodes, animations, lights and cameras), the images' (decoded, their mips filtered and block compressed) and
# the environment's panorama, which the server reads as the client does. on core alone, compiled once (no graphics api);
# world builds on it, and gfx draws what it imports, uploading the images and prefiltering the panorama. its slang
# (src/asset/shaders: the macros its vertices and world's structs are declared with) is the gpu's too, which world's and
# gfx's shaders include
set(ASSET_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/asset/environment.cpp
	${SPEEDO_SOURCE_DIR}/asset/gltfimport.cpp
	${SPEEDO_SOURCE_DIR}/asset/imageimport.cpp
	${SPEEDO_SOURCE_DIR}/asset/libraries.cpp
	${SPEEDO_SOURCE_DIR}/asset/meshimport.cpp
	${SPEEDO_SOURCE_DIR}/asset/objimport.cpp
	${SPEEDO_SOURCE_DIR}/asset/sceneanimation.cpp
	${SPEEDO_SOURCE_DIR}/asset/tangents.cpp)
add_library(asset STATIC ${ASSET_SOURCE_FILES})
target_compile_features(asset PUBLIC cxx_std_26)
target_include_directories(asset PRIVATE ${CMAKE_CURRENT_BINARY_DIR}/generated)
# the header only libraries' (cgltf, tinyobjloader, stb's) as system headers (their warnings aren't ours; implemented in
# asset/libraries.cpp)
target_include_directories(asset SYSTEM PRIVATE ${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/include)
target_link_libraries(
	asset
	PUBLIC
		core
		glm::glm
	PRIVATE
		xxHash::xxhash
		draco::draco
		meshoptimizer::meshoptimizer
		mikktspace::mikktspace
		WebP::webpdecoder
		WebP::webpdemux
		KTX::ktx
)

###############################################################################

# the world (docs/ocean-plan.md, step 10): what the server and the client simulate alike, on the cpu, the same to the bit on
# every platform: the weather, the sun and moon, the air, the sea's waves, rigid bodies. on core and asset, compiled once (no graphics api); gfx draws
# it. its shared slang (src/world/shaders) is the gpu's too, which gfx's shaders include
# the cpu's sea (world/sea.h): its kernels (world/sea.slang, the waves' functions the gpu runs) compiled to c++ by slang's
# c++ target, then built with SLANG_LLVM, under which slang's prelude declares its math (F32_sin and the rest) rather than
# calling the platform's libm, and world defines it with core's (world/slangmath.cpp), so that it is the same to the bit on
# every platform. the kernels' sources by their paths from the build directory, where slangc runs and the compiler after
# it, as is the sources' root they include the shared headers from (-I: <world/shaders/waves.h>, as the client's shaders
# do, see gfx::ShaderLoader::IncludePaths), so that the generated sources' #line directives hold no absolute path (nor
# their prelude's include, see scripts/cmake/slangcpp.cmake): FASTBuild's cache keys are then the same wherever the
# checkout is, and a debugger still finds the slang sources (assettest's kernels too)
file(RELATIVE_PATH SPEEDO_SOURCE_DIR_RELATIVE "${CMAKE_CURRENT_BINARY_DIR}" "${SPEEDO_SOURCE_DIR}")
# the slang modules the kernels import (asset/shaders.slang; world/shaders.slang, which imports asset's;
# gfx/shaders/types.slang and gfx/shaders/shared.slang, which import world's), each compiled whole: a kernel depends on
# every file of each module it imports
file(GLOB SPEEDO_ASSET_SHADERS CONFIGURE_DEPENDS "${SPEEDO_SOURCE_DIR}/asset/shaders/*.h")
set(SPEEDO_ASSET_SHADERS_MODULE
	${SPEEDO_SOURCE_DIR}/asset/shaders.slang
	${SPEEDO_ASSET_SHADERS})
file(GLOB SPEEDO_WORLD_SHADERS CONFIGURE_DEPENDS "${SPEEDO_SOURCE_DIR}/world/shaders/*.h")
set(SPEEDO_WORLD_SHADERS_MODULE
	${SPEEDO_SOURCE_DIR}/world/shaders.slang
	${SPEEDO_WORLD_SHADERS}
	${SPEEDO_ASSET_SHADERS_MODULE})
file(GLOB SPEEDO_GFX_SHADER_TYPES CONFIGURE_DEPENDS "${SPEEDO_SOURCE_DIR}/gfx/shaders/types/*.h")
set(SPEEDO_GFX_SHADER_TYPES_MODULE
	${SPEEDO_SOURCE_DIR}/gfx/shaders/types.slang
	${SPEEDO_GFX_SHADER_TYPES}
	${SPEEDO_WORLD_SHADERS_MODULE})
set(SPEEDO_GFX_SHADERS_SHARED_MODULE
	${SPEEDO_SOURCE_DIR}/gfx/shaders/shared.slang
	${SPEEDO_SOURCE_DIR}/gfx/shaders/clip.h
	${SPEEDO_SOURCE_DIR}/gfx/shaders/color.h
	${SPEEDO_SOURCE_DIR}/gfx/shaders/harmonics.h
	${SPEEDO_SOURCE_DIR}/gfx/shaders/sampling.h
	${SPEEDO_SOURCE_DIR}/gfx/shaders/sky.h
	${SPEEDO_SOURCE_DIR}/gfx/shaders/ocean.h
	${SPEEDO_GFX_SHADER_TYPES_MODULE})
set(SEA_KERNELS_CPP ${CMAKE_CURRENT_BINARY_DIR}/sea.generated.cpp)
add_custom_command(
	OUTPUT ${SEA_KERNELS_CPP}
	COMMAND
		${SLANGC_EXECUTABLE} ${SPEEDO_SOURCE_DIR_RELATIVE}/world/sea.slang -I ${SPEEDO_SOURCE_DIR_RELATIVE} -DSHADERTYPES_H_GPU_TARGET=true -target cpp
		-entry SeaSpectrum -stage compute -entry SeaRows -stage compute -entry SeaColumns -stage compute
		-entry SeaDisplacements -stage compute -entry SeaHeights -stage compute -o ${SEA_KERNELS_CPP}
	COMMAND ${CMAKE_COMMAND} -DFILE=${SEA_KERNELS_CPP} -P ${CMAKE_CURRENT_SOURCE_DIR}/scripts/cmake/slangcpp.cmake
	WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
	DEPENDS
		${SPEEDO_SOURCE_DIR}/world/sea.slang
		${SPEEDO_WORLD_SHADERS_MODULE}
	COMMENT "Compiling the sea's kernels to c++"
	VERBATIM
)
# and the cpu's air (world/air.h): its kernels (world/air.slang: the clouds' images and the transmittance between points,
# the gpu's functions), as the sea's
set(AIR_KERNELS_CPP ${CMAKE_CURRENT_BINARY_DIR}/air.generated.cpp)
add_custom_command(
	OUTPUT ${AIR_KERNELS_CPP}
	COMMAND
		${SLANGC_EXECUTABLE} ${SPEEDO_SOURCE_DIR_RELATIVE}/world/air.slang -I ${SPEEDO_SOURCE_DIR_RELATIVE} -DSHADERTYPES_H_GPU_TARGET=true -target cpp
		-entry AirShape -stage compute -entry AirDetail -stage compute -entry AirWeather -stage compute
		-entry AirTransmittances -stage compute -o ${AIR_KERNELS_CPP}
	COMMAND ${CMAKE_COMMAND} -DFILE=${AIR_KERNELS_CPP} -P ${CMAKE_CURRENT_SOURCE_DIR}/scripts/cmake/slangcpp.cmake
	WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
	DEPENDS
		${SPEEDO_SOURCE_DIR}/world/air.slang
		${SPEEDO_WORLD_SHADERS_MODULE}
	COMMENT "Compiling the air's kernels to c++"
	VERBATIM
)
# generated: their warnings aren't ours
set_source_files_properties(${SEA_KERNELS_CPP} ${AIR_KERNELS_CPP} PROPERTIES COMPILE_OPTIONS "-w" COMPILE_DEFINITIONS SLANG_LLVM)
set(WORLD_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/world/air.cpp
	${SPEEDO_SOURCE_DIR}/world/bodies.cpp
	${SPEEDO_SOURCE_DIR}/world/ocean.cpp
	${SPEEDO_SOURCE_DIR}/world/physics.cpp
	${SPEEDO_SOURCE_DIR}/world/sea.cpp
	${SPEEDO_SOURCE_DIR}/world/sky.cpp
	${SPEEDO_SOURCE_DIR}/world/slangmath.cpp
	${SEA_KERNELS_CPP}
	${AIR_KERNELS_CPP})
add_library(world STATIC ${WORLD_SOURCE_FILES})
target_compile_features(world PUBLIC cxx_std_26)
target_link_libraries(world PUBLIC core asset glm::glm)
# rigid bodies (world/physics.cpp, which alone includes it): private, its headers nowhere else. its file without rtti, as
# Jolt is built (its CPP_RTTI_ENABLED, off by default): the job system there derives from its JobSystemWithBarrier, whose
# type info the library has none of
target_link_libraries(world PRIVATE Jolt::Jolt)
set_source_files_properties(${SPEEDO_SOURCE_DIR}/world/physics.cpp PROPERTIES COMPILE_OPTIONS "-fno-rtti")
# slang's c++ prelude (its headers alone), and a <stdfloat> for it, which it includes from c++23 on, though libc++ has none
# (see the header)
get_target_property(SPEEDO_SLANG_INCLUDE_DIRS slang::slang INTERFACE_INCLUDE_DIRECTORIES)
target_include_directories(world SYSTEM PRIVATE ${SPEEDO_SLANG_INCLUDE_DIRS} ${SPEEDO_SOURCE_DIR}/tools/compat)

###############################################################################

# windows and the window system: the windowed application base (its window, main thread work, exit wake-ups), the file
# dialogs and imgui, all but its drawing (its context, fonts and style, its frames, and its binding to the window), between
# core and rhi (whose surfaces are made for the platform's windows)
set(PLATFORM_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/platform/dialog.cpp
	${SPEEDO_SOURCE_DIR}/platform/glfw.cpp
	${SPEEDO_SOURCE_DIR}/platform/imgui_extra.cpp
	${SPEEDO_SOURCE_DIR}/platform/imguilayer.cpp
	${SPEEDO_SOURCE_DIR}/platform/imguiplatform.cpp
	${SPEEDO_SOURCE_DIR}/platform/windowedapplication.cpp)
add_library(platform STATIC ${PLATFORM_SOURCE_FILES})

target_compile_features(
	platform
	PUBLIC
		cxx_std_26
)
target_include_directories(
	platform
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
target_link_libraries(
	platform
	PUBLIC
		core
		imgui::imgui # its frames' draw data (see ImGuiLayer)
	PRIVATE
		glfw
		Vulkan::Headers # glfwCreateWindowSurface's types (PlatformCreateVulkanSurface)
		# ShowErrorDialog's (platform/dialog.cpp)
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
		$<$<PLATFORM_ID:Windows>:user32>
)

###############################################################################

set(GFX_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/gfx/accelerationstructures.cpp
	${SPEEDO_SOURCE_DIR}/gfx/bvh.cpp
	${SPEEDO_SOURCE_DIR}/gfx/camera.cpp
	${SPEEDO_SOURCE_DIR}/gfx/clusters.cpp
	${SPEEDO_SOURCE_DIR}/gfx/drawlist.cpp
	${SPEEDO_SOURCE_DIR}/gfx/emitters.cpp
	${SPEEDO_SOURCE_DIR}/gfx/environment.cpp
	${SPEEDO_SOURCE_DIR}/gfx/environmentfilter.cpp
	${SPEEDO_SOURCE_DIR}/gfx/framegraph.cpp
	${SPEEDO_SOURCE_DIR}/gfx/framequeues.cpp
	${SPEEDO_SOURCE_DIR}/gfx/graphicsqueue.cpp
	${SPEEDO_SOURCE_DIR}/gfx/imguirenderer.cpp
	${SPEEDO_SOURCE_DIR}/gfx/indirectlight.cpp
	${SPEEDO_SOURCE_DIR}/gfx/lens.cpp
	${SPEEDO_SOURCE_DIR}/gfx/lightgizmos.cpp
	${SPEEDO_SOURCE_DIR}/gfx/model.cpp
	${SPEEDO_SOURCE_DIR}/gfx/ocean.cpp
	${SPEEDO_SOURCE_DIR}/gfx/rayquerywatch.cpp
	${SPEEDO_SOURCE_DIR}/gfx/renderer.cpp
	${SPEEDO_SOURCE_DIR}/gfx/renderoutput.cpp
	${SPEEDO_SOURCE_DIR}/gfx/scene.cpp
	${SPEEDO_SOURCE_DIR}/gfx/shaderloader.cpp
	${SPEEDO_SOURCE_DIR}/gfx/shadows.cpp
	${SPEEDO_SOURCE_DIR}/gfx/texture.cpp
	${SPEEDO_SOURCE_DIR}/gfx/views.cpp)

# the header only libraries gfx uses, their implementations compiled once (gfx/libraries.cpp): gfx is compiled per
# graphics api (speedo_gfx_library, below), and a library's functions twice in one executable don't link
add_library(gfxlibraries STATIC ${SPEEDO_SOURCE_DIR}/gfx/libraries.cpp)
target_compile_features(gfxlibraries PUBLIC cxx_std_26)
target_include_directories(gfxlibraries PRIVATE ${SPEEDO_SOURCE_DIR})
# system headers, as the imported targets' are to gfx (their warnings aren't ours)
target_include_directories(gfxlibraries SYSTEM PRIVATE ${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/include)

# the installed versions of the import libraries, which the asset caches of their output depend on (see
# asset/importversions.h.in). read from vcpkg's package metadata, since the libraries don't define their versions.
function(speedo_port_version port outVar)
	set(spdxFile "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/share/${port}/vcpkg.spdx.json")
	set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${spdxFile}")
	file(READ "${spdxFile}" spdx)
	string(JSON packageCount LENGTH "${spdx}" packages)
	math(EXPR lastPackage "${packageCount} - 1")
	foreach(packageIndex RANGE ${lastPackage})
		string(JSON name GET "${spdx}" packages ${packageIndex} name)
		if(name STREQUAL port)
			string(JSON version GET "${spdx}" packages ${packageIndex} versionInfo)
			set(${outVar} "${version}" PARENT_SCOPE)
			return()
		endif()
	endforeach()
	message(FATAL_ERROR "No version of ${port} in ${spdxFile}")
endfunction()

speedo_port_version(stb SPEEDO_STB_VERSION)
speedo_port_version(tinyobjloader SPEEDO_TINYOBJLOADER_VERSION)
speedo_port_version(cgltf SPEEDO_CGLTF_VERSION)
speedo_port_version(libwebp SPEEDO_LIBWEBP_VERSION)
speedo_port_version(ktx SPEEDO_KTX_VERSION)
speedo_port_version(draco SPEEDO_DRACO_VERSION)
speedo_port_version(meshoptimizer SPEEDO_MESHOPTIMIZER_VERSION)
configure_file(${SPEEDO_SOURCE_DIR}/asset/importversions.h.in ${CMAKE_CURRENT_BINARY_DIR}/generated/asset/importversions.h @ONLY)
# slang's headers alone (a shader's configuration names its enums, see gfx/shaderloader.h): the compiling is the shader
# compiler library's (shadercompiler, below), which the client loads only when it must compile, so it links no slang and
# a package ships none. its version names a compile in the shaders' cache, and the library is found by its file's name
# (SPEEDO_SLANG_INCLUDE_DIRS, world's)

# gfx for a graphics api: gfx is compiled once per graphics api the platform has (Vulkan's copy gfx, and on macOS Metal's
# gfx_metal, on Windows D3D12's gfx_d3d12), each copy in an inline namespace of its own, SPEEDO_GRAPHICS_API_NAMESPACE
# (gfx/graphicsapi.h: gfx::vk, gfx::metal, gfx::d3d12), so that they link into the one client, which runs the copy
# SPEEDO_GRAPHICS_API names (client/capi.cpp, docs/backends-plan.md, step 9). the tools take Vulkan's copy
function(speedo_gfx_library target apiNamespace)
	add_library(${target} STATIC ${GFX_SOURCE_FILES})
	target_compile_features(${target} PUBLIC cxx_std_26)
	target_include_directories(
		${target}
		PUBLIC
			$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
			$<INSTALL_INTERFACE:include/speedo>
		PRIVATE
			${CMAKE_CURRENT_BINARY_DIR}/generated
	)
	target_include_directories(${target} SYSTEM PUBLIC $<BUILD_INTERFACE:${SPEEDO_SLANG_INCLUDE_DIRS}>)
	target_compile_definitions(
		${target}
		PUBLIC
			SPEEDO_GRAPHICS_API_NAMESPACE=${apiNamespace}
			$<$<STREQUAL:${apiNamespace},metal>:SPEEDO_GRAPHICS_API_METAL>
			$<$<STREQUAL:${apiNamespace},d3d12>:SPEEDO_GRAPHICS_API_D3D12>
		PRIVATE
			SPEEDO_SLANG_VERSION="${slang_VERSION}"
			SPEEDO_SHADERCOMPILER_FILE="$<TARGET_FILE_NAME:shadercompiler>"
			SPEEDO_SHADERCOMPILEWORKER_FILE="$<TARGET_FILE_NAME:shadercompileworker>"
	)
	target_link_libraries(
		${target}
		PUBLIC
			core
			world
			asset
			platform
			rhi
			xxHash::xxhash
			imgui::imgui
			glm::glm
		PRIVATE
			gfxlibraries
	)
endfunction()

speedo_gfx_library(gfx vk)
if(APPLE)
	speedo_gfx_library(gfx_metal metal)
elseif(WIN32)
	speedo_gfx_library(gfx_d3d12 d3d12)
endif()

# the shader compiler library (gfx/shadercompiler.h): slang and the code that calls it, loaded by the client at its first
# compile from beside the executable. core's headers only (its compiled code would be a second copy of its globals)
add_library(shadercompiler SHARED ${SPEEDO_SOURCE_DIR}/gfx/shadercompiler.cpp)
target_compile_features(shadercompiler PRIVATE cxx_std_26)
target_include_directories(shadercompiler PRIVATE ${SPEEDO_SOURCE_DIR})
target_link_libraries(
	shadercompiler
	PRIVATE
		slang::slang
		cpptrace::cpptrace # core/assert.h's
		xxHash::xxhash
)

# the shader compiler's worker process (tools/shadercompileworker.cpp): a compile request through the library beside it,
# in a process of its own, so that a layout compiles in several at once (slang isn't thread safe: see gfx::ShaderLoader)
add_executable(shadercompileworker ${SPEEDO_SOURCE_DIR}/tools/shadercompileworker.cpp)
target_compile_features(shadercompileworker PRIVATE cxx_std_26)
target_compile_definitions(shadercompileworker PRIVATE SPEEDO_SHADERCOMPILER_FILE="$<TARGET_FILE_NAME:shadercompiler>")
target_link_libraries(
	shadercompileworker
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
)
add_dependencies(shadercompileworker shadercompiler)

###############################################################################

set(RHI_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/rhi/pipelinefiles.cpp
	${SPEEDO_SOURCE_DIR}/rhi/unsupported.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/accelerationstructure.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/buffer.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/command.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/commandencoder.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/crashreport.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/descriptorset.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/device.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/deviceobject.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/fence.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/frame.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/image.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/instance.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/instantiate.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/memory.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/pipeline.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/pipelinebinaries.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/pipelinecache.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/pipelinedescriptors.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/pipelinelayout.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/querypool.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/gpuprofiler.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/queue.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/renderimageset.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/rhi.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/sampler.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/semaphore.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/shader.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/swapchain.cpp
	${SPEEDO_SOURCE_DIR}/rhi/vulkan/utils.cpp)
# the Metal backend, beside Vulkan on macOS while it grows (docs/backends-plan.md): rhi's classes instantiated with its
# types, which keeps rhi's generic code free of Vulkan's
if(APPLE)
	list(APPEND RHI_SOURCE_FILES
		${SPEEDO_SOURCE_DIR}/rhi/metal/accelerationstructure.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/buffer.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/cache.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/command.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/commandencoder.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/descriptorset.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/device.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/frame.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/gpuprofiler.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/image.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/instance.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/instantiate.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/memory.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/metalcpp.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/pipeline.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/pipelinedescriptors.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/pipelinelayout.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/querypool.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/queue.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/rendertarget.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/rhi.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/sampler.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/semaphore.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/shader.cpp
		${SPEEDO_SOURCE_DIR}/rhi/metal/swapchain.cpp)
endif()
# the D3D12 backend, beside Vulkan on Windows (docs/backends-plan.md, SPEEDO_GRAPHICS_API=d3d12): rhi's classes instantiated with its
# types, as Metal's are on macOS
if(WIN32)
	list(APPEND RHI_SOURCE_FILES
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/accelerationstructure.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/backend.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/buffer.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/command.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/commandencoder.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/crashreport.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/descriptorset.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/device.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/frame.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/gpuprofiler.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/image.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/instance.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/instantiate.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/memory.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/pipeline.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/pipelinedescriptors.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/pipelinelayout.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/querypool.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/queue.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/rendertarget.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/rhi.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/sampler.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/semaphore.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/shader.cpp
		${SPEEDO_SOURCE_DIR}/rhi/d3d12/swapchain.cpp)
	find_package(directx-headers CONFIG REQUIRED)
	find_package(D3D12MemoryAllocator CONFIG REQUIRED)
endif()
add_library(rhi STATIC ${RHI_SOURCE_FILES})

target_compile_features(
	rhi
	PUBLIC
		cxx_std_26
)
target_compile_definitions(
	rhi
	PUBLIC
		SPEEDO_GRAPHICS_VALIDATION_LEVEL=$<IF:$<CONFIG:debug>,1,0>
		GLM_FORCE_XYZW_ONLY
)
target_include_directories(
	rhi
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
target_link_libraries(
	rhi
	PUBLIC
		core
		platform
		xxHash::xxhash
		Vulkan::Vulkan
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,Metal>>
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,QuartzCore>>
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,Foundation>>
)
if(WIN32)
	# the D3D12 backend's: D3D12MA (which links d3d12, dxgi and dxguid) and DirectX-Headers' d3d12.h, whose newer
	# interfaces' IIDs are DirectX-Guids'
	target_link_libraries(
		rhi
		PRIVATE
			GPUOpen::D3D12MemoryAllocator
			Microsoft::DirectX-Headers
			Microsoft::DirectX-Guids
			d3dcompiler # the scaled blits' small shaders (Windows' d3dcompiler_47, see rhi/d3d12/rendertarget.cpp)
	)
endif()

###############################################################################

set(SERVERLIB_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/server/server.cpp)
add_library(serverlib STATIC ${SERVERLIB_SOURCE_FILES})

set_property(
	TARGET
		serverlib
	PROPERTY OUTPUT_NAME
		server
)
target_compile_features(
	serverlib
	PUBLIC
		cxx_std_26
)
target_compile_definitions(
	serverlib
	PUBLIC
		ZMQ_BUILD_DRAFT_API
)
target_include_directories(
	serverlib
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
target_link_libraries(
	serverlib
	PUBLIC
		core
		cppzmq-static
)

###############################################################################

set(CLIENTLIB_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/client/browser.cpp
	${SPEEDO_SOURCE_DIR}/client/client.cpp
	${SPEEDO_SOURCE_DIR}/client/framecapture.cpp
	${SPEEDO_SOURCE_DIR}/client/framestats.cpp
	${SPEEDO_SOURCE_DIR}/client/loading.cpp
	${SPEEDO_SOURCE_DIR}/client/preview.cpp
	${SPEEDO_SOURCE_DIR}/client/testassets.cpp
	${SPEEDO_SOURCE_DIR}/client/thumbnails.cpp
	${SPEEDO_SOURCE_DIR}/client/ui.cpp
	${SPEEDO_SOURCE_DIR}/client/windowedapplication.cpp
	${SPEEDO_SOURCE_DIR}/client/windowedapplicationwindow.cpp)

# the client for a graphics api, over its copy of gfx (speedo_gfx_library): Vulkan's clientlib, and on macOS Metal's
# clientlib_metal, on Windows D3D12's clientlib_d3d12, each in the copy's inline namespace (client::vk, client::metal), which the executable's C api runs
# (client/capi.cpp)
function(speedo_client_library target gfxTarget outputName)
	add_library(${target} STATIC ${CLIENTLIB_SOURCE_FILES})
	set_property(TARGET ${target} PROPERTY OUTPUT_NAME ${outputName})
	target_compile_features(${target} PUBLIC cxx_std_26)
	target_include_directories(
		${target}
		PUBLIC
			$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
			$<INSTALL_INTERFACE:include/speedo>
	)
	target_link_libraries(
		${target}
		PUBLIC
			${gfxTarget}
		PRIVATE
			serverlib # todo: redesign so that we can remove this (quite unsafe) dependency
			CURL::libcurl # the test assets' download (see client/testassets.h)
	)
endfunction()

speedo_client_library(clientlib gfx client)
if(APPLE)
	speedo_client_library(clientlib_metal gfx_metal client-metal)
elseif(WIN32)
	speedo_client_library(clientlib_d3d12 gfx_d3d12 client-d3d12)
endif()

###############################################################################

set(SERVER_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/server/main.c)
add_executable(server ${SERVER_SOURCE_FILES})

target_compile_features(
	server
	PUBLIC
		c_std_23
)
target_include_directories(
	server
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
target_link_libraries(
	server
	PRIVATE
		${SPEEDO_MIMALLOC}
		serverlib
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
)
if(DEFINED CMAKE_SYSTEM_NAME AND (CMAKE_SYSTEM_NAME STREQUAL "Windows" OR CMAKE_SYSTEM_NAME STREQUAL "") AND SPEEDO_USE_MIMALLOC)
	add_custom_command(
		TARGET server POST_BUILD
		COMMAND ${MINJECT} -v -f -i --postfix=secure$<$<CONFIG:debug>:-debug> $<TARGET_FILE:server>
		COMMAND_EXPAND_LISTS
		VERBATIM
	)
endif()

###############################################################################

set(CLIENT_SOURCE_FILES
	${SPEEDO_SOURCE_DIR}/client/main.c
	${SPEEDO_SOURCE_DIR}/client/capi.cpp)
add_executable(client ${CLIENT_SOURCE_FILES})

target_compile_features(
	client
	PUBLIC
		c_std_23
)
target_include_directories(
	client
	PUBLIC
		$<BUILD_INTERFACE:${SPEEDO_SOURCE_DIR}>
		$<INSTALL_INTERFACE:include/speedo>
)
# every graphics api's copy of the client and gfx (speedo_client_library), linked alone: their usage requirements name
# each its own copy (SPEEDO_GRAPHICS_API_NAMESPACE), which the executable's sources (main.c and client/capi.cpp, the C
# api that runs one of them) don't take
target_link_libraries(
	client
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
		platform
		rhi
		$<LINK_ONLY:clientlib>
		$<LINK_ONLY:gfx>
		$<$<BOOL:${APPLE}>:$<LINK_ONLY:clientlib_metal>>
		$<$<BOOL:${APPLE}>:$<LINK_ONLY:gfx_metal>>
		$<$<BOOL:${WIN32}>:$<LINK_ONLY:clientlib_d3d12>>
		$<$<BOOL:${WIN32}>:$<LINK_ONLY:gfx_d3d12>>
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
)
# the shader compiler beside it, which it loads (not links) to compile its shaders in a checkout
add_dependencies(client shadercompiler shadercompileworker)
# on Windows the release client (the packages') is a windowed program, which opens no console window (the user's ask,
# 2026-11-08: the installed client's console popped up behind its window), still entered at main through the CRT's
# mainCRTStartup rather than a WinMain; started from a terminal it writes to that one (AttachParentConsole). debug and
# profile builds stay console programs, for their logs
if(WIN32)
	set_target_properties(client PROPERTIES WIN32_EXECUTABLE $<CONFIG:Release>)
	target_link_options(client PRIVATE $<$<CONFIG:Release>:LINKER:/ENTRY:mainCRTStartup>)
endif()
if(DEFINED CMAKE_SYSTEM_NAME AND (CMAKE_SYSTEM_NAME STREQUAL "Windows" OR CMAKE_SYSTEM_NAME STREQUAL "") AND SPEEDO_USE_MIMALLOC)
	add_custom_command(
		TARGET client POST_BUILD
		COMMAND ${MINJECT} -v -f -i --postfix=secure$<$<CONFIG:debug>:-debug> $<TARGET_FILE:client>
		COMMAND_EXPAND_LISTS
		VERBATIM
	)
endif()

###############################################################################

# imports models and images like the client does and checks the results, see src/tools/assettest.cpp and
# scripts/assettest.ps1
#
# it runs the environment's prefiltering kernels (src/gfx/shaders/environment.slang) on the cpu, as slang's c++ target
# compiles them: the same kernels the client runs on the gpu (see src/tools/environmentkernels.cpp)
set(ENVIRONMENT_KERNELS_SOURCE ${SPEEDO_SOURCE_DIR}/gfx/shaders/environment.slang)
set(ENVIRONMENT_KERNELS_CPP ${CMAKE_CURRENT_BINARY_DIR}/environmentkernels.generated.cpp)
set(ENVIRONMENT_KERNELS_ENTRY_POINTS)
foreach(entry EnvironmentSky EnvironmentDownsample EnvironmentCopy EnvironmentSpecular EnvironmentSheen EnvironmentIrradiance
		EnvironmentSkyTransmittance EnvironmentSkyMultipleScattering EnvironmentSkyView EnvironmentIrradianceRows)
	list(APPEND ENVIRONMENT_KERNELS_ENTRY_POINTS -entry ${entry} -stage compute)
endforeach()
# (the kernels' sources by their paths from the build directory, as world's: see SPEEDO_SOURCE_DIR_RELATIVE)
add_custom_command(
	OUTPUT ${ENVIRONMENT_KERNELS_CPP}
	COMMAND
		${SLANGC_EXECUTABLE} ${SPEEDO_SOURCE_DIR_RELATIVE}/gfx/shaders/environment.slang -I ${SPEEDO_SOURCE_DIR_RELATIVE}
		-DSHADERTYPES_H_GPU_TARGET=true -target cpp ${ENVIRONMENT_KERNELS_ENTRY_POINTS} -o ${ENVIRONMENT_KERNELS_CPP}
	COMMAND ${CMAKE_COMMAND} -DFILE=${ENVIRONMENT_KERNELS_CPP} -P ${CMAKE_CURRENT_SOURCE_DIR}/scripts/cmake/slangcpp.cmake
	WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
	DEPENDS
		${ENVIRONMENT_KERNELS_SOURCE}
		${SPEEDO_GFX_SHADERS_SHARED_MODULE}
	COMMENT "Compiling the environment kernels to c++"
	VERBATIM
)
# and the indirect lighting's BVH traversal (src/gfx/shaders/bvh.slang), checked against brute force (see
# src/tools/bvhkernelsbridge.h)
set(BVH_KERNELS_SOURCE ${SPEEDO_SOURCE_DIR}/tools/bvhkernels.slang)
set(BVH_KERNELS_CPP ${CMAKE_CURRENT_BINARY_DIR}/bvhkernels.generated.cpp)
add_custom_command(
	OUTPUT ${BVH_KERNELS_CPP}
	COMMAND
		${SLANGC_EXECUTABLE} ${SPEEDO_SOURCE_DIR_RELATIVE}/tools/bvhkernels.slang -I ${SPEEDO_SOURCE_DIR_RELATIVE}
		-DSHADERTYPES_H_GPU_TARGET=true -target cpp -entry BvhTrace -stage compute -entry BvhTrace2 -stage compute
		-o ${BVH_KERNELS_CPP}
	COMMAND ${CMAKE_COMMAND} -DFILE=${BVH_KERNELS_CPP} -P ${CMAKE_CURRENT_SOURCE_DIR}/scripts/cmake/slangcpp.cmake
	WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
	DEPENDS
		${BVH_KERNELS_SOURCE}
		${SPEEDO_SOURCE_DIR}/gfx/shaders/bvh.slang
		${SPEEDO_GFX_SHADER_TYPES_MODULE}
	COMMENT "Compiling the BVH traversal to c++"
	VERBATIM
)
# and the ocean's simulation (src/gfx/shaders/ocean.h), checked against references of its own (see
# src/tools/oceankernelsbridge.h)
set(OCEAN_KERNELS_SOURCE ${SPEEDO_SOURCE_DIR}/tools/oceankernels.slang)
set(OCEAN_KERNELS_CPP ${CMAKE_CURRENT_BINARY_DIR}/oceankernels.generated.cpp)
add_custom_command(
	OUTPUT ${OCEAN_KERNELS_CPP}
	COMMAND
		${SLANGC_EXECUTABLE} ${SPEEDO_SOURCE_DIR_RELATIVE}/tools/oceankernels.slang -I ${SPEEDO_SOURCE_DIR_RELATIVE}
		-DSHADERTYPES_H_GPU_TARGET=true -target cpp -entry OceanAmplitudes -stage compute -entry OceanTransformRows -stage compute
		-entry OceanSurfaceCheck -stage compute -entry OceanClipmapCheck -stage compute -entry OceanWaterCheck -stage compute
		-entry OceanSkyCheck -stage compute -entry OceanTilesCheck -stage compute -entry OceanScatterCheck -stage compute
		-entry OceanWaterLitCheck -stage compute -entry OceanLobeCheck -stage compute
		-o ${OCEAN_KERNELS_CPP}
	COMMAND ${CMAKE_COMMAND} -DFILE=${OCEAN_KERNELS_CPP} -P ${CMAKE_CURRENT_SOURCE_DIR}/scripts/cmake/slangcpp.cmake
	WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
	DEPENDS
		${OCEAN_KERNELS_SOURCE}
		${SPEEDO_GFX_SHADERS_SHARED_MODULE}
	COMMENT "Compiling the ocean's simulation to c++"
	VERBATIM
)
# generated: its warnings aren't ours
set_source_files_properties(${ENVIRONMENT_KERNELS_CPP} ${BVH_KERNELS_CPP} ${OCEAN_KERNELS_CPP} PROPERTIES COMPILE_OPTIONS "-w")
add_executable(
	assettest
	${SPEEDO_SOURCE_DIR}/tools/assettest.cpp
	${SPEEDO_SOURCE_DIR}/tools/environmentkernels.cpp
	${SPEEDO_SOURCE_DIR}/tools/environmentkernelsbridge.cpp
	${ENVIRONMENT_KERNELS_CPP}
	${SPEEDO_SOURCE_DIR}/tools/bvhkernelsbridge.cpp
	${BVH_KERNELS_CPP}
	${SPEEDO_SOURCE_DIR}/tools/oceankernelsbridge.cpp
	${SPEEDO_SOURCE_DIR}/tools/watercarlo.cpp
	${SPEEDO_SOURCE_DIR}/tools/watertables.cpp
	${OCEAN_KERNELS_CPP}
)

target_compile_features(
	assettest
	PUBLIC
		cxx_std_26
)
# a <stdfloat> for slang's c++ prelude, which includes it from c++23 on, though libc++ has none (see the header)
target_include_directories(assettest SYSTEM PRIVATE ${SPEEDO_SOURCE_DIR}/tools/compat)
target_link_libraries(
	assettest
	PRIVATE
		${SPEEDO_MIMALLOC}
		gfx
)

# compiles every shader layout an installed client loads into the precompiled sets a package ships (see
# src/tools/shaderprecompile.cpp, scripts/package.ps1), through the shader compiler beside it
add_executable(shaderprecompile ${SPEEDO_SOURCE_DIR}/tools/shaderprecompile.cpp)
target_compile_features(
	shaderprecompile
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	shaderprecompile
	PRIVATE
		${SPEEDO_MIMALLOC}
		gfx
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
)
add_dependencies(shaderprecompile shadercompiler shadercompileworker)

# a compute dispatch through rhi on each backend the build has, checked (see src/tools/rhitest.cpp,
# docs/backends-plan.md): the Metal backend's test while it grows beside Vulkan's
add_executable(rhitest ${SPEEDO_SOURCE_DIR}/tools/rhitest.cpp)
target_compile_features(
	rhitest
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	rhitest
	PRIVATE
		${SPEEDO_MIMALLOC}
		gfx
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
)
add_dependencies(rhitest shadercompiler shadercompileworker)

# what a neural radiance cache costs in plain compute on each backend the build has (see src/tools/neuralbench.cpp,
# docs/notes/indirect-lighting.md)
add_executable(neuralbench ${SPEEDO_SOURCE_DIR}/tools/neuralbench.cpp)
target_compile_features(
	neuralbench
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	neuralbench
	PRIVATE
		${SPEEDO_MIMALLOC}
		gfx
		$<$<PLATFORM_ID:Darwin>:$<LINK_LIBRARY:FRAMEWORK,CoreFoundation>>
)
add_dependencies(neuralbench shadercompiler shadercompileworker)

###############################################################################

# compares ways of reading files (std streams, stdio, core's memory mapped files), warm and cold, and times the
# importers (--import) and core::zip (--zip), see src/tools/filebench.cpp
add_executable(filebench ${SPEEDO_SOURCE_DIR}/tools/filebench.cpp)
target_compile_features(
	filebench
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	filebench
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
		asset
		xxHash::xxhash
)

# the task system's overheads and the task pool's peak use, see src/tools/taskbench.cpp
add_executable(taskbench ${SPEEDO_SOURCE_DIR}/tools/taskbench.cpp)
target_compile_features(
	taskbench
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	taskbench
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
)

# how long a still view takes to settle, from its captures (docs/performance-plan.md, step 1), see
# src/tools/convergence.cpp
add_executable(convergence ${SPEEDO_SOURCE_DIR}/tools/convergence.cpp)
target_compile_features(
	convergence
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	convergence
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
)

# compares a capture with a reference, what a visual check passes or fails by (docs/visual-testing-plan.md, step 2), see
# src/tools/imagecompare.cpp
add_executable(imagecompare ${SPEEDO_SOURCE_DIR}/tools/imagecompare.cpp)
target_compile_features(
	imagecompare
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	imagecompare
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
)
# stb_image, for the png references (the glTF research set's), its implementation in imagecompare.cpp
target_include_directories(imagecompare SYSTEM PRIVATE ${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/include)

# composes images and labels into the scripts' review sheets and charts on every platform (scripts/researchcompare.ps1),
# see src/tools/imagesheet.cpp; stb's image, image write, resize and easy font, their implementations in its one source
add_executable(imagesheet ${SPEEDO_SOURCE_DIR}/tools/imagesheet.cpp)
target_compile_features(
	imagesheet
	PUBLIC
		cxx_std_26
)
target_link_libraries(
	imagesheet
	PRIVATE
		${SPEEDO_MIMALLOC}
		core
)
target_include_directories(imagesheet SYSTEM PRIVATE ${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/include)

# the executables' narrow strings are UTF-8 on windows too (windows.manifest sets the process's ANSI code page):
# libc++'s path::string() threw on file names the system's code page can't represent. lld-link can merge a manifest into
# the one it makes only with libxml2 or mt.exe, so the executables embed it as a resource (windows.rc), and the link rule
# (CMake's Windows-Clang.cmake, which ends in /MANIFEST:EMBED after the target's flags) makes none
if(CMAKE_SYSTEM_NAME STREQUAL "Windows")
	foreach(lang C CXX)
		string(REPLACE "/MANIFEST:EMBED" "/MANIFEST:NO" CMAKE_${lang}_LINK_EXECUTABLE "${CMAKE_${lang}_LINK_EXECUTABLE}")
	endforeach()
	foreach(target server client assettest filebench taskbench convergence imagecompare imagesheet shadercompileworker)
		target_sources(${target} PRIVATE ${SPEEDO_SOURCE_DIR}/windows.rc)
	endforeach()
	# the resource compiler's includes aren't tracked: without this, a changed manifest (or icon) wasn't embedded
	set_source_files_properties(${SPEEDO_SOURCE_DIR}/windows.rc PROPERTIES OBJECT_DEPENDS
		"${SPEEDO_SOURCE_DIR}/windows.manifest;${CMAKE_CURRENT_SOURCE_DIR}/scripts/package/speedo.ico")

	# the modules slang loads at run time from beside the executable (the build copies only the dlls it imports):
	# without them, compiling the shaders (a new user profile, or a changed shader) fails to load spirv-opt. Copied by
	# shadercompiler alone, the one binary that loads slang, into the directory the executables share: client,
	# assettest and filebench each copied them there, and FASTBuild ran their copies at once, which collided (a CI
	# profile build on Windows, 2026-11-08: "Error copying directory ... slang-standard-module-2026.3.1")
	set(SLANG_BIN_DIR "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/$<IF:$<CONFIG:debug>,debug/bin,bin>")
	file(GLOB SLANG_STANDARD_MODULE_DIRS LIST_DIRECTORIES true RELATIVE "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/bin"
		"${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}/bin/slang-standard-module-*")
	add_custom_command(
		TARGET shadercompiler POST_BUILD
		COMMAND ${CMAKE_COMMAND} -E copy_if_different
			${SLANG_BIN_DIR}/slang-glslang.dll ${SLANG_BIN_DIR}/slang-glsl-module.dll ${SLANG_BIN_DIR}/slang-rt.dll
			$<TARGET_FILE_DIR:shadercompiler>
		VERBATIM
	)
	foreach(moduleDir ${SLANG_STANDARD_MODULE_DIRS})
		add_custom_command(
			TARGET shadercompiler POST_BUILD
			COMMAND ${CMAKE_COMMAND} -E copy_directory_if_different ${SLANG_BIN_DIR}/${moduleDir} $<TARGET_FILE_DIR:shadercompiler>/${moduleDir}
			VERBATIM
		)
	endforeach()
	# and DXC, which slang loads to compile DXIL (the D3D12 backend's shaders, docs/backends-plan.md): dxcompiler and
	# dxil, the validator it signs the DXIL with
	add_custom_command(
		TARGET shadercompiler POST_BUILD
		COMMAND ${CMAKE_COMMAND} -E copy_if_different ${SLANG_BIN_DIR}/dxcompiler.dll ${SLANG_BIN_DIR}/dxil.dll $<TARGET_FILE_DIR:shadercompiler>
		VERBATIM
	)
endif()

###############################################################################

install(
	TARGETS
		core
		gfx
		platform
		rhi
		serverlib
		clientlib
		server
		client
	EXPORT speedoTargets
	RUNTIME DESTINATION $<IF:$<CONFIG:debug>,debug/bin,bin>
	LIBRARY DESTINATION $<IF:$<CONFIG:debug>,debug/lib,lib>
	ARCHIVE DESTINATION $<IF:$<CONFIG:debug>,debug/lib,lib>
	INCLUDES DESTINATION include/speedo
)

###############################################################################

# the client's package (scripts/package.ps1, see docs/notes/build.md's releases), as the Client component (not in a plain
# install): the executable, the shared libraries it loads (vcpkg's), its shaders precompiled (no slang nor shader compiler,
# see gfx/shaderloader.h), the resources the client reads, and the dependencies' licenses. on macOS an app
# bundle's Contents (MacOS, Frameworks, Resources, Info.plist: installed with the prefix Speedo.app/Contents), with the mesa
# port's KosmicKrisp as its Vulkan driver (the loader looks in the bundle's Resources/vulkan/icd.d); elsewhere a prefix's
# bin, lib (Windows: bin, beside the executable) and share/speedo. the client finds its data from its executable (see
# ClientCreate)
set(SPEEDO_PACKAGE_VCPKG "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}")
if(APPLE)
	set(SPEEDO_PACKAGE_BIN MacOS)
	set(SPEEDO_PACKAGE_LIB Frameworks)
	set(SPEEDO_PACKAGE_DATA Resources)
	set_target_properties(client PROPERTIES INSTALL_RPATH "@executable_path/../Frameworks")
elseif(WIN32)
	set(SPEEDO_PACKAGE_BIN bin)
	set(SPEEDO_PACKAGE_LIB bin)
	set(SPEEDO_PACKAGE_DATA share/speedo)
else()
	set(SPEEDO_PACKAGE_BIN bin)
	set(SPEEDO_PACKAGE_LIB lib)
	set(SPEEDO_PACKAGE_DATA share/speedo)
	set_target_properties(client PROPERTIES INSTALL_RPATH "$ORIGIN/../lib")
endif()
install(
	TARGETS client
	RUNTIME_DEPENDENCY_SET clientRuntime
	RUNTIME DESTINATION ${SPEEDO_PACKAGE_BIN}
	COMPONENT Client
	EXCLUDE_FROM_ALL
)
# the system's libraries stay the system's (glibc and the like, macOS's, Windows')
install(
	RUNTIME_DEPENDENCY_SET clientRuntime
	DESTINATION ${SPEEDO_PACKAGE_LIB}
	COMPONENT Client
	EXCLUDE_FROM_ALL
	PRE_EXCLUDE_REGEXES "^api-ms-" "^ext-ms-"
	POST_EXCLUDE_REGEXES "^/usr/lib/" "^/System/" "^/lib/" "^/lib64/" "^/usr/lib64/" "[Ss]ystem32" "[Ww][Ii][Nn][Dd][Oo][Ww][Ss]/"
	DIRECTORIES "${SPEEDO_PACKAGE_VCPKG}/bin" "${SPEEDO_PACKAGE_VCPKG}/lib" "${LLVM_ROOT}/bin" "${LLVM_ROOT}/lib"
)
# the shaders precompiled, every variant the client may load (shaderprecompile, which package.ps1 runs into this directory
# first), where their sources would be: an installed client compiles nothing; and on macOS the pipelines' binary archive
# package.ps1 records there (Metal 4: the pipelines made from it)
install(
	DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/precompiled-shaders/
	DESTINATION ${SPEEDO_PACKAGE_DATA}/shaders
	COMPONENT Client
	EXCLUDE_FROM_ALL
	FILES_MATCHING PATTERN "*.shaderset" PATTERN "*.mtl4archive"
)
# the fonts the client loads (platform/imguilayer.cpp) with their licenses, and the test assets' manifests (the download)
set(SPEEDO_PACKAGE_FONTS Roboto-Medium.ttf Roboto-LICENSE.txt Twemoji.Mozilla.ttf Twemoji.Mozilla-LICENSE.md NotoSansSymbols2-Regular.ttf NotoSansSymbols2-OFL.txt)
list(TRANSFORM SPEEDO_PACKAGE_FONTS PREPEND "${CMAKE_CURRENT_SOURCE_DIR}/resources/fonts/")
install(FILES ${SPEEDO_PACKAGE_FONTS} DESTINATION ${SPEEDO_PACKAGE_DATA}/resources/fonts COMPONENT Client EXCLUDE_FROM_ALL)
# the icon the About window shows (scripts/package/make-icons.ps1 makes it)
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/resources/icons/speedo.png DESTINATION ${SPEEDO_PACKAGE_DATA}/resources/icons COMPONENT Client EXCLUDE_FROM_ALL)
install(
	DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/resources/test-asset-manifests
	DESTINATION ${SPEEDO_PACKAGE_DATA}/resources
	COMPONENT Client
	EXCLUDE_FROM_ALL
)
# Speedo's license and the third-party notices (with the attributions their licenses ask for, FreeType's and Twemoji's)
install(
	FILES ${CMAKE_CURRENT_SOURCE_DIR}/LICENSE ${CMAKE_CURRENT_SOURCE_DIR}/THIRD-PARTY-NOTICES.md
	DESTINATION ${SPEEDO_PACKAGE_DATA}
	COMPONENT Client
	EXCLUDE_FROM_ALL
)
# each port's license, as <port>.txt (the host's too: LLVM's libc++, statically linked, and on macOS mesa's driver, which
# the bundle ships, KosmicKrisp; lavapipe, every platform's host mesa for CI's visual checks, isn't shipped)
file(GLOB SPEEDO_PACKAGE_LICENSES "${SPEEDO_PACKAGE_VCPKG}/share/*/copyright")
if(DEFINED VCPKG_HOST_TRIPLET)
	file(GLOB SPEEDO_PACKAGE_HOST_LICENSES "${VCPKG_INSTALLED_DIR}/${VCPKG_HOST_TRIPLET}/share/llvm/copyright")
	if(APPLE)
		file(GLOB SPEEDO_PACKAGE_MESA_LICENSE "${VCPKG_INSTALLED_DIR}/${VCPKG_HOST_TRIPLET}/share/mesa/copyright")
		list(APPEND SPEEDO_PACKAGE_HOST_LICENSES ${SPEEDO_PACKAGE_MESA_LICENSE})
	endif()
	list(APPEND SPEEDO_PACKAGE_LICENSES ${SPEEDO_PACKAGE_HOST_LICENSES})
endif()
# Tracy is in the builds that profile only (see core), not the package's
list(FILTER SPEEDO_PACKAGE_LICENSES EXCLUDE REGEX "/share/tracy/copyright$")
foreach(license ${SPEEDO_PACKAGE_LICENSES})
	get_filename_component(port "${license}" DIRECTORY)
	get_filename_component(port "${port}" NAME)
	install(FILES "${license}" DESTINATION ${SPEEDO_PACKAGE_DATA}/licenses RENAME "${port}.txt" COMPONENT Client EXCLUDE_FROM_ALL)
endforeach()
if(APPLE)
	# KosmicKrisp (the mesa port's, a host tool's triplet) and the zstd it loads, and its manifest pointing at it from the
	# bundle's Resources/vulkan/icd.d
	set(SPEEDO_PACKAGE_MESA "${VCPKG_INSTALLED_DIR}/${VCPKG_HOST_TRIPLET}")
	file(GLOB SPEEDO_PACKAGE_ICD "${SPEEDO_PACKAGE_MESA}/share/vulkan/icd.d/kosmickrisp_mesa_icd.*.json")
	if(SPEEDO_PACKAGE_ICD)
		file(READ "${SPEEDO_PACKAGE_ICD}" icd)
		string(JSON icd SET "${icd}" ICD library_path "\"../../../Frameworks/libvulkan_kosmickrisp.dylib\"")
		file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/package/kosmickrisp_mesa_icd.json" "${icd}")
		file(GLOB SPEEDO_PACKAGE_ZSTD "${SPEEDO_PACKAGE_MESA}/lib/libzstd.*.dylib")
		install(
			FILES "${SPEEDO_PACKAGE_MESA}/lib/libvulkan_kosmickrisp.dylib" ${SPEEDO_PACKAGE_ZSTD}
			DESTINATION Frameworks
			COMPONENT Client
			EXCLUDE_FROM_ALL
		)
		install(
			FILES "${CMAKE_CURRENT_BINARY_DIR}/package/kosmickrisp_mesa_icd.json"
			DESTINATION Resources/vulkan/icd.d
			COMPONENT Client
			EXCLUDE_FROM_ALL
		)
	endif()
	# GLFW loads the Vulkan loader itself, from a bundle's Frameworks/libvulkan.1.dylib (the client links it by its full
	# version's name): without it, "GLFW: Vulkan not supported"
	file(GLOB SPEEDO_PACKAGE_VULKAN_LOADER "${SPEEDO_PACKAGE_VCPKG}/lib/libvulkan.1.*.dylib")
	if(SPEEDO_PACKAGE_VULKAN_LOADER)
		get_filename_component(loaderName "${SPEEDO_PACKAGE_VULKAN_LOADER}" NAME)
		install(
			CODE "file(CREATE_LINK \"${loaderName}\" \"\${CMAKE_INSTALL_PREFIX}/Frameworks/libvulkan.1.dylib\" SYMBOLIC)"
			COMPONENT Client
			EXCLUDE_FROM_ALL
		)
	endif()
	# the macOS the binaries need (MACOSX_DEPLOYMENT_TARGET, the presets': the SDK's major version, see build.md's binary cache)
	set(SPEEDO_PACKAGE_MACOS_MINIMUM "$ENV{MACOSX_DEPLOYMENT_TARGET}")
	if(CMAKE_OSX_DEPLOYMENT_TARGET)
		set(SPEEDO_PACKAGE_MACOS_MINIMUM "${CMAKE_OSX_DEPLOYMENT_TARGET}")
	endif()
	configure_file("${CMAKE_CURRENT_SOURCE_DIR}/scripts/package/Info.plist.in" "${CMAKE_CURRENT_BINARY_DIR}/package/Info.plist" @ONLY)
	install(FILES "${CMAKE_CURRENT_BINARY_DIR}/package/Info.plist" DESTINATION . COMPONENT Client EXCLUDE_FROM_ALL)
	# the icon Info.plist names (CFBundleIconFile), made from speedo.svg by scripts/package/make-icons.ps1
	install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/scripts/package/speedo.icns" DESTINATION Resources COMPONENT Client EXCLUDE_FROM_ALL)
endif()
# Windows' installer: CPack's WiX generator (WiX 4 or later, the wix .NET tool), the Client component into Program
# Files\Speedo, a Start menu shortcut, and LICENSE shown to accept (as a .txt, which CPack converts to RTF). The upgrade
# code is the product's for good: an installer with a newer version replaces an older one instead of installing beside it
if(WIN32)
	configure_file("${CMAKE_CURRENT_SOURCE_DIR}/LICENSE" "${CMAKE_CURRENT_BINARY_DIR}/package/LICENSE.txt" COPYONLY)
	set(CPACK_GENERATOR WIX)
	set(CPACK_PACKAGE_NAME Speedo)
	set(CPACK_PACKAGE_VENDOR "Daniel Johansson")
	set(CPACK_PACKAGE_VERSION ${SPEEDO_VERSION_STRING})
	set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Speedo, a real-time renderer")
	set(CPACK_PACKAGE_INSTALL_DIRECTORY Speedo)
	set(CPACK_PACKAGE_EXECUTABLES client Speedo)
	set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_CURRENT_BINARY_DIR}/package/LICENSE.txt")
	set(CPACK_COMPONENTS_ALL Client)
	set(CPACK_COMPONENT_CLIENT_DISPLAY_NAME Speedo)
	set(CPACK_COMPONENT_CLIENT_REQUIRED ON)
	set(CPACK_WIX_VERSION 4)
	set(CPACK_WIX_ARCHITECTURE x64)
	set(CPACK_WIX_UPGRADE_GUID B1FBF828-95A9-4239-B39B-63F5209BB3EE)
	set(CPACK_WIX_PROGRAM_MENU_FOLDER Speedo)
	# Add or remove programs' icon (the executables and their Start menu shortcut have theirs from windows.rc)
	set(CPACK_WIX_PRODUCT_ICON "${CMAKE_CURRENT_SOURCE_DIR}/scripts/package/speedo.ico")
	include(CPack)
endif()

# tsan on macOS: each executable and shared library defines the guards of function local statics itself
# (src/core/tsanguard.cpp, which tsan instruments). They bound them from the first C++ dylib that exports them (each links
# libc++abi statically), not from the system's libc++abi, whose functions alone tsan interposes, so it reported reads of
# every static racing its initialization. An object's definition beats a dylib's export (lld), whatever the link order
if(APPLE AND SPEEDO_SANITIZE MATCHES "thread")
	get_property(SPEEDO_TARGETS DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
	foreach(target IN LISTS SPEEDO_TARGETS)
		get_target_property(type ${target} TYPE)
		if(type STREQUAL "EXECUTABLE" OR type STREQUAL "SHARED_LIBRARY")
			target_sources(${target} PRIVATE ${SPEEDO_SOURCE_DIR}/core/tsanguard.cpp)
		endif()
	endforeach()
endif()
