import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/note/note_store.dart';

/// In-memory storage with controllable failures for each test.
class _Store extends NoteStore {
  /// Snapshots that reached storage in submission order.
  final writes = <Note>[];

  /// Optional gate for simulating a slow disk write.
  Completer<void>? barrier;

  /// Rejects disk writes until the test simulates recovery.
  bool fail = false;

  /// Starts every controller session with an empty document.
  @override
  Future<Note> read() async => Note.empty();

  /// Simulates write failure before accepting a new snapshot.
  @override
  Future<void> write(Note snapshot) async {
    if (fail) {
      throw StateError('Disk unavailable');
    }
    writes.add(snapshot);
    await barrier?.future;
  }
}

/// Exercises queued saves and independent retries for disk and launcher.
void main() {
  final first = Note.decode(r'[{"insert":"one\n"}]');
  final second = Note.decode(r'[{"insert":"two\n"}]');
  late _Store store;
  late ProviderContainer container;
  late NoteController controller;
  late List<Note> previews;
  late bool previewFails;

  setUp(() async {
    store = _Store();
    previews = [];
    previewFails = false;
    container = ProviderContainer.test(
      overrides: [
        noteStoreProvider.overrideWithValue(store),
        homePreviewProvider.overrideWithValue(() async {
          if (previewFails) {
            throw StateError('Widget unavailable');
          }
          previews.add(store.writes.lastOrNull ?? Note.empty());
        }),
      ],
    );
    await container.read(noteProvider.future);
    controller = container.read(noteProvider.notifier);
  });

  test('overlapping flushes cannot publish a stale revision or overtake disk writes', () async {
    final wait = Completer<void>();
    store.barrier = wait;
    controller.edit(first);
    final Future<void> saving = controller.flush();
    await Future<void>.delayed(Duration.zero);
    controller.edit(second);
    final Future<void> latest = controller.flush();
    expect(store.writes, [first]);
    expect(previews, [Note.empty()]);
    wait.complete();
    await saving;
    expect(container.read(noteProvider).requireValue, (note: second, status: SaveState.pending));
    await latest;
    expect(store.writes, [first, second]);
    expect(previews, [Note.empty(), first, second]);
    expect(container.read(noteProvider).requireValue.status, SaveState.saved);
  });

  test('disk failure keeps the draft and blocks preview until retry', () async {
    store.fail = true;
    controller.edit(first);
    await controller.flush();
    expect(container.read(noteProvider).requireValue, (note: first, status: SaveState.failed));
    expect(previews, [Note.empty()]);
    store.fail = false;
    await controller.flush();
    await controller.flush();
    expect(store.writes, [first]);
    expect(previews, [Note.empty(), first]);
    expect(container.read(noteProvider).requireValue.status, SaveState.saved);
  });

  test('preview errors can be retried without another disk write', () async {
    previewFails = true;
    controller.edit(first);
    await controller.flush();
    expect(container.read(noteProvider).requireValue.status, SaveState.previewFailed);
    previewFails = false;
    await controller.flush();
    expect(store.writes, [first]);
    expect(previews, [Note.empty(), first]);
    expect(container.read(noteProvider).requireValue.status, SaveState.saved);
  });
}
