import 'package:flutter/widgets.dart';
import 'package:thinkdumb/constants/app_colors.dart';

/// Component geometry and viewport limits in logical pixels.
abstract final class AppDimensions {
  /// Keeps widget configuration readable in landscape.
  static const settingsConstraints = BoxConstraints(maxWidth: 480);

  /// Native widget corner radius, in logical pixels.
  static const widgetCorner = 22.0;

  /// Radius of the preview matching the native launcher widget.
  static const widgetRadius = BorderRadius.all(Radius.circular(widgetCorner));

  /// Touch area for each background colour.
  static const swatchTarget = 44.0;

  /// Slightly smaller touch area for narrow phones.
  static const compactSwatchTarget = 40.0;

  /// Diameter of the selected colour's outer ring.
  static const swatchRing = 40.0;

  /// Stroke outlining the selected paper.
  static const swatchStroke = 2.0;

  /// Diameter of the painted sample inside each touch area.
  static const swatchSize = 32.0;

  /// Theme symbols inside the segmented buttons.
  static const settingIcon = 16.0;

  /// Leave room for both actions and their labels at larger text scales.
  static const actionsMinWidth = 272.0;

  /// Narrow layouts need smaller gutters to accommodate the colour row.
  static const compactWidth = 352.0;

  /// Shorter phones use closer spacing to keep the preview in sight.
  static const compactHeight = 800.0;

  /// Allow the action bar to scroll too on very short or heavily scaled displays.
  static const settingsMinHeight = 380.0;

  /// Reserves the largest standard header and body so the controls do not jump.
  static const widgetPreview = BoxConstraints(minHeight: 120);

  /// Square dimensions of the preview icon.
  static const widgetIcon = 24.0;

  /// Keeps dialogs compact on wide desktop windows.
  static const dialogConstraints = BoxConstraints(maxWidth: 380);

  /// Caps long lines of license text at a comfortable reading width.
  static const licenseConstraints = BoxConstraints(maxWidth: 620);

  /// Inset for each level of indentation in a bundled license.
  static const licenseIndent = 14.0;

  /// Prevents source indentation from squeezing text on narrow phones.
  static const licenseMaxIndent = 3;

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
