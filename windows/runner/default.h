#ifndef RUNNER_DEFAULT_H_
#define RUNNER_DEFAULT_H_

#include <string>

// Tells Windows which files this program opens, so that it appears under
// "Open with" and in Settings > Default apps. For everyone or for this user.
bool RegisterFileTypes(bool everyone);
void UnregisterFileTypes(bool everyone);

// Whether the usual files of a kind ("music" or "video") open here.
bool IsDefaultFor(const std::string& kind);

// Windows lets only the person choose, so this opens the page to do it.
bool OpenDefaultSettings();

// Hands files, one per line, to a window that is already open; false if there is none.
bool HandToOpenWindow(const std::string& paths);

// WM_COPYDATA with this number carries paths in UTF-8, one per line.
constexpr unsigned long kOpenPath = 0x496E674D;
// Marks the windows that take them.
constexpr wchar_t kTakesPaths[] = L"IngUnMediaTakesPaths";

#endif  // RUNNER_DEFAULT_H_
