import 'package:flutter/widgets.dart';

/// Insets and gaps in logical pixels, shared by touch and desktop layouts.
abstract final class AppSpacing {
  /// Outer gutter around widget configuration controls.
  static const settings = EdgeInsets.fromLTRB(22, 18, 22, 14);

  /// Preserve room for all seven swatches on compact screens.
  static const compactSettings = EdgeInsets.fromLTRB(16, 12, 16, 8);

  /// Keep the actions aligned to the same edge as the compact form.
  static const compactSettingsActions = EdgeInsets.symmetric(horizontal: 8);

  /// Vertical separation of widget settings.
  static const settingsSection = 18.0;

  /// Closer vertical rhythm when the available height is limited.
  static const compactSection = 11.0;

  /// Space between the controls in a single settings group.
  static const settingsGap = 8.0;

  /// Padding around each segmented control.
  static const choiceInset = EdgeInsets.all(4);

  /// Space between the icon and the option name.
  static const choiceGap = 5.0;

  /// Match the toolbar with the outer gutter of the form.
  static const settingsActions = EdgeInsets.symmetric(horizontal: 14);

  /// Surround the sample with enough wallpaper to show the transparency.
  static const wallpaperInset = 20.0;

  /// Slimmer landscape frame on small displays.
  static const compactWallpaperInset = 14.0;

  /// Inset of the widget text, matching Android dimensions.
  static const widgetPadding = EdgeInsets.all(14);

  /// Margin between a modal and the smallest supported window.
  static const dialogMargin = EdgeInsets.all(16);

  /// Internal breathing room for the About card.
  static const dialogPadding = EdgeInsets.all(20);

  /// Separation between identity, privacy and controls.
  static const double dialogSection = 18;

  /// Separation between related lines and neighbouring dialog buttons.
  static const double dialogGap = 8;

  /// Align license text with the editor and leave room below the last paragraph.
  static const licenses = EdgeInsets.fromLTRB(22, 18, 22, 24);

  /// Distinguish the app license from bundled dependencies.
  static const licenseSection = EdgeInsets.only(top: 24, bottom: 8);

  /// Vertical breathing room around each selectable package name.
  static const licenseRow = EdgeInsets.symmetric(vertical: 14);

  /// Separation between the package name, notice count and disclosure icon.
  static const licenseGap = 8.0;

  /// Space between paragraphs after reflowing lines from plain text files.
  static const licenseParagraph = 14.0;

  /// Keeps the empty hint aligned with the first character of the document.
  static const editor = EdgeInsets.fromLTRB(22, 18, 22, 12);

  /// Extra breathing room after a paragraph or list item.
  static const double paragraph = 4;

  /// Leaves room for the action buttons on the trailing edge.
  static const header = EdgeInsets.fromLTRB(18, 12, 12, 12);

  /// Inset around the folded note icon.
  static const logo = EdgeInsets.all(8);

  /// Distance between the icon and the application name.
  static const double logoGap = 11;

  /// Space between the save error and the retry action.
  static const double retryGap = 8;

  /// Vertical space when the retry action wraps onto a new line.
  static const double retryLineGap = 4;

  /// Vertical rhythm on the file recovery screen.
  static const double recoveryGap = 16;

  /// Clearance around the floating toolbar, including its shadow.
  static const toolbarMargin = EdgeInsets.fromLTRB(8, 8, 8, 14);

  /// Space between format buttons and their enclosing border.
  static const toolbarPadding = EdgeInsets.all(5);

  /// Separates inline formatting from list commands.
  static const divider = EdgeInsets.symmetric(horizontal: 6);
}
