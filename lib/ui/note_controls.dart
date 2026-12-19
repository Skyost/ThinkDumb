import 'dart:async';

import 'package:fleather/fleather.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show StreamProviderFamily;
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/platform/window_pin.dart';
import 'package:thinkdumb/ui/about_dialog.dart';
import 'package:thinkdumb/ui/app_chrome.dart';

/// Actions currently available in the editing session.
typedef _History = ({bool undo, bool redo});

/// Fleather batches undo entries for 500 ms without notifying listeners when
/// the batch closes. Refresh availability separately from the disk save timer.
final StreamProviderFamily<_History, FleatherController> _historyProvider = StreamProvider.autoDispose.family<_History, FleatherController>((ref, editor) {
  final updates = StreamController<_History>();

  /// Re-read both actions when an undo batch opens or closes.
  void refresh() => updates.add((undo: editor.canUndo, redo: editor.canRedo));

  Timer? timer;
  final StreamSubscription<ParchmentChange> subscription = editor.document.changes.listen((change) {
    refresh();
    timer?.cancel();
    if (change.source != ChangeSource.history) {
      timer = Timer(AppConstants.historyBatchDelay, refresh);
    }
  });
  ref.onDispose(() {
    timer?.cancel();
    unawaited(subscription.cancel());
    unawaited(updates.close());
  });
  refresh();
  return updates.stream;
});

/// A session header with a local save indicator and history actions.
class NoteHeader extends ConsumerWidget {
  /// Editor providing undo and redo.
  final FleatherController controller;

  /// Creates the header for [controller].
  const NoteHeader({
    required this.controller,
    super.key,
  });

  /// Shows the save status and the actions available on this platform.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _History? history = ref.watch(_historyProvider(controller)).value;
    final SaveState state = ref.watch(noteProvider.select((value) => value.requireValue.status));
    final FThemeData theme = context.theme;
    final Translations strings = context.t;
    final String? error = switch (state) {
      SaveState.failed => strings.storage.saveFailed,
      SaveState.previewFailed => strings.homeWidget.updateFailed,
      _ => null,
    };
    return AppHeader(
      // Reserve enough width for both captions so actions do not shift on save.
      caption: state == SaveState.pending || state == SaveState.saved
          ? IndexedStack(
              index: state == SaveState.pending ? 0 : 1,
              children: [
                Text(context.t.storage.saving),
                Text(context.t.storage.saved),
              ],
            )
          : null,
      actions: [
        AppTool(
          label: strings.editor.undo,
          icon: FLucideIcons.undo2,
          onPress: (history?.undo ?? false) ? controller.undo : null,
        ),
        AppTool(
          label: strings.editor.redo,
          icon: FLucideIcons.redo2,
          onPress: (history?.redo ?? false) ? controller.redo : null,
        ),
        AppTool(
          label: strings.about.title(app: AppConstants.name),
          icon: FLucideIcons.info,
          onPress: () => showAppAbout(context),
        ),
        if (defaultTargetPlatform == TargetPlatform.linux) const _PinButton(),
      ],
      message: error == null
          ? null
          : OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: AppSpacing.retryGap,
              overflowSpacing: AppSpacing.retryLineGap,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(error, style: theme.typography.body.xs.copyWith(color: theme.colors.error)),
                ),
                FButton(
                  variant: .outline,
                  mainAxisSize: MainAxisSize.min,
                  onPress: ref.read(noteProvider.notifier).flush,
                  child: Text(strings.storage.retry),
                ),
              ],
            ),
    );
  }
}

/// Linux action that asks the window manager to keep the note visible.
class _PinButton extends ConsumerWidget {
  /// Creates a window pin action for this session.
  const _PinButton();

  /// Reflects the last successful platform request.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool pinned = ref.watch(windowPinProvider);
    return AppTool(
      label: pinned ? context.t.window.unpin : context.t.window.pin,
      icon: pinned ? FLucideIcons.pinOff : FLucideIcons.pin,
      selected: pinned,
      onPress: ref.read(windowPinProvider.notifier).toggle,
    );
  }
}

/// Compact formatting controls shared by touch and desktop layouts.
class FormatToolbar extends StatelessWidget {
  /// Editor to format.
  final FleatherController controller;

  /// Returns focus to the writing surface after formatting.
  final VoidCallback onFormat;

  /// Encodes the highlight in the ARGB format expected by Parchment.
  static final ParchmentAttribute<int> _highlight = ParchmentAttribute.backgroundColor.withColor(AppColors.highlight.toARGB32());

  /// Creates the toolbar, restoring the keyboard with [onFormat].
  const FormatToolbar({required this.controller, required this.onFormat, super.key});

  /// Updates active tools whenever the selection or its formatting changes.
  @override
  Widget build(BuildContext context) {
    final FColors colors = context.theme.colors;
    return AppToolbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final ParchmentStyle style = controller.getSelectionStyle();

            /// Toggle a single attribute while preserving unrelated styles.
            Widget toggle(String label, IconData icon, ParchmentAttribute attribute) {
              final bool active = style.containsSame(attribute);
              return AppTool(
                label: label,
                icon: icon,
                selected: active,
                onPress: () {
                  controller.formatSelection(active ? attribute.unset : attribute);
                  onFormat();
                },
              );
            }

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                toggle(context.t.editor.bold, FLucideIcons.bold, ParchmentAttribute.bold),
                toggle(context.t.editor.italic, FLucideIcons.italic, ParchmentAttribute.italic),
                toggle(context.t.editor.strike, FLucideIcons.strikethrough, ParchmentAttribute.strikethrough),
                toggle(context.t.editor.highlight, FLucideIcons.highlighter, _highlight),
                SizedBox(
                  height: AppDimensions.dividerHeight,
                  child: FDivider(
                    axis: Axis.vertical,
                    style: .delta(color: colors.border, padding: const .value(AppSpacing.divider)),
                  ),
                ),
                toggle(context.t.editor.bullets, FLucideIcons.list, ParchmentAttribute.ul),
                toggle(context.t.editor.checklist, FLucideIcons.listTodo, ParchmentAttribute.cl),
              ],
            );
          },
        ),
      ),
    );
  }
}
