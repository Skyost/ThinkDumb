import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fleather/fleather.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/main.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/note/note_store.dart';
import 'package:thinkdumb/platform/home_preview.dart';

/// Destination supplied by the CLI so ordinary tests cannot overwrite images.
const _output = String.fromEnvironment('SCREENSHOT_DIRECTORY');

/// Optional Slang language code. An empty value selects every locale.
const _language = String.fromEnvironment('SCREENSHOT_LOCALE');

/// Logical sizes of the app content, excluding OS decorations.
const Map<TargetPlatform, Size> _viewports = {
  TargetPlatform.android: Size(390, 740),
  TargetPlatform.linux: Size(440, 570),
};

/// Render at double resolution for high-density screens.
const double _scale = 2;

/// Identifies only the app surface, without test framework overlays.
const ValueKey<String> _surface = ValueKey('screenshot');

/// Provides sample content without consulting the application's data directory.
class _SampleStore extends NoteStore {
  /// One immutable sample shared by all layouts for this locale.
  final Note _sample;

  /// Keeps the sample in memory for the entire capture.
  const _SampleStore(this._sample);

  /// Returns a snapshot that the editor can safely copy.
  @override
  Future<Note> read() async => _sample;

  /// Fail the capture if an unexpected edit tries to persist data.
  @override
  Future<void> write(Note snapshot) => throw StateError('Screenshots must leave the sample unchanged.');
}

/// Builds a formatted document from the same itinerary in each language.
Note _sampleNote(AppLocale locale) {
  final file = File('tool/screenshots/notes/${locale.languageCode}.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final List<String> tasks = (data['tasks'] as List).cast<String>();
  final List<String> sights = (data['sights'] as List).cast<String>();
  final delta = Delta()
    ..insert(data['title'] as String, {'b': true})
    ..insert('\n')
    ..insert(data['meeting'] as String, {'bg': AppColors.highlight.toARGB32()})
    ..insert('\n\n');
  for (final (index, task) in tasks.indexed) {
    delta
      ..insert(task)
      ..insert('\n', {'block': 'cl', if (index == 0) 'checked': true});
  }
  delta
    ..insert('\n')
    ..insert(data['places'] as String, {'b': true})
    ..insert('\n');
  for (final place in sights) {
    delta
      ..insert(place)
      ..insert('\n', {'block': 'ul'});
  }
  delta
    ..insert('\n')
    ..insert(data['return'] as String, {'i': true})
    ..insert('\n');
  return Note.decode(jsonEncode(delta));
}

/// Loads the bundled text and icon fonts in place of the test font.
Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final Map<String, dynamic> family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final Map<String, dynamic> font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Rasterises one settled frame and releases native pixels before the next test.
Future<void> _save(RenderRepaintBoundary surface, File output) async {
  final ui.Image image = await surface.toImage(pixelRatio: _scale);
  try {
    final ByteData? bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) {
      throw StateError('Could not encode ${output.path}.');
    }
    await output.parent.create(recursive: true);
    await output.writeAsBytes(Uint8List.sublistView(bytes));
  } finally {
    image.dispose();
  }
}

/// Captures the production app with platform services replaced by local fixtures.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (_output.isEmpty) {
    throw StateError('Run dart run tool/screenshots.dart from the project root.');
  }
  setUpAll(_loadFonts);
  for (final AppLocale locale in AppLocale.values) {
    if (_language.isNotEmpty && _language != locale.languageCode) {
      continue;
    }
    final store = _SampleStore(_sampleNote(locale));
    for (final MapEntry(key: platform, value: size) in _viewports.entries) {
      for (final Brightness brightness in Brightness.values) {
        final name = '${locale.languageCode}/${platform.name}-${brightness.name}.png';
        testWidgets(name, (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          tester.view.devicePixelRatio = _scale;
          tester.view.physicalSize = size * _scale;
          addTearDown(() {
            debugDefaultTargetPlatformOverride = null;
            tester.platformDispatcher.clearPlatformBrightnessTestValue();
            tester.view.reset();
          });

          LocaleSettings.setLocaleSync(locale);
          await tester.pumpWidget(
            RepaintBoundary(
              key: _surface,
              child: ProviderScope(
                overrides: [
                  noteStoreProvider.overrideWithValue(store),
                  homePreviewProvider.overrideWithValue(null),
                  canPinWidgetProvider.overrideWith((_) => true),
                ],
                child: TranslationProvider(child: const ThinkDumbApp()),
              ),
            ),
          );
          await tester.pumpAndSettle();
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          expect(find.byType(FleatherEditor), findsOneWidget);
          expect(find.text(locale.translations.storage.saved), findsOneWidget);
          final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_surface));
          await tester.runAsync(() => _save(boundary, File('$_output/$name')));
        });
      }
    }
  }
}
