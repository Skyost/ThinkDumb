import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Text styles derived from the active ForUI theme on each platform.
abstract final class AppTypography {
  /// Shared by paragraphs, list items and the placeholder.
  static TextStyle editor(FThemeData theme) => theme.typography.body.sm.copyWith(
    color: theme.colors.foreground,
    fontSize: 17,
    height: 1.55,
  );

  /// Application name next to the logo.
  static TextStyle title(FThemeData theme) => theme.typography.display.md.copyWith(
    fontSize: 17,
    height: 1.25,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w700,
  );

  /// Secondary line beneath the application name.
  static TextStyle caption(FThemeData theme) => theme.typography.body.xs2.copyWith(
    fontSize: 12,
    height: 1.5,
    color: theme.colors.mutedForeground,
  );
}
