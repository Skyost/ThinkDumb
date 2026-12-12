import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_store.dart';
import 'package:thinkdumb/platform/home_preview.dart';

/// Local persistence, replaceable by an in-memory store in tests.
final noteStoreProvider = Provider<NoteStore>((_) => const NoteStore());

/// The launcher is an optional secondary output, independent of persistence.
final homePreviewProvider = Provider<Future<void> Function(Note)?>((_) => Platform.isAndroid ? publishHomePreview : null);

/// Disk and widget errors are distinct. Only a disk error risks losing edits.
enum SaveState {
  /// All changes are on disk.
  saved,

  /// Waiting for an idle period or for a write to complete.
  pending,

  /// The latest revision still needs to be saved locally.
  failed,

  /// The note is safe but the home screen may show an older preview.
  previewFailed,
}

/// Each revision and its status form a single immutable Riverpod value.
typedef NoteState = ({Note note, SaveState status});

/// One session per app. An unreadable file requires an explicit retry.
final noteProvider = AsyncNotifierProvider<NoteController, NoteState>(
  NoteController.new,
  retry: (_, _) => null,
);

/// Coalesces rapid edits and serializes disk writes and widget publications.
class NoteController extends AsyncNotifier<NoteState> {
  /// Pending debounce callback for the most recent content change.
  Timer? _timer;

  /// Tail of the serial queue shared by saves and preview retries.
  Future<void> _queue = Future<void>.value();

  /// Last revision read from or successfully written to disk.
  late Note _saved;

  /// Last preview accepted by the launcher, cleared on publication failure.
  Note? _published;

  /// Loads the durable copy and repairs any stale launcher preview.
  @override
  Future<NoteState> build() async {
    ref.onDispose(() => _timer?.cancel());
    final NoteStore store = ref.watch(noteStoreProvider);
    final Future<void> Function(Note)? publish = ref.watch(homePreviewProvider);
    _saved = await store.read();
    // Recover if the last process stopped between writing and publishing.
    final SaveState status = await _publish(_saved, publish);
    return (note: _saved, status: status);
  }

  /// Replace the current value without touching the live editor or its cursor.
  void edit(Note note) {
    if (state.requireValue.note == note) {
      return;
    }
    state = AsyncData((note: note, status: SaveState.pending));
    _timer?.cancel();
    _timer = Timer(AppConstants.autosaveDelay, flush);
  }

  /// Bypass the debounce on backgrounding, closing or an explicit retry.
  Future<void> flush() {
    _timer?.cancel();
    final Note snapshot = state.requireValue.note;
    final NoteStore store = ref.read(noteStoreProvider);
    final Future<void> Function(Note)? publish = ref.read(homePreviewProvider);
    return _queue = _queue.then((_) async {
      final SaveState status;
      try {
        if (snapshot != _saved) {
          await store.write(snapshot);
          _saved = snapshot;
        }
        status = await _publish(snapshot, publish);
      } catch (error) {
        debugPrint('${AppConstants.name} save: ${error.runtimeType}');
        _mark(snapshot, SaveState.failed);
        return;
      }
      _mark(snapshot, status);
    });
  }

  /// Reports completion only if the editor still holds this revision.
  void _mark(Note snapshot, SaveState status) {
    if (ref.mounted && identical(state.value?.note, snapshot)) {
      state = AsyncData((note: snapshot, status: status));
    }
  }

  /// Updates a changed preview without turning a launcher error into a disk error.
  Future<SaveState> _publish(Note snapshot, Future<void> Function(Note)? publish) async {
    if (publish != null && snapshot != _published) {
      try {
        await publish(snapshot);
        _published = snapshot;
      } catch (error) {
        _published = null;
        debugPrint('${AppConstants.name} widget: ${error.runtimeType}');
        return SaveState.previewFailed;
      }
    }
    return SaveState.saved;
  }
}
