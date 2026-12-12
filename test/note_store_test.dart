import 'dart:io';

import 'package:fleather/fleather.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_store.dart';

/// Exercises disk recovery, atomic replacement and bounded previews.
void main() {
  late Directory directory;
  late NoteStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('thinkdumb-');
    store = NoteStore(directory: () async => directory);
  });

  tearDown(() => directory.delete(recursive: true));

  test('a new note does not create an empty file', () async {
    expect(await store.read(), Note.empty());
    expect(directory.listSync(), isEmpty);
  });

  test('disk round trip retains styles and checks without aliasing the editor', () async {
    final document = ParchmentDocument()
      ..insert(0, 'Été 🎵\nBillets')
      ..format(0, 3, ParchmentAttribute.bold)
      ..format(7, 7, ParchmentAttribute.cl)
      ..format(7, 7, ParchmentAttribute.checked);
    addTearDown(document.close);
    final note = Note.capture(document);
    final String encoded = note.encode();
    expect(encoded, contains('"checked":true'));
    expect(encoded, contains('"b":true'));
    document.insert(0, '!');
    expect(note.encode(), encoded);
    await store.write(note);
    final Note loaded = await store.read();
    expect(loaded, note);
    final ParchmentDocument copy = loaded.createDocument()..insert(0, 'changed');
    addTearDown(copy.close);
    expect(loaded.encode(), encoded);
    await store.write(Note.empty());
    expect(await store.read(), Note.empty());
    expect(directory.listSync().single.path, endsWith('/note.json'));
  });

  test('a malformed or incomplete file is never silently replaced', () async {
    final file = File.fromUri(directory.uri.resolve('note.json'));
    for (final contents in ['{', '[]', r'[{"insert":"oops"}]']) {
      await file.writeAsString(contents);
      await expectLater(store.read(), throwsFormatException);
      expect(await file.readAsString(), contents);
    }
  });

  test('an unsuccessful write preserves the previous file', () async {
    await store.write(Note.empty());
    await Directory.fromUri(directory.uri.resolve('note.json.tmp')).create();
    final note = Note.decode(r'[{"insert":"new\n"}]');
    await expectLater(store.write(note), throwsA(isA<FileSystemException>()));
    expect(await store.read(), Note.empty());
  });

  test('the widget preview is bounded independently of the note', () {
    final note = Note.decode(r'[{"insert":"Title","attributes":{"b":true}},{"insert":"\nBody\n"}]');
    expect(note.encode(limit: 5), '[{"insert":"Title","attributes":{"b":true}}]');
    expect(note.encode(), contains('Body'));
  });
}
