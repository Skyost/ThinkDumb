import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/app_typography.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/platform/widget_settings.dart';
import 'package:thinkdumb/ui/app_chrome.dart';
import 'package:thinkdumb/ui/widget_paper_selector.dart';
import 'package:thinkdumb/ui/widget_preview.dart';

/// Appearance editor for a single Android home screen widget.
class WidgetSettingsPage extends ConsumerWidget {
  /// Creates the page launched by the widget host.
  const WidgetSettingsPage({super.key});

  /// Uses the editor's paper and header without opening the private document.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool dark = context.theme.colors.brightness == Brightness.dark;
    final Translations strings = context.t;
    final Size screen = MediaQuery.sizeOf(context);
    final bool compact = screen.height < AppDimensions.compactHeight || screen.width < AppDimensions.compactWidth;
    final EdgeInsets gutter = compact ? AppSpacing.compactSettings : AppSpacing.settings;
    final AsyncValue<WidgetDraft> settings = ref.watch(widgetSettingsProvider);
    final WidgetDraft? draft = settings.asData?.value;
    final WidgetSettings controller = ref.read(widgetSettingsProvider.notifier);
    final header = AppHeader(
      caption: Text(strings.homeWidget.settings),
      actions: [
        AppTool(
          label: strings.homeWidget.reset,
          icon: FLucideIcons.rotateCcw,
          onPress: draft == null || draft == WidgetSettings.defaults || draft.status == .saving ? null : controller.reset,
        ),
      ],
    );
    final Widget body = settings.when(
      skipLoadingOnRefresh: false,
      data: (draft) => _SettingsForm(draft: draft, compact: compact),
      loading: () => Center(child: FCircularProgress(semanticsLabel: strings.homeWidget.settings)),
      error: (_, _) => Column(
        spacing: AppSpacing.settingsGap,
        children: [
          Text(strings.homeWidget.loadFailed),
          FButton(onPress: () => ref.invalidate(widgetSettingsProvider), child: Text(strings.storage.retry)),
        ],
      ),
    );
    final Widget? actions = draft == null ? null : _Actions(draft: draft, compact: compact);
    return FScaffold(
      childPad: false,
      scaffoldStyle: .delta(backgroundColor: dark ? AppColors.paperDark : AppColors.paperLight),
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: AppDimensions.settingsConstraints,
            child: LayoutBuilder(
              builder: (context, bounds) {
                // In landscape or with large fonts, let the header and actions scroll too.
                if (bounds.maxHeight < AppDimensions.settingsMinHeight * AppTypography.labelScale(context)) {
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        header,
                        Padding(padding: gutter, child: body),
                        ?actions,
                      ],
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    Expanded(
                      child: SingleChildScrollView(padding: gutter, child: body),
                    ),
                    ?actions,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// One local draft drives the swatches, the sample note and the controls.
class _SettingsForm extends ConsumerWidget {
  /// Current uncommitted appearance.
  final WidgetDraft draft;

  /// Enables closer spacing on short or narrow phones.
  final bool compact;

  /// Creates the controls for [draft].
  const _SettingsForm({required this.draft, required this.compact});

  /// Groups the paper and transparency directly below the example.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WidgetSettings controller = ref.read(widgetSettingsProvider.notifier);
    final Translations$homeWidget$en strings = context.t.homeWidget;
    final FThemeData theme = context.theme;

    /// Converts the slider's fractional value to a localised whole percentage.
    String percent(double value) => strings.percent(value: (value * WidgetSettings.fullOpacity).round());

    return AbsorbPointer(
      absorbing: draft.status == .saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: compact ? AppSpacing.compactSection : AppSpacing.settingsSection,
        children: [
          WidgetPreview(draft: draft, inset: compact ? AppSpacing.compactWallpaperInset : AppSpacing.wallpaperInset),
          WidgetPaperSelector(
            draft: draft,
            onChange: (tint) => controller.edit(tint: tint),
          ),
          FSlider(
            label: Row(
              children: [
                Expanded(child: Text(strings.opacity, style: AppTypography.setting(theme))),
                Text(strings.percent(value: draft.opacity), style: AppTypography.readout(theme)),
              ],
            ),
            control: .liftedContinuous(
              value: FSliderValue(max: draft.opacity / WidgetSettings.fullOpacity),
              onChange: (value) => controller.edit(opacity: (value.max * WidgetSettings.fullOpacity).round()),
            ),
            tooltipBuilder: (_, value) => Text(percent(value)),
            semanticValueFormatterCallback: percent,
          ),
          _ChoiceGroup<WidgetPalette>(
            label: strings.theme,
            choices: {.system: strings.system, .light: strings.light, .dark: strings.dark},
            icons: const {.system: FLucideIcons.monitor, .light: FLucideIcons.sun, .dark: FLucideIcons.moon},
            value: draft.theme,
            onChange: (theme) => controller.edit(theme: theme),
          ),
          _ChoiceGroup<WidgetTextSize>(
            label: strings.textSize,
            choices: {.small: strings.small, .normal: strings.normal, .large: strings.large},
            value: draft.size,
            onChange: (size) => controller.edit(size: size),
          ),
          FSwitch(
            label: Text(strings.showTitle, style: AppTypography.setting(theme)),
            leadingLabel: true,
            value: draft.showTitle,
            onChange: (value) => controller.edit(showTitle: value),
          ),
        ],
      ),
    );
  }
}

/// Mutually exclusive options laid out like the editor's toolbar.
class _ChoiceGroup<T> extends StatelessWidget {
  /// Visible group heading.
  final String label;

  /// Available options in display order.
  final Map<T, String> choices;

  /// Optional theme symbols, always paired with a label.
  final Map<T, IconData>? icons;

  /// Option reflected by the preview.
  final T value;

  /// Updates the selected appearance setting.
  final ValueChanged<T> onChange;

  /// Builds a single group of labelled buttons.
  const _ChoiceGroup({required this.label, required this.choices, required this.value, required this.onChange, this.icons});

  /// Uses equal segments at normal sizes and stacks long labels for accessibility.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.settingsGap,
    children: [
      Text(label, style: AppTypography.setting(context.theme)),
      Container(
        padding: AppSpacing.choiceInset,
        decoration: BoxDecoration(color: context.theme.colors.muted, borderRadius: AppDimensions.toolbarRadius),
        child: LayoutBuilder(
          builder: (context, bounds) {
            // Some system fonts need more space for the same translated label.
            final double available = bounds.maxWidth / choices.length - AppSpacing.choiceInset.horizontal;
            final double longest = _labelWidth(context);
            final bool vertical = available < longest;
            final bool showIcons = icons != null && (vertical || available >= longest + AppDimensions.settingIcon + AppSpacing.choiceGap);
            final List<FButton> buttons = [
              for (final entry in choices.entries)
                FButton(
                  size: .sm,
                  selected: value == entry.key,
                  variant: value == entry.key ? .primary : .ghost,
                  style: const .delta(
                    contentStyle: .delta(padding: .value(AppSpacing.choiceInset), spacing: AppSpacing.choiceGap),
                  ),
                  onPress: () => onChange(entry.key),
                  prefix: showIcons ? Icon(icons![entry.key], size: AppDimensions.settingIcon) : null,
                  child: Flexible(child: Text(entry.value, textAlign: TextAlign.center)),
                ),
            ];
            if (vertical) {
              return Column(children: buttons);
            }
            return Row(children: [for (final button in buttons) Expanded(child: button)]);
          },
        ),
      ),
    ],
  );

  /// Measures all choices with the active ForUI font and accessibility scaling.
  double _labelWidth(BuildContext context) {
    final TextStyle style = context.theme.typography.body.sm.copyWith(fontWeight: FontWeight.w500);
    final painter = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context));
    double longest = 0;
    for (final String title in choices.values) {
      painter
        ..text = TextSpan(text: title, style: style)
        ..layout();
      if (painter.width > longest) {
        longest = painter.width;
      }
    }
    painter.dispose();
    return longest.ceilToDouble();
  }
}

