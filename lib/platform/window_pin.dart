import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Desktop keep-above preference, scoped to the current session.
final windowPinProvider = NotifierProvider<WindowPin, bool>(WindowPin.new);

/// Applies the user's request before updating the displayed state.
class WindowPin extends Notifier<bool> {
  /// Channel registered by each desktop runner for its main window.
  static const _window = MethodChannel('fr.skyost.thinkdumb/window');

  /// Each new window starts with normal stacking.
  @override
  bool build() => false;

  /// Requests a change from the window manager.
  Future<void> toggle() async {
    final bool pinned = !state;
    try {
      await _window.invokeMethod<void>('keepAbove', pinned);
    } on PlatformException {
      // The window manager refused the request. Keep the previous state.
      return;
    }
    if (ref.mounted) {
      state = pinned;
    }
  }
}
