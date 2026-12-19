import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/app_typography.dart';
import 'package:thinkdumb/ui/note_logo.dart';

/// Shared header for the editor, widget configuration and license browser.
class AppHeader extends StatelessWidget {
  /// Product name on top-level screens or the current page on nested routes.
  final Widget title;

  /// Navigation control for pages opened over another screen.
  final Widget? leading;

  /// Screen name or save status, shown below the title.
  final Widget? caption;

  /// Actions aligned to the trailing edge, wrapping on narrow screens.
  final List<Widget> actions;

  /// Optional recovery action below the header.
  final Widget? message;

  /// Builds the app identity and the current screen's actions.
  const AppHeader({this.title = const Text(AppConstants.name), this.leading, this.actions = const [], this.caption, this.message, super.key});

  /// Keeps the title readable when the actions need their own line.
  @override
  Widget build(BuildContext context) {
    final FThemeData theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Padding(
        padding: AppSpacing.header,
        child: Column(
          children: [
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.logoGap,
                  children: [
                    ?leading,
                    const NoteLogo(),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DefaultTextStyle(style: AppTypography.title(theme), child: title),
                          if (caption case final caption?) DefaultTextStyle(style: AppTypography.caption(theme), child: caption),
                        ],
                      ),
                    ),
                  ],
                ),
                if (actions.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, children: actions),
              ],
            ),
            ?message,
          ],
        ),
      ),
    );
  }
}

/// Floating surface for the editor tools and widget confirmation buttons.
class AppToolbar extends StatelessWidget {
  /// Controls that share the same border, shadow and padding.
  final Widget child;

  /// Groups the actions available on the current screen.
  const AppToolbar({required this.child, super.key});

  /// Matches the ForUI card colour in both brightness modes.
  @override
  Widget build(BuildContext context) {
    final FColors colors = context.theme.colors;
    return Padding(
      padding: AppSpacing.toolbarMargin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.border),
          borderRadius: AppDimensions.toolbarRadius,
          boxShadow: AppDimensions.toolbarShadows,
        ),
        child: Padding(padding: AppSpacing.toolbarPadding, child: child),
      ),
    );
  }
}

/// One accessible action shared by the header and formatting toolbar.
class AppTool extends StatelessWidget {
  /// Localised text for the tooltip and assistive technologies.
  final String label;

  /// Lucide symbol identifying the action.
  final IconData icon;

  /// A null callback disables the action.
  final VoidCallback? onPress;

  /// Whether this action is currently toggled on.
  final bool selected;

  /// Creates an icon button with an optional selected state.
  const AppTool({required this.label, required this.icon, required this.onPress, this.selected = false, super.key});

  /// Uses the platform button density while preserving the icon size.
  @override
  Widget build(BuildContext context) => FTooltip(
    tipBuilder: (context, _) => Text(label),
    child: FButton.icon(
      variant: selected ? .primary : .ghost,
      size: defaultTargetPlatform == TargetPlatform.linux ? .lg : .md,
      semanticsLabel: label,
      selected: selected,
      onPress: onPress,
      child: Icon(icon, size: AppDimensions.actionIcon),
    ),
  );
}
