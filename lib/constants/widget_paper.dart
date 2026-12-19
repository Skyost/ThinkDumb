/// Opaque ARGB pairs shared by the preview and the generated Android resources.
/// Enum names are also stable preference keys. Opacity is applied separately.
enum WidgetPaper {
  /// Original neutral surface, also used for widgets created before colour selection.
  natural(0xFFFCFBF8, 0xFF212120),

  /// Warm yellow, inspired by the folded note icon.
  honey(0xFFFFE498, 0xFF554322),

  /// Soft orange.
  peach(0xFFFFCCAC, 0xFF613B2D),

  /// Blush pink.
  rose(0xFFF9C1CD, 0xFF5C3244),

  /// Pale violet.
  lavender(0xFFDFD1FB, 0xFF46365F),

  /// Powder blue.
  sky(0xFFC1DFFF, 0xFF253F5C),

  /// Fresh green.
  mint(0xFFBDE8D3, 0xFF214C3E);

  /// Paper used with dark lettering.
  final int light;

  /// Paper used with light lettering.
  final int dark;

  /// Defines matching colours for a single swatch.
  const WidgetPaper(this.light, this.dark);
}
