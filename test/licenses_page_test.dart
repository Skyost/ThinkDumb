import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/about/app_info.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/main.dart';
import 'package:thinkdumb/ui/licenses_page.dart';

/// Opens the license browser with a controlled registry and the real app theme.
Future<void> _open(WidgetTester tester, FutureOr<List<PackageNotices>> Function() load) async {
  LocaleSettings.setLocaleSync(AppLocale.en);
  const home = SizedBox.expand();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [licensesProvider.overrideWith((_) => load())],
      child: TranslationProvider(child: const ThinkDumbApp(home: home)),
    ),
  );
  unawaited(showAppLicenses(tester.element(find.byWidget(home))));
  await tester.pumpAndSettle();
}

/// Covers narrow layouts and recovery independently of the editor.
void main() {
  testWidgets('a long package name leaves the back button and notices accessible at large text sizes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const name = 'a_dependency_with_a_very_long_package_name';
    await _open(
      tester,
      () => const [
        (package: name, notices: ['First line\ncontinues here.\n\nLast paragraph.', 'Second notice']),
      ],
    );
    expect(find.text('Third-party components'), findsOneWidget);
    expect(find.text('Application license'), findsNothing);
    await tester.ensureVisible(find.text(name));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
    expect(find.text('First line continues here.'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Second notice'), find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(find.text('Second notice').hitTestable(), findsOneWidget);
    await tester.tap(find.byWidgetPredicate((widget) => widget is FButton && widget.semanticsLabel == 'Back').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(name).hitTestable(), findsOneWidget);
  });

  testWidgets('retry loads notices with no package attribution', (tester) async {
    int attempts = 0;
    await _open(tester, () {
      if (++attempts == 1) {
        throw const FormatException();
      }
      return const [
        (package: '', notices: ['Anonymous notice']),
      ];
    });
    expect(find.text('Couldn’t load the licenses.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Other notices'), findsOneWidget);
    expect(attempts, 2);
  });
}
