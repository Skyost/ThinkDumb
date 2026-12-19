import 'package:flutter/widgets.dart';
import 'package:thinkdumb/constants/widget_paper.dart';

/// Colours of the original landscape drawn behind the example note.
typedef LandscapeColors = ({Color sky, Color sun, Color far, Color middle, Color near});

/// Custom colours shared by the editor and its controls.
/// ForUI supplies the remaining foreground, surface, border and error colours.
abstract final class AppColors {
  /// Warm writing surface in the light theme.
  static final paperLight = Color(WidgetPaper.natural.light);

  /// Low-glare writing surface in the dark theme.
  static const paperDark = Color(0xFF171716);

  /// Foreground on the light widget.
  static const widgetInkLight = Color(0xFF201F1C);

  /// Foreground on the dark widget.
  static const widgetInkDark = Color(0xFFFAFAFA);

  /// Warm sky and layered hills behind the light widget preview.
  static const LandscapeColors dayLandscape = (sky: Color(0xFFFFEDC1), sun: Color(0xFFFFBF55), far: Color(0xFFE9AC78), middle: Color(0xFF94B7AD), near: Color(0xFF547C7D));

  /// A darker sample wallpaper keeps light text visible at low opacity.
  static const LandscapeColors nightLandscape = (sky: Color(0xFF323555), sun: Color(0xFFFFD988), far: Color(0xFF64567B), middle: Color(0xFF344866), near: Color(0xFF1D3140));

  /// Foreground opacity for the subtle outline separating swatches from paper.
  static const swatchBorderOpacity = 0.16;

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
