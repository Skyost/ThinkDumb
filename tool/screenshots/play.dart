import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fleather/fleather.dart';
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/note/note.dart';

/// Stable prefixes determine the order in the Play listing.
enum PlayScene { note, widget, list, format }

/// Localized text and samples live alongside the README examples.
class PlayArtwork {
  /// Parent of all locales and preview sheets.
  final String root;

  /// Locale used in Play's metadata directory.
  final String language;

  /// Directory containing this language's feature graphic, icon and phone gallery.
  String get images => '$root/$language/images';

  /// Hand-picked example notes and captions, separate from app translations.
  final Map<String, dynamic> _copy;

  /// Pixel capture of the actual Android launcher and native widget.
  final File _widget;

  /// Maps the supported Slang languages to Play listing locales.
  PlayArtwork(this.root, AppLocale locale)
    : language = switch (locale) {
        AppLocale.fr => 'fr-FR',
        AppLocale.en => 'en-US',
      },
      _copy = jsonDecode(File('tool/screenshots/notes/play-${locale.languageCode}.json').readAsStringSync()) as Map<String, dynamic>,
      _widget = File('tool/screenshots/widget/${locale.languageCode}.png');

  /// A shopping list in the dark theme and a rescheduled outdoor movie.
  Note example(PlayScene scene, Note trip) {
    if (scene == PlayScene.note) {
      return trip;
    }
    final delta = Delta();
    if (scene == PlayScene.list) {
      final data = _copy['shopping'] as Map<String, dynamic>;
      delta.insert(data['title'] as String, {'b': true});
      for (final List<dynamic> section in (data['sections'] as List).cast<List>()) {
        delta
          ..insert('\n\n')
          ..insert(section.first as String, {'i': true})
          ..insert('\n');
        for (final (index, item) in section.skip(1).indexed) {
          delta
            ..insert(item as String)
            ..insert('\n', {'block': 'cl', if (index == 0) 'checked': true});
        }
      }
      delta
        ..insert('\n')
        ..insert(data['reminder'] as String, {'bg': AppColors.highlight.toARGB32()})
        ..insert('\n');
    } else if (scene == PlayScene.format) {
      final data = _copy['plans'] as Map<String, dynamic>;
      delta
        ..insert(data['title'] as String, {'b': true})
        ..insert('\n\n')
        ..insert(data['old'] as String, {'s': true})
        ..insert('\n')
        ..insert(data['new'] as String, {'bg': AppColors.highlight.toARGB32()})
        ..insert('\n')
        ..insert(data['place'] as String, {'i': true})
        ..insert('\n\n')
        ..insert(data['bring'] as String, {'b': true})
        ..insert('\n');
      for (final String item in (data['items'] as List).cast<String>()) {
        delta
          ..insert(item)
          ..insert('\n', {'block': 'ul'});
      }
      delta
        ..insert('\n')
        ..insert(data['reminder'] as String)
        ..insert('\n');
    } else {
      throw ArgumentError('The widget uses a native capture.');
    }
    return Note.decode(jsonEncode(delta));
  }

