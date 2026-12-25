import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:fleather/fleather.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/platform/target.dart';
import 'package:thinkdumb/ui/exit_dialog.dart';
import 'package:thinkdumb/ui/note_controls.dart';
import 'package:thinkdumb/ui/note_editor.dart';
import 'package:thinkdumb/ui/recovery_view.dart';

/// Only enters the editor after a successful read, including the first launch.
class NotePage extends ConsumerWidget {
  /// Creates the single application route.
  const NotePage({super.key});

  /// Keeps recovery actions available when the note cannot be decoded.
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(noteProvider)
      .when(
        skipLoadingOnRefresh: false,
        data: (_) => const _Session(),
        loading: () => FScaffold(
          child: Center(child: FCircularProgress(semanticsLabel: context.t.storage.opening)),
        ),
        error: (_, _) => FScaffold(
          child: SafeArea(
            child: RecoveryView(
              message: context.t.storage.openFailed,
              onRetry: () => ref.invalidate(noteProvider),
            ),
          ),
        ),
      );
}

/// Keeps Fleather's selection, focus and undo history local to the editor.
class _Session extends ConsumerStatefulWidget {
  /// Starts an editing session for the loaded note.
  const _Session();

  /// Keeps a single editor alive across save and locale updates.
  @override
  ConsumerState<_Session> createState() => _SessionState();
}

/// Owns the mutable editing resources for the lifetime of the loaded note.
class _SessionState extends ConsumerState<_Session> {
  /// Allows a toolbar action to restore the keyboard.
  final _editorKey = GlobalKey<EditorState>();

  /// Requests a flush when the user leaves the app.
  late final AppLifecycleListener _lifecycle;

  /// Holds the interactive document, selection and undo stack.
  late final FleatherController _controller;

  /// Persists immutable snapshots independently of the editor.
  late final NoteController _notes;

  /// Watches content edits including inline checkbox changes.
  late final StreamSubscription<ParchmentChange> _changes;

  /// Shared by repeated close requests so each receives the same answer.
  Future<bool>? _exitConfirmation;

  /// Connects document changes and platform lifecycle events to persistence.
  @override
  void initState() {
    super.initState();
    _notes = ref.read(noteProvider.notifier);
    final ParchmentDocument document = ref.read(noteProvider).requireValue.note.createDocument();
    _controller = FleatherController(document: document);
    // Checkbox changes can skip controller notifications. Selection changes
    // should never reset the save timer, so observe the document directly.
    _changes = document.changes.listen((_) => _notes.edit(Note.capture(document)));
    _lifecycle = AppLifecycleListener(
      onInactive: _flush,
      onHide: _flush,
      onPause: _flush,
      onExitRequested: _onExitRequested,
    );
  }

  /// Captures even the edits that the asynchronous stream has yet to deliver.
  Future<void> _flush() {
    _notes.edit(Note.capture(_controller.document));
    return _notes.flush();
  }

  /// Keeps the window open for pending edits. If saving fails, the user decides.
  Future<AppExitResponse> _onExitRequested() async {
    await _flush();
    if (!mounted) {
      return AppExitResponse.exit;
    }
    final bool exit = switch (ref.read(noteProvider).requireValue.status) {
      SaveState.failed => await (_exitConfirmation ??= confirmUnsavedExit(context).whenComplete(() => _exitConfirmation = null)),
      SaveState.pending => false,
      _ => true,
    };
    return exit ? AppExitResponse.exit : AppExitResponse.cancel;
  }

  /// Stops lifecycle and document listeners before releasing the editor.
  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_changes.cancel());
    _controller.dispose();
    super.dispose();
  }

  /// Prioritises writing space when the keyboard reduces the viewport.
  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      SingleActivator(LogicalKeyboardKey.keyS, control: !usesCommandKey, meta: usesCommandKey): _flush,
      // Fleather uses Tab for indentation. F6 moves to the format controls.
      const SingleActivator(LogicalKeyboardKey.f6): () => FocusScope.of(context).nextFocus(),
    },
    child: FScaffold(
      childPad: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              if (constraints.maxHeight >= AppDimensions.headerMinViewport)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: constraints.maxHeight - AppDimensions.editorAndToolbarReserve),
                  child: SingleChildScrollView(child: NoteHeader(controller: _controller)),
                ),
              Expanded(
                child: NoteEditor(controller: _controller, editorKey: _editorKey),
              ),
              if (constraints.maxHeight >= AppDimensions.toolbarMinViewport)
                FormatToolbar(
                  controller: _controller,
                  onFormat: () => _editorKey.currentState?.requestKeyboard(),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
