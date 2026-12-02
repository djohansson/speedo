#pragma once

#include <string_view>

namespace platform
{

// a modal alert, the system's, with a title, a message and one button (Quit on macOS, OK on Windows), returning once it
// is dismissed: a
// CFUserNotification's on macOS, a message box on Windows. Linux has none to show (glfw offers none): nothing there, the
// caller prints the message
void ShowErrorDialog(std::string_view title, std::string_view message);

} // namespace platform
