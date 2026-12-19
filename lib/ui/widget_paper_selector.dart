import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/app_typography.dart';
import 'package:thinkdumb/constants/widget_paper.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/platform/widget_settings.dart';
import 'package:thinkdumb/ui/widget_preview.dart';

/// A named, labelled palette. The selection is visible even at zero opacity.
class WidgetPaperSelector extends StatelessWidget {
  /// Current theme and selected paper.
  final WidgetDraft draft;

  /// Changes only the background colour of the draft.
  final ValueChanged<WidgetPaper> onChange;

  /// Creates a selector with the colours currently shown in the preview.
  const WidgetPaperSelector({required this.draft, required this.onChange, super.key});

  /// Keeps storage identifiers separate from localised colour names.
  String _name(Translations$homeWidget$en strings, WidgetPaper paper) => switch (paper) {
    WidgetPaper.natural => strings.natural,
    WidgetPaper.honey => strings.honey,
    WidgetPaper.peach => strings.peach,
    WidgetPaper.rose => strings.rose,
    WidgetPaper.lavender => strings.lavender,
    WidgetPaper.sky => strings.sky,
    WidgetPaper.mint => strings.mint,
  };

  /// Preserves a comfortable hit area when the palette needs to wrap.
  @override
  Widget build(BuildContext context) {
    final Translations$homeWidget$en strings = context.t.homeWidget;
    final FThemeData theme = context.theme;
    return Column(
      spacing: AppSpacing.settingsGap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(strings.background, style: AppTypography.setting(theme)),
            Text(_name(strings, draft.tint), style: AppTypography.readout(theme)),
          ],
        ),
        LayoutBuilder(
          builder: (context, bounds) {
            final bool compact = bounds.maxWidth < AppDimensions.swatchTarget * WidgetPaper.values.length;
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                for (final paper in WidgetPaper.values)
                  _Swatch(
                    name: _name(strings, paper),
                    color: draft.surface(context, paper),
                    ink: draft.ink(context),
                    size: compact ? AppDimensions.compactSwatchTarget : AppDimensions.swatchTarget,
                    selected: draft.tint == paper,
                    onPress: () => onChange(paper),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A single accessible colour button with a high-contrast selection ring.
class _Swatch extends StatelessWidget {
  /// Spoken and long-press label.
  final String name;

  /// Opaque sample for this theme.
  final Color color;

  /// Check mark colour for the sample.
  final Color ink;

  /// Touch target dimension computed from the available row width.
  final double size;

  /// Whether this paper is active.
  final bool selected;

  /// Updates the preview without closing the settings.
  final VoidCallback onPress;

  /// Builds one choice from the current palette.
  const _Swatch({required this.name, required this.color, required this.ink, required this.size, required this.selected, required this.onPress});

  /// The ring contrasts with the app background, the check with the widget.
  @override
  Widget build(BuildContext context) {
    final Color foreground = context.theme.colors.foreground;
    return FTooltip(
      tipBuilder: (_, _) => Text(name),
      child: FButton.icon(
        variant: .ghost,
        selected: selected,
        semanticsLabel: name,
        onPress: onPress,
        style: .delta(
          decoration: FVariants(
            const BoxDecoration(shape: BoxShape.circle),
            variants: {
              [.hovered, .pressed]: BoxDecoration(shape: BoxShape.circle, color: context.theme.colors.secondary),
            },
          ),
          iconContentStyle: .delta(
            padding: const .value(EdgeInsets.zero),
            constraints: BoxConstraints.tightFor(width: size, height: size),
          ),
        ),
        child: Container(
          width: AppDimensions.swatchRing,
          height: AppDimensions.swatchRing,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: selected ? Border.all(color: foreground, width: AppDimensions.swatchStroke) : null,
          ),
          child: Container(
            width: AppDimensions.swatchSize,
            height: AppDimensions.swatchSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: foreground.withValues(alpha: AppColors.swatchBorderOpacity)),
            ),
            child: selected ? Icon(FLucideIcons.check, size: AppDimensions.actionIcon, color: ink) : null,
          ),
        ),
      ),
    );
  }
}
