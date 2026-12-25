import 'dart:ui' show AppExitResponse;

import 'package:fleather/fleather.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/about/app_info.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/main.dart';
import 'package:thinkdumb/note/note.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/note/note_store.dart';

/// In-memory storage with controllable failures for each test.
class _Store extends NoteStore {
  /// Snapshots that reached storage in submission order.
  final writes = <Note>[];

  /// Simulates an unreadable note at startup.
  bool failRead = false;

  /// Simulates a failure to persist the current draft.
  bool failWrite = false;

  /// Restores the latest saved snapshot unless reading fails.
  @override
  Future<Note> read() async {
    if (failRead) {
      throw const FormatException();
    }
    return writes.lastOrNull ?? Note.empty();
  }

  /// Simulates write failure before accepting a new snapshot.
  @override
  Future<void> write(Note snapshot) async {
    if (failWrite) {
      throw StateError('Storage unavailable');
    }
    writes.add(snapshot);
  }
}

/// Opens the French editor with predictable storage.
Future<void> _open(WidgetTester tester, _Store store, {List<Override> overrides = const []}) async {
  LocaleSettings.setLocaleSync(AppLocale.fr);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        noteStoreProvider.overrideWithValue(store),
        homePreviewProvider.overrideWithValue(null),
        ...overrides,
      ],
      child: TranslationProvider(child: const ThinkDumbApp()),
    ),
  );
  await tester.pumpAndSettle();
}

/// Locates a ForUI button by its accessible name.
Finder _tool(String label) => find.byWidgetPredicate((widget) => widget is FButton && widget.semanticsLabel == label);

/// Returns the live controller to inspect or simulate an edit.
FleatherController _controller(WidgetTester tester) => tester.widget<FleatherEditor>(find.byType(FleatherEditor)).controller;

