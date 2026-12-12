import 'dart:convert';

import 'package:fleather/fleather.dart';
import 'package:flutter/foundation.dart';

/// Immutable value exchanged between Riverpod, disk and the home widget.
///
/// The private Delta is a detached copy. Only hand out fresh documents since
/// Fleather changes them in place. Serialize at save time, not on each key.
@immutable
final class Note {
  /// Detached operations, never exposed to a mutable editor.
  final Delta _content;

  /// Captures the current content independently of selection and undo history.
  Note.capture(ParchmentDocument document) : _content = document.toDelta();

  /// Parchment documents always end in a newline, including an empty one.
  Note.empty() : _content = Delta()..insert('\n');

  /// Validates the complete file before offering it to the editor.
  factory Note.decode(String json) {
    final Object? data = jsonDecode(json);
    if (data is List && data.isNotEmpty) {
      // Parchment itself checks the trailing newline only in debug mode.
      if (data.last case {'insert': final String text} when text.endsWith('\n')) {
        final document = ParchmentDocument.fromJson(data);
        final note = Note.capture(document);
        document.close();
        return note;
      }
    }
    throw const FormatException('Invalid note document.');
  }

  /// Creates a mutable working copy owned and disposed by the editor.
  ParchmentDocument createDocument() => ParchmentDocument.fromDelta(Delta.from(_content));

  /// Encodes all formatting, optionally bounding the preview for Android.
  String encode({int? limit}) => jsonEncode(limit == null ? _content : _content.slice(0, limit));

  /// Compares the stored text and attributes independently of selection.
  @override
  bool operator ==(Object other) => other is Note && _content == other._content;

  /// Uses the same operations as the content comparison.
  @override
  int get hashCode => _content.hashCode;
}
