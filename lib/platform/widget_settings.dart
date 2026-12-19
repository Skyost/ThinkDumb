import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thinkdumb/constants/widget_paper.dart';

/// Body sizes in logical pixels for the preview. Android uses matching sp resources.
enum WidgetTextSize {
  /// Compact text for small widgets.
  small(14),

  /// Default size of an existing widget.
  normal(16),

  /// Larger text for reading from a distance.
  large(20);

  /// Preview font size before accessibility scaling.
  final double fontSize;

  /// Creates a size whose name is also its Android storage key.
  const WidgetTextSize(this.fontSize);
}

/// Widget colours can follow Android or remain fixed independently of the editor.
enum WidgetPalette {
  /// Respect the system day/night setting.
  system,

  /// Always show light paper.
  light,

  /// Always show dark paper.
  dark,
}

/// The configuration activity closes as soon as Android accepts the draft.
enum WidgetSaveState {
  /// The appearance can be edited without changing the home screen.
  editing,

  /// Android is processing a single submission.
  saving,

  /// The appearance remains available for another attempt.
  failed,
}

/// An immutable draft belongs to just one Android configuration activity.
typedef WidgetDraft = ({bool showTitle, WidgetTextSize size, int opacity, WidgetPalette theme, WidgetPaper tint, WidgetSaveState status});

/// Loads preferences for the launcher-supplied ID without opening the editor.
final widgetSettingsProvider = AsyncNotifierProvider<WidgetSettings, WidgetDraft>(
  WidgetSettings.new,
  retry: (_, _) => null,
);

/// Edits remain in memory until the user confirms the new appearance.
class WidgetSettings extends AsyncNotifier<WidgetDraft> {
  /// Android stores background opacity as a whole percentage.
  static const fullOpacity = 100;

  /// New and reset widgets retain the original neutral paper and system theme.
  static const WidgetDraft defaults = (
    showTitle: true,
    size: WidgetTextSize.normal,
    opacity: fullOpacity,
    theme: WidgetPalette.system,
    tint: WidgetPaper.natural,
    status: WidgetSaveState.editing,
  );

  /// Bound exclusively to WidgetConfigurationActivity.
  static const _channel = MethodChannel('fr.skyost.thinkdumb/widget');

  /// Reads the current options, including defaults for newly placed widgets.
  @override
  Future<WidgetDraft> build() async {
    final Map<String, dynamic>? values = await _channel.invokeMapMethod<String, dynamic>('load');
    return (
      showTitle: values!['showTitle'] as bool,
      size: WidgetTextSize.values.byName(values['size'] as String),
      opacity: values['opacity'] as int,
      theme: WidgetPalette.values.byName(values['theme'] as String),
      tint: WidgetPaper.values.asNameMap()[values['tint']] ?? defaults.tint,
      status: WidgetSaveState.editing,
    );
  }

  /// Updates the live preview without changing the widget on the launcher.
  void edit({bool? showTitle, WidgetTextSize? size, int? opacity, WidgetPalette? theme, WidgetPaper? tint}) {
    final WidgetDraft current = state.requireValue;
    if (current.status == .saving) {
      return;
    }
    state = AsyncData((
      showTitle: showTitle ?? current.showTitle,
      size: size ?? current.size,
      opacity: opacity ?? current.opacity,
      theme: theme ?? current.theme,
      tint: tint ?? current.tint,
      status: WidgetSaveState.editing,
    ));
  }

  /// Resets the draft only. Cancelling still leaves the installed widget intact.
  void reset() {
    if (state.requireValue.status != .saving) {
      state = const AsyncData(defaults);
    }
  }

  /// Saves exactly the visible draft. Android refreshes the widget and closes
  /// its configuration activity on success. A failure keeps the draft for retry.
  Future<void> save() async {
    final WidgetDraft draft = state.requireValue;
    if (draft.status == .saving) {
      return;
    }

    /// Preserves the submitted appearance while the native call is in flight.
    WidgetDraft withStatus(WidgetSaveState status) => (
      showTitle: draft.showTitle,
      size: draft.size,
      opacity: draft.opacity,
      theme: draft.theme,
      tint: draft.tint,
      status: status,
    );

    state = AsyncData(withStatus(.saving));
    try {
      await _channel.invokeMethod<void>('save', {
        'showTitle': draft.showTitle,
        'size': draft.size.name,
        'opacity': draft.opacity,
        'theme': draft.theme.name,
        'tint': draft.tint.name,
      });
    } on PlatformException {
      if (ref.mounted) {
        state = AsyncData(withStatus(.failed));
      }
    }
  }
}