/// Exercises the editor across input modes, lifecycle events and locales.
void main() {
  for (final TargetPlatform platform in [TargetPlatform.linux, TargetPlatform.windows, TargetPlatform.macOS]) {
    testWidgets('$platform focuses the editor and reflects accepted pin requests', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const channel = MethodChannel('fr.skyost.thinkdumb/window');
      final requests = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'keepAbove');
        requests.add(call.arguments as bool);
        if (requests.length == 2) {
          throw PlatformException(code: 'keepAbove');
        }
        return null;
      });

      await tester.binding.setSurfaceSize(const Size(320, 220));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _open(tester, _Store());
      expect(tester.widget<FleatherEditor>(find.byType(FleatherEditor)).autofocus, isTrue);
      await tester.tap(_tool('Garder au premier plan'));
      await tester.pumpAndSettle();
      await tester.tap(_tool('Désépingler la fenêtre'));
      await tester.pumpAndSettle();
      expect(_tool('Désépingler la fenêtre'), findsOneWidget);
      await tester.tap(_tool('Désépingler la fenêtre'));
      await tester.pumpAndSettle();
      expect(_tool('Garder au premier plan'), findsOneWidget);
      expect(requests, [true, false, false]);
    });
  }

  for (final TargetPlatform platform in [TargetPlatform.macOS, TargetPlatform.iOS, TargetPlatform.windows]) {
    testWidgets('$platform saves immediately with the platform keyboard shortcut', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final store = _Store();
      await _open(tester, store);
      if (platform == TargetPlatform.iOS) {
        expect(_tool('Garder au premier plan'), findsNothing);
        expect(tester.widget<FleatherEditor>(find.byType(FleatherEditor)).autofocus, isFalse);
        await tester.tap(find.byType(FleatherEditor));
        await tester.pump();
      }

      final FleatherController editor = _controller(tester);
      editor.replaceText(0, 0, 'Train', selection: const TextSelection.collapsed(offset: 5));
      await tester.pump();
      expect(store.writes, isEmpty);
      final LogicalKeyboardKey modifier = platform == TargetPlatform.windows ? LogicalKeyboardKey.controlLeft : LogicalKeyboardKey.metaLeft;
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump();
      expect(store.writes.single, Note.capture(editor.document));
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('typing is debounced, selection does not write, and the active draft survives a locale change', (tester) async {
    final store = _Store();
    await _open(tester, store);
    expect(find.text('Une idée à noter…'), findsOneWidget);
    final FleatherController controller = _controller(tester);
    controller.replaceText(0, 0, 'Un');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    controller.replaceText(2, 0, ' mot');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 499));
    expect(store.writes, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(store.writes.single, Note.capture(controller.document));
    controller.updateSelection(const TextSelection(baseOffset: 0, extentOffset: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(store.writes, hasLength(1));
    await tester.tap(_tool('Gras'));
    await tester.pump();
    expect(controller.getSelectionStyle().containsSame(ParchmentAttribute.bold), isTrue);
    LocaleSettings.setLocaleSync(AppLocale.en);
    await tester.pumpAndSettle();
    expect(_tool('Bold'), findsOneWidget);
    expect(identical(_controller(tester), controller), isTrue);
    expect(controller.document.toPlainText(), 'Un mot\n');
    await tester.pump(const Duration(seconds: 1));
    expect(store.writes.last.encode(), contains('"b":true'));
  });

  testWidgets('the ForUI toolbar supports rich text and Fleather checkboxes at 320 dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = _Store();
    await _open(tester, store);
    final FleatherController controller = _controller(tester);
    controller.replaceText(0, 0, 'Train', selection: const TextSelection(baseOffset: 0, extentOffset: 5));
    await tester.pump();
    for (final label in ['Gras', 'Italique', 'Barré', 'Surligner', 'Liste à puces', 'Cases à cocher']) {
      expect(_tool(label).hitTestable(), findsOneWidget);
      await tester.tap(_tool(label));
      await tester.pump();
      expect(tester.widget<FButton>(_tool(label)).selected, isTrue);
    }
    expect(_controller(tester).getSelectionStyle().containsSame(ParchmentAttribute.cl), isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(store.writes.single.encode(), contains('"block":"cl"'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('backgrounding saves immediately and retry keeps the original document', (tester) async {
    final store = _Store()..failWrite = true;
    await _open(tester, store);
    final FleatherController controller = _controller(tester);
    controller.replaceText(0, 0, 'Vite');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Note non enregistrée'), findsOneWidget);
    store.failWrite = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(store.writes.single, Note.capture(controller.document));
    expect(find.text('Enregistré'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('closing asks before discarding a note that cannot be saved', (tester) async {
    final store = _Store()..failWrite = true;
    await _open(tester, store);
    _controller(tester).replaceText(0, 0, 'Vite');
    await tester.pump();

    // A second click on the window's close button must not open another dialog.
    final List<Future<AppExitResponse>> kept = [tester.binding.handleRequestAppExit(), tester.binding.handleRequestAppExit()];
    await tester.pumpAndSettle();
    expect(find.byType(FDialog), findsOneWidget);
    await tester.tap(find.text('Revenir à la note'));
    await tester.pumpAndSettle();
    expect(await Future.wait(kept), everyElement(AppExitResponse.cancel));
    expect(_controller(tester).document.toPlainText(), 'Vite\n');

    final Future<AppExitResponse> discarded = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter quand même'));
    await tester.pumpAndSettle();
    expect(await discarded, AppExitResponse.exit);

    store.failWrite = false;
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
    expect(store.writes, hasLength(1));
  });

  testWidgets('load error cannot overwrite a note and retry reopens the editor', (tester) async {
    final store = _Store()..failRead = true;
    await _open(tester, store);
    expect(find.byType(FleatherEditor), findsNothing);
    expect(store.writes, isEmpty);
    store.failRead = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(FleatherEditor), findsOneWidget);
  });

  testWidgets('large text and a short keyboard viewport keep controls accessible', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.binding.setSurfaceSize(const Size(320, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, _Store());
    expect(find.text('Think Dumb'), findsOneWidget);
    expect(_tool('À propos de Think Dumb').hitTestable(), findsOneWidget);
    expect(find.byIcon(FLucideIcons.layoutGridPlus), findsNothing);
    expect(find.bySemanticsLabel('Gras'), findsOneWidget);
    final FleatherController controller = _controller(tester);
    await tester.binding.setSurfaceSize(const Size(620, 150));
    await tester.pump();
    expect(_tool('Cases à cocher').hitTestable(), findsOneWidget);
    expect(_controller(tester), same(controller));
    expect(tester.takeException(), isNull);
  });

  testWidgets('F6 reaches the toolbar, Ctrl+S bypasses debounce and undo restores the note', (tester) async {
    final store = _Store();
    await _open(tester, store);
    await tester.tap(find.byType(FleatherEditor));
    await tester.pump();
    final FleatherController controller = _controller(tester);
    controller.replaceText(0, 0, 'Train', selection: const TextSelection.collapsed(offset: 5));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(store.writes.single, Note.capture(controller.document));
    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(controller.getSelectionStyle().containsSame(ParchmentAttribute.bold), isTrue);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_tool('Annuler'));
    await tester.pump();
    expect(controller.document.toPlainText(), '\n');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('About, license navigation and Escape preserve the note and its selection', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = _Store();
    await _open(
      tester,
      store,
      overrides: [
        appVersionProvider.overrideWith((_) => '2.3.4+56'),
        licensesProvider.overrideWith(
          (_) => const [
            (package: 'thinkdumb', notices: ['GNU GENERAL PUBLIC LICENSE\nVersion 3, 29 June 2007']),
            (package: 'a_dependency', notices: ['First notice', 'Second notice']),
          ],
        ),
      ],
    );
    final FleatherController editor = _controller(tester);
    const selection = TextSelection(baseOffset: 0, extentOffset: 3);
    editor.replaceText(0, 0, 'Une idée', selection: selection);
    await tester.pump();
    expect(find.bySemanticsLabel('À propos de Think Dumb'), findsOneWidget);
    await tester.tap(_tool('À propos de Think Dumb'));
    await tester.pumpAndSettle();
    expect(find.text('Version 2.3.4+56'), findsOneWidget);
    expect(find.textContaining('sans collecte ni partage de données'), findsOneWidget);
    expect(find.textContaining('peut lire toute ta note'), findsOneWidget);
    expect(find.textContaining('Efface les données'), findsOneWidget);
    expect(find.textContaining('skyost.eu/#contact'), findsOneWidget);
    await tester.ensureVisible(find.text('Licences'));
    await tester.tap(find.text('Licences'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Retour'), findsNothing);
    expect(find.text('Licence de l’application'), findsOneWidget);
    expect(find.text('Composants tiers'), findsOneWidget);
    expect(find.text('a_dependency'), findsOneWidget);
    expect(find.text('2 mentions'), findsOneWidget);
    await tester.tap(find.text('Think Dumb').hitTestable());
    await tester.pumpAndSettle();
    expect(find.textContaining('GNU GENERAL PUBLIC LICENSE'), findsOneWidget);
    expect(find.textContaining('Version 3, 29 June 2007'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(find.text('a_dependency'));
    await tester.pumpAndSettle();
    expect(find.text('First notice'), findsOneWidget);
    expect(find.text('Second notice'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(FDialog), findsNothing);
    expect(_controller(tester), same(editor));
    expect(editor.document.toPlainText(), 'Une idée\n');
    expect(editor.selection, selection);
    await tester.pump(const Duration(seconds: 1));
    expect(store.writes, [Note.capture(editor.document)]);
  });

  testWidgets('About adapts to a small Linux window, large text and unavailable version metadata', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.binding.setSurfaceSize(const Size(320, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(
      tester,
      _Store(),
      overrides: [
        appVersionProvider.overrideWith((_) => throw const FormatException()),
      ],
    );
    LocaleSettings.setLocaleSync(AppLocale.en);
    await tester.pumpAndSettle();
    await tester.tap(_tool('About Think Dumb'));
    await tester.pumpAndSettle();
    expect(find.text('Version unavailable'), findsOneWidget);
    expect(find.textContaining('The app doesn’t collect or share your data.'), findsOneWidget);
    expect(find.textContaining('scroll through the entire note'), findsNothing);
    expect(find.textContaining('Android may'), findsNothing);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.binding.setSurfaceSize(const Size(320, 220));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(FDialog), findsNothing);
  });
}
