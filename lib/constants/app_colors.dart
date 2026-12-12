import 'package:flutter/widgets.dart';

/// Custom colours shared by the editor and its controls.
/// ForUI supplies the remaining foreground, surface, border and error colours.
abstract final class AppColors {
  /// Warm writing surface in the light theme.
  static const paperLight = Color(0xFFFCFBF8);

  /// Low-glare writing surface in the dark theme.
  static const paperDark = Color(0xFF171716);

  /// Background of the folded note mark.
  static const accent = Color(0xFFFFD66B);

  /// Outline of the folded note on [accent].
  static const ink = Color(0xFF392905);

  /// Translucent amber stored in the Delta so highlights work in both themes.
  static const highlight = Color(0x66FFBF00);

  /// Tight shadow immediately below the toolbar.
  static const shadowNear = Color(0x08000000);

  /// Diffuse shadow below the toolbar.
  static const shadowFar = Color(0x0B000000);
}
