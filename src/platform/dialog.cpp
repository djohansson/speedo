#include <platform/dialog.h>

#if defined(__OSX__)
#	include <CoreFoundation/CoreFoundation.h>
#elif defined(__WINDOWS__)
#	ifndef WIN32_LEAN_AND_MEAN
#		define WIN32_LEAN_AND_MEAN
#	endif
#	ifndef NOMINMAX
#		define NOMINMAX
#	endif
#	include <windows.h>
#	include <string>
#endif

namespace platform
{

#if defined(__WINDOWS__)
namespace
{

[[nodiscard]] std::wstring Wide(std::string_view text)
{
	const int length = MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0);
	std::wstring wide(static_cast<size_t>(length), L'\0');
	MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()), wide.data(), length);
	return wide;
}

} // namespace
#endif

void ShowErrorDialog(std::string_view title, std::string_view message)
{
#if defined(__OSX__)
	auto string = [](std::string_view text)
	{
		return CFStringCreateWithBytes(
			kCFAllocatorDefault, reinterpret_cast<const UInt8*>(text.data()), static_cast<CFIndex>(text.size()), kCFStringEncodingUTF8, false);
	};
	CFStringRef header = string(title);
	CFStringRef body = string(message);
	CFOptionFlags response = 0;
	CFUserNotificationDisplayAlert(
		0, kCFUserNotificationStopAlertLevel, nullptr, nullptr, nullptr, header, body, CFSTR("Quit"), nullptr, nullptr, &response);
	CFRelease(body);
	CFRelease(header);
#elif defined(__WINDOWS__)
	MessageBoxW(nullptr, Wide(message).c_str(), Wide(title).c_str(), MB_OK | MB_ICONERROR | MB_TOPMOST);
#else
	(void)title;
	(void)message;
#endif
}

} // namespace platform
