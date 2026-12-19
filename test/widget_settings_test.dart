import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/widget_paper.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/main.dart';
import 'package:thinkdumb/note/note_controller.dart';
import 'package:thinkdumb/platform/widget_settings.dart';
import 'package:thinkdumb/ui/widget_preview.dart';
import 'package:thinkdumb/ui/widget_settings_page.dart';

/// Channel owned by the launcher configuration activity.
const _channel = MethodChannel('fr.skyost.thinkdumb/widget');

/// Values supplied by Android when placing a new widget.
const Map<String, Object> _defaults = {'showTitle': true, 'size': 'normal', 'theme': 'system', 'opacity': 100, 'tint': 'natural'};

/// Finds a colour or toolbar action by the name announced to screen readers.
Finder _button(String name) => find.byWidgetPredicate((widget) => widget is FButton && widget.semanticsLabel == name);

/// Only the sample title responds to the switch. The page header stays visible.
Finder get _previewTitle => find.descendant(of: find.byType(WidgetPreview), matching: find.text('Think Dumb'));

/// Mounts a launcher session without sharing state with the note editor.
Future<void> _open(WidgetTester tester, ProviderContainer container) async {
  LocaleSettings.setLocaleSync(AppLocale.fr);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(child: const ThinkDumbApp(home: WidgetSettingsPage())),
    ),
  );
  await tester.pumpAndSettle();
}

