import 'package:flutter/widgets.dart';

/// Insets and gaps in logical pixels, shared by touch and desktop layouts.
abstract final class AppSpacing {
  /// Margin between a modal and the smallest supported window.
  static const dialogMargin = EdgeInsets.all(16);

  /// Internal breathing room for the About card.
  static const dialogPadding = EdgeInsets.all(20);

  /// Separation between identity, privacy and controls.
  static const double dialogSection = 18;

  /// Separation between related lines and neighbouring dialog buttons.
  static const double dialogGap = 8;

  /// Separation between the license browser and the window edges.
  static const licenses = EdgeInsets.fromLTRB(16, 0, 16, 16);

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
