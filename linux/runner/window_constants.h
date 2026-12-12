#ifndef THINKDUMB_WINDOW_CONSTANTS_H_
#define THINKDUMB_WINDOW_CONSTANTS_H_

namespace thinkdumb {

/// Initial GTK window width in logical pixels.
constexpr int kWindowWidth = 440;

/// Initial GTK window height in logical pixels.
constexpr int kWindowHeight = 500;

/// Minimum width that leaves room for the formatting controls.
constexpr int kMinWindowWidth = 320;

/// Minimum height that keeps the document visible.
constexpr int kMinWindowHeight = 220;

/// Matches the light writing surface until Flutter paints the first frame.
constexpr char kWindowBackground[] = "#fcfbf8";

/// Dart channel used by the window pin action.
constexpr char kWindowChannel[] = "fr.skyost.thinkdumb/window";

}  // namespace thinkdumb

#endif  // THINKDUMB_WINDOW_CONSTANTS_H_
