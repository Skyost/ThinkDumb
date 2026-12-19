import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thinkdumb/i18n/translations.g.dart';

/// Checks Slang domain parity and Android resource generation.
void main() {
  test('each Slang domain has matching keys and non-empty strings', () {
    for (final domain in ['about', 'editor', 'homeWidget', 'storage', 'window']) {
      /// Reads the raw source so fallback translations cannot hide missing keys.
      Map<String, dynamic> read(String locale) => jsonDecode(File('lib/i18n/$locale/$domain.i18n.json').readAsStringSync()) as Map<String, dynamic>;
      final Iterable<String> keys = read('en').keys;
      for (final AppLocale locale in AppLocale.values) {
        final Map<String, dynamic> values = read(locale.languageCode);
        expect(values.keys, unorderedEquals(keys), reason: '$locale/$domain');
        expect(values.values, everyElement(isNotEmpty));
      }
    }
  });

  test('native Android strings come from the same Slang domain', () {
    for (final AppLocale locale in AppLocale.values) {
      final values = locale == AppLocale.en ? 'values' : 'values-${locale.languageCode}';
      final file = File('android/app/src/main/res/$values/widget_strings.xml');
      final String xml = file.readAsStringSync();
      final Translations$homeWidget$en strings = locale.buildSync().homeWidget;
      expect(xml, contains('name="widget_next">${strings.next}</string>'));
      expect(xml, contains('name="widget_previous">${strings.previous}</string>'));
      expect(xml, contains('name="widget_page">${strings.page(number: r'%1$d', total: r'%2$d')}</string>'));
      expect(xml, contains('name="widget_unavailable">${strings.unavailable}</string>'));
      expect(xml, contains('name="widget_empty">${strings.empty}</string>'));
      expect(xml, contains('name="widget_description">${strings.description}</string>'));
    }
  });
}
