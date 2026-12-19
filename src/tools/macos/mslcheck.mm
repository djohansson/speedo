// mslcheck: compiles Metal shading language files with Metal's runtime compiler (MTLDevice newLibraryWithSource, MSL 3.2,
// fast math), as a Metal backend compiles slang's output at run time, and prints each file's result and its errors
// (macOS; scripts/shadercheck.ps1 -Target metal -Validate builds and runs it: see docs/backends-plan.md).
//
//   mslcheck <file.metal>...
//
// Xcode's offline compiler (xcrun metal) needs the Metal Toolchain component; this needs only the framework. Built by
// shadercheck.ps1 with the command line tools' clang: clang++ -std=c++20 -fobjc-arc -framework Metal -framework
// Foundation mslcheck.mm -o mslcheck. Exits 1 if any file fails, 2 without a Metal device.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <atomic>
#include <chrono>
#include <cstdio>

int main(int argc, char** argv)
{
	@autoreleasepool
	{
		id<MTLDevice> device = MTLCreateSystemDefaultDevice();
		if (device == nil)
		{
			std::fprintf(stderr, "no Metal device\n");
			return 2;
		}
		std::printf("device: %s\n", device.name.UTF8String);
		MTLCompileOptions* options = [MTLCompileOptions new];
		options.languageVersion = MTLLanguageVersion3_2;
		options.mathMode = MTLMathModeRelaxed; // as the Metal backend compiles them (src/rhi/metal/shader.cpp)
		options.mathFloatingPointFunctions = MTLMathFloatingPointFunctionsFast;
		// (the files at once, as many as the system's queue runs: one after the other the main layouts' took minutes; each
		// file's report into its own slot, printed in the order given)
		int count = argc - 1;
		NSMutableArray<NSString*>* reports = [NSMutableArray arrayWithCapacity:count];
		for (int it = 0; it < count; it++)
			[reports addObject:@""];
		std::atomic<int> failedCount = 0;
		std::atomic<int>* failed = &failedCount; // (a block takes a copy of what it captures)
		dispatch_apply(static_cast<size_t>(count), dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t fileIt) {
			@autoreleasepool
			{
				NSError* error = nil;
				NSString* path = [NSString stringWithUTF8String:argv[fileIt + 1]];
				NSString* source = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&error];
				NSMutableString* report = [NSMutableString string];
				if (source == nil)
				{
					[report appendFormat:@"FAIL %s (unreadable)\n", argv[fileIt + 1]];
					(*failed)++;
				}
				else
				{
					auto start = std::chrono::steady_clock::now();
					id<MTLLibrary> library = [device newLibraryWithSource:source options:options error:&error];
					double milliseconds = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
					if (library == nil)
					{
						(*failed)++;
						[report appendFormat:@"FAIL %@ (%.0f ms)\n", path.lastPathComponent, milliseconds];
						for (NSString* line in [error.localizedDescription componentsSeparatedByString:@"\n"])
							if ([line containsString:@"error"])
								[report appendFormat:@"    %@\n", line];
					}
					else
					{
						[report appendFormat:@"OK %@ (%.0f ms, %lu functions)\n", path.lastPathComponent, milliseconds,
							static_cast<unsigned long>(library.functionNames.count)];
					}
				}
				@synchronized(reports)
				{
					reports[fileIt] = report;
				}
			}
		});
		for (NSString* report in reports)
			std::fputs(report.UTF8String, stdout);
		std::printf("%d of %d failed\n", failedCount.load(), count);
		return failedCount == 0 ? 0 : 1;
	}
}
