import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:thinkdumb/note/note.dart';

/// The one durable, local copy of the note. Widget previews are disposable.
class NoteStore {
  /// Resolved on demand so the user can retry a failed lookup.
  final Future<Directory> Function() directory;

  /// Uses the app's private support directory unless a directory is supplied.
  const NoteStore({this.directory = getApplicationSupportDirectory});

  /// Resolves the canonical file next to the temporary save file.
  Future<File> _file() async => File.fromUri((await directory()).uri.resolve('note.json'));

  /// Only a missing file is a new note. Never replace unreadable data with an
  /// empty editor that could subsequently autosave over it.
  Future<Note> read() async {
    final File file = await _file();
    final String contents;
    try {
      contents = await file.readAsString();
    } on PathNotFoundException {
      return Note.empty();
    }

    return Note.decode(contents);
  }

  /// Replace the previous file only after flushing a complete Delta to disk.
  /// Keep the staging file on the same filesystem as the saved note.
  Future<void> write(Note snapshot) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    final staging = File('${file.path}.tmp');
    await staging.writeAsString(snapshot.encode(), flush: true);
    await staging.rename(file.path);
  }
}
