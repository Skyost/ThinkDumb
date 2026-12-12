import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Linux keep-above preference, scoped to the current session.
final windowPinProvider = NotifierProvider<WindowPin, bool>(WindowPin.new);

/// Applies the user's request to GTK before updating the displayed state.
class WindowPin extends Notifier<bool> {
  /// Channel registered by the Linux runner for the active GTK window.
  static const _window = MethodChannel('fr.skyost.thinkdumb/window');

  /// Each new window starts with normal stacking.
  @override
  bool build() => false;

  /// Requests a change from the window manager.
  Future<void> toggle() async {
    final bool pinned = !state;
    await _window.invokeMethod<void>('keepAbove', pinned);
    if (ref.mounted) {
      state = pinned;
    }
  }
}
