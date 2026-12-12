import 'package:flutter/widgets.dart';
import 'package:thinkdumb/constants/app_colors.dart';

/// Component geometry and viewport limits in logical pixels.
abstract final class AppDimensions {
  /// Keeps the About dialog compact on wide desktop windows.
  static const aboutConstraints = BoxConstraints(maxWidth: 380);

  /// Size of the shield next to the privacy heading.
  static const double privacyIcon = 16;

  /// Keeps long lines readable in maximised windows.
  static const double editorMaxWidth = 800;

  /// Hide the header below this height when the keyboard covers the note.
  static const double headerMinViewport = 180;

  /// Height reserved for the editor and toolbar if the header needs to scroll.
  static const double editorAndToolbarReserve = 114;

  /// Hide the toolbar below this height to keep the editor usable.
  static const double toolbarMinViewport = 100;

  /// Size of the warning icon on the file recovery screen.
  static const double warningIcon = 32;

  /// Size of the folded note glyph inside the logo.
  static const double logoIcon = 21;

  /// Corner shape of the amber logo tile.
  static const logoRadius = BorderRadius.all(Radius.circular(11));

  /// Glyph size inside a ForUI action button.
  static const double actionIcon = 19;

  /// Length of the vertical rule separating format groups.
  static const double dividerHeight = 22;

  /// Rounded outline of the floating toolbar.
  static const toolbarRadius = BorderRadius.all(Radius.circular(16));

  /// Two layers separate the toolbar from the writing surface.
  static const toolbarShadows = [
    BoxShadow(color: AppColors.shadowNear, offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: AppColors.shadowFar, offset: Offset(0, 4), blurRadius: 12),
  ];
}