  /// Uses the app's folded note symbol on a full-bleed square for Play masking.
  Future<void> branding() async {
    await _png(File('$images/icon.png'), 512, 512, (canvas) {
      canvas.drawColor(AppColors.accent, BlendMode.src);
      canvas.scale(512 / 48);
      _symbol(canvas);
    }, alpha: true);
    await _png(File('$images/featureGraphic.png'), 1024, 500, (canvas) {
      _paper(canvas, AppColors.accent, 1024, 500);
      canvas
        ..save()
        ..translate(138, 150)
        ..rotate(-.11);
      final card = RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 206, 206), const Radius.circular(38));
      canvas
        ..drawRRect(card.shift(const Offset(6, 12)), Paint()..color = const Color(0x24392905))
        ..drawRRect(card, Paint()..color = AppColors.paperLight)
        ..scale(206 / 48);
      _symbol(canvas);
      canvas.restore();
      _line(canvas, AppConstants.name, center: const Offset(642, 215), size: 88, width: 540, bold: true);
      _line(canvas, _copy['tagline'] as String, center: const Offset(642, 305), size: 27, width: 498);
    });
  }

  /// Reuses a real launcher capture. A Flutter test cannot host Android RemoteViews.
  Future<void> widget() async {
    final ui.Codec codec = await ui.instantiateImageCodec(await _widget.readAsBytes());
    try {
      final ui.FrameInfo frame = await codec.getNextFrame();
      await screenshot(PlayScene.widget, frame.image);
    } finally {
      codec.dispose();
    }
  }

  /// Composes a full, uncropped 9:16 screen below localized copy. Takes ownership of [screen].
  Future<void> screenshot(PlayScene scene, ui.Image screen) async {
    try {
      if (screen.width != 1080 || screen.height != 1920) {
        throw FormatException('Expected a 1080 × 1920 capture for ${scene.name}.');
      }
      final captions = _copy['captions'] as Map<String, dynamic>;
      final List<String> lines = (captions[scene.name] as List).cast<String>();
      await _png(_phoneFile(scene), 1080, 1920, (canvas) {
        final Color paper = switch (scene) {
          PlayScene.note => AppColors.accent,
          PlayScene.widget => const Color(0xFFDEDBFF),
          PlayScene.list => const Color(0xFFBCEBD8),
          PlayScene.format => const Color(0xFFFFCFAD),
        };
        _paper(canvas, paper, 1080, 1920);
        _line(canvas, lines[0], center: const Offset(540, 139), size: 90, width: 945, bold: true);
        _line(canvas, lines[1], center: const Offset(540, 235), size: 42, width: 950);

        const bounds = Rect.fromLTWH(108, 331, 864, 1536);
        final window = RRect.fromRectAndRadius(bounds, const Radius.circular(57));
        final ui.RRect frame = window.inflate(15);
        canvas
          ..drawShadow(Path()..addRRect(frame), const Color(0x80362C1F), 25, false)
          ..drawRRect(frame, Paint()..color = const Color(0xFF252422))
          ..save()
          ..clipRRect(window)
          ..drawImageRect(screen, const Rect.fromLTWH(0, 0, 1080, 1920), bounds, Paint()..filterQuality = FilterQuality.medium)
          ..restore();
      });
    } finally {
      screen.dispose();
    }
  }

  /// Keep the contact sheet outside the upload folders.
  Future<void> preview() async {
    final screens = <ui.Image>[];
    try {
      for (final PlayScene scene in PlayScene.values) {
        final ui.Codec codec = await ui.instantiateImageCodec(await _phoneFile(scene).readAsBytes());
        try {
          screens.add((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
      await _png(File('$root/preview-$language.png'), screens.length * 372 + 12, 664, (canvas) {
        canvas.drawColor(AppColors.paperLight, BlendMode.src);
        final paint = Paint()..filterQuality = FilterQuality.medium;
        for (final (index, screen) in screens.indexed) {
          canvas.drawImageRect(screen, const Rect.fromLTWH(0, 0, 1080, 1920), Rect.fromLTWH(12 + index * 372.0, 12, 360, 640), paint);
        }
      });
    } finally {
      for (final screen in screens) {
        screen.dispose();
      }
    }
  }

  /// Prefixes sort the screenshots in listing order.
  File _phoneFile(PlayScene scene) => File('$images/phoneScreenshots/0${scene.index + 1}-${scene.name}.png');
}

/// The same 48-unit mark as the launcher vector in ic_note_symbol.xml.
void _symbol(Canvas canvas) {
  final path = Path()
    ..moveTo(15, 10.5)
    ..lineTo(33, 10.5)
    ..quadraticBezierTo(37.5, 10.5, 37.5, 15)
    ..lineTo(37.5, 27)
    ..lineTo(27, 37.5)
    ..lineTo(15, 37.5)
    ..quadraticBezierTo(10.5, 37.5, 10.5, 33)
    ..lineTo(10.5, 15)
    ..quadraticBezierTo(10.5, 10.5, 15, 10.5)
    ..close()
    ..moveTo(27, 37.5)
    ..lineTo(27, 31)
    ..quadraticBezierTo(27, 27, 31, 27)
    ..lineTo(37.5, 27);
  canvas.drawPath(
    path,
    Paint()
      ..color = AppColors.ink
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// A faint dot grid around the screen, like the page of a notebook.
void _paper(Canvas canvas, Color color, double width, double height) {
  canvas.drawColor(color, BlendMode.src);
  final ink = Paint()..color = const Color(0x18392905);
  for (double y = 16; y < height; y += 36) {
    for (double x = 16; x < width; x += 36) {
      canvas.drawCircle(Offset(x, y), 2, ink);
    }
  }
}

/// Fit short captions without truncating translations or changing the font family.
void _line(Canvas canvas, String text, {required Offset center, required double size, required double width, bool bold = false}) {
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'packages/forui/Inter',
        fontSize: size,
        fontVariations: [ui.FontVariation('wght', bold ? 780 : 480)],
        color: AppColors.ink,
        letterSpacing: bold ? -size * .052 : -size * .018,
        height: 1.1,
      ),
    ),
  )..layout();
  try {
    final double scale = (width / painter.width).clamp(0, 1);
    if (scale < .85 || text.trim().isEmpty || painter.computeLineMetrics().length != 1) {
      throw FormatException('Please shorten or correct the caption “$text”.');
    }
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  } finally {
    painter.dispose();
  }
}

/// Export the icon as 32-bit RGBA and all remaining artwork as 24-bit RGB.
Future<void> _png(File file, int width, int height, void Function(Canvas) draw, {bool alpha = false}) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final ByteData? data = await image.toByteData();
    if (data == null) {
      throw StateError('Cannot read pixels for ${file.path}.');
    }
    final rgba = img.Image.fromBytes(width: width, height: height, bytes: data.buffer, bytesOffset: data.offsetInBytes, numChannels: 4);
    final Uint8List png = img.encodePng(alpha ? rgba : rgba.convert(numChannels: 3), filter: img.PngFilter.sub);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png);
  } finally {
    image.dispose();
  }
}