/// Selects a setting even if small screens place it below the fold.
Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Exercises independent drafts, saving, retry and the localized configuration route.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TestDefaultBinaryMessenger messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<Object?> saves;
  late Map<String, Object> initial;
  late bool failLoad;
  late bool failSave;

  setUp(() {
    saves = [];
    initial = _defaults;
    failLoad = false;
    failSave = false;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'load') {
        if (failLoad) {
          throw PlatformException(code: 'load');
        }
        return initial;
      }
      expect(call.method, 'save');
      if (failSave) {
        throw PlatformException(code: 'save');
      }
      saves.add(call.arguments);
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  testWidgets('a failed load can be retried without overwriting existing options', (tester) async {
    final container = ProviderContainer.test();
    initial = {..._defaults, 'opacity': 63};
    failLoad = true;
    await _open(tester, container);
    expect(find.text('Impossible de charger les réglages du widget.'), findsOneWidget);
    expect(find.text('Enregistrer'), findsNothing);
    failLoad = false;
    await _tap(tester, find.text('Réessayer'));
    expect(find.text('63 %'), findsOneWidget);
    expect(saves, isEmpty);
    expect(container.read(noteProvider.exists), isFalse);
  });

  testWidgets('the preview changes locally and only Save commits the five options', (tester) async {
    final container = ProviderContainer.test();
    await _open(tester, container);
    expect(container.read(noteProvider.exists), isFalse);
    expect(_previewTitle, findsOneWidget);
    expect(find.text('Réglages du widget'), findsOneWidget);
    expect(find.text('100 %'), findsOneWidget);
    await _tap(tester, _button('Lavande'));
    expect(tester.widget<FButton>(_button('Lavande')).selected, isTrue);
    await _tap(tester, find.byType(FSwitch));
    await _tap(tester, find.text('Grande'));
    await _tap(tester, find.text('Sombre'));
    final Finder slider = find.byType(FSlider);
    await tester.ensureVisible(slider);
    await tester.tapAt(tester.getCenter(slider).translate(0, tester.getSize(slider).height / 4));
    await tester.pumpAndSettle();
    final WidgetDraft draft = container.read(widgetSettingsProvider).requireValue;
    expect(draft.opacity, inInclusiveRange(40, 60));
    expect(_previewTitle, findsNothing);
    expect(find.text('Think Dumb'), findsOneWidget);
    expect(draft.tint, WidgetPaper.lavender);
    expect(saves, isEmpty);
    await _tap(tester, find.text('Enregistrer'));
    expect(saves, [
      {'showTitle': false, 'size': 'large', 'opacity': draft.opacity, 'theme': 'dark', 'tint': 'lavender'},
    ]);
    expect(container.read(noteProvider.exists), isFalse);
  });

  testWidgets('reconfiguration restores a transparent widget and keeps the draft after an error', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    initial = {'showTitle': false, 'size': 'small', 'theme': 'light', 'opacity': 0, 'tint': 'mint'};
    final container = ProviderContainer.test();
    await _open(tester, container);
    expect(_previewTitle, findsNothing);
    expect(find.text('Menthe'), findsOneWidget);
    expect(tester.getCenter(_button('Menthe')).dy, tester.getCenter(_button('Papier')).dy);
    expect(tester.getCenter(find.text('Annuler')).dy, tester.getCenter(find.text('Enregistrer')).dy);
    expect(tester.getSize(find.text('Système')).height, tester.getSize(find.text('Clair')).height);
    expect(find.text('0 %'), findsOneWidget);
    await _tap(tester, find.text('Normale'));
    failSave = true;
    await _tap(tester, find.text('Enregistrer'));
    expect(find.text('Impossible d’enregistrer les réglages du widget.'), findsOneWidget);
    expect(saves, isEmpty);
    failSave = false;
    await _tap(tester, find.text('Enregistrer'));
    expect(saves, [
      {...initial, 'size': 'normal'},
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset only affects the draft and old widget settings use the original paper', (tester) async {
    initial = {'showTitle': false, 'size': 'large', 'theme': 'dark', 'opacity': 67};
    final container = ProviderContainer.test();
    await _open(tester, container);
    expect(container.read(widgetSettingsProvider).requireValue.tint, WidgetPaper.natural);
    await _tap(tester, _button('Ciel'));
    await _tap(tester, _button('Réinitialiser les réglages'));
    expect(container.read(widgetSettingsProvider).requireValue, WidgetSettings.defaults);
    expect(_previewTitle, findsOneWidget);
    expect(saves, isEmpty);
    await _tap(tester, find.text('Enregistrer'));
    expect(saves, [_defaults]);
  });

  testWidgets('system colours track the device and fixed paper stays put with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = ProviderContainer.test();
    await _open(tester, container);
    await _tap(tester, _button('Miel'));

    /// Checks the rendered background as well as the Riverpod selection.
    Finder paper(int argb) => find.descendant(
      of: find.byType(WidgetPreview),
      matching: find.byWidgetPredicate((widget) => widget is Container && widget.decoration is BoxDecoration && (widget.decoration! as BoxDecoration).color == Color(argb)),
    );

    expect(paper(WidgetPaper.honey.light), findsOneWidget);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(paper(WidgetPaper.honey.dark), findsOneWidget);
    await _tap(tester, find.text('Clair'));
    expect(paper(WidgetPaper.honey.light), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('each opaque paper has high contrast with its matching ink', () {
    for (final WidgetPaper paper in WidgetPaper.values) {
      expect((Color(paper.light).computeLuminance() + 0.05) / (AppColors.widgetInkLight.computeLuminance() + 0.05), greaterThanOrEqualTo(7));
      expect((AppColors.widgetInkDark.computeLuminance() + 0.05) / (Color(paper.dark).computeLuminance() + 0.05), greaterThanOrEqualTo(7));
    }
  });

  test('two widget instances never share an unsaved draft', () async {
    final first = ProviderContainer.test();
    final second = ProviderContainer.test();
    await first.read(widgetSettingsProvider.future);
    first.read(widgetSettingsProvider.notifier).edit(showTitle: false, opacity: 35, tint: WidgetPaper.rose);
    final WidgetDraft other = await second.read(widgetSettingsProvider.future);
    expect(other.showTitle, isTrue);
    expect(other.tint, WidgetPaper.natural);
    expect(other.opacity, WidgetSettings.fullOpacity);
    expect(saves, isEmpty);
  });
}
