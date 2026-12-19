import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Text styles derived from the active ForUI theme on each platform.
abstract final class AppTypography {
  /// Scale breakpoints against the actual ForUI label size on Android, where
  /// the text scaler can apply different factors to large and small fonts.
  static double labelScale(BuildContext context) {
    final double size = context.theme.typography.body.sm.fontSize!;
    return MediaQuery.textScalerOf(context).scale(size) / size;
  }

  /// Labels introducing groups of controls or related packages.
  static TextStyle setting(FThemeData theme) => theme.typography.body.sm.copyWith(fontSize: 15, fontWeight: FontWeight.w600);

  /// Long-form notices share the editor's line spacing.
  static TextStyle license(FThemeData theme) => editor(theme).copyWith(fontSize: 16);

  /// Secondary readouts beside the setting labels.
  static TextStyle readout(FThemeData theme) => theme.typography.body.sm.copyWith(
    color: theme.colors.mutedForeground,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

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