/// Keeps confirmation reachable while scrolling the settings.
class _Actions extends ConsumerWidget {
  /// Submission state and any recoverable error.
  final WidgetDraft draft;

  /// Enables closer spacing on short or narrow phones.
  final bool compact;

  /// Creates the action bar for the current draft.
  const _Actions({required this.draft, required this.compact});

  /// Allows retries without discarding the user's choices.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Translations$homeWidget$en strings = context.t.homeWidget;
    final bool saving = draft.status == .saving;
    return Padding(
      padding: compact ? AppSpacing.compactSettingsActions : AppSpacing.settingsActions,
      child: Column(
        children: [
          if (draft.status == .failed)
            Semantics(
              liveRegion: true,
              child: Text(strings.saveFailed, style: TextStyle(color: context.theme.colors.destructive)),
            ),
          AppToolbar(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final buttons = <FButton>[
                  FButton(
                    variant: .ghost,
                    onPress: saving ? null : SystemNavigator.pop,
                    child: Flexible(child: Text(strings.cancel)),
                  ),
                  FButton(
                    onPress: saving ? null : ref.read(widgetSettingsProvider.notifier).save,
                    prefix: const Icon(FLucideIcons.check),
                    child: Flexible(child: Text(strings.save, textAlign: TextAlign.center)),
                  ),
                ];
                if (bounds.maxWidth < AppDimensions.actionsMinWidth * AppTypography.labelScale(context)) {
                  return Column(children: buttons);
                }
                return Row(children: [for (final button in buttons) Expanded(child: button)]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
