import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:thinkdumb/about/app_info.dart';

/// Checks installed version metadata and the integrity of the license index.
void main() {
  test('the version follows installed build overrides and tolerates missing build numbers', () async {
    for (final build in ['78', '']) {
      PackageInfo.setMockInitialValues(
        appName: 'Think Dumb',
        packageName: 'fr.skyost.thinkdumb',
        version: '4.5.6',
        buildNumber: build,
        buildSignature: '',
      );
      final ProviderContainer container = ProviderContainer.test();
      expect(await container.read(appVersionProvider.future), build.isEmpty ? '4.5.6' : '4.5.6+78');
    }
  });

  test('the app comes first and all shared, additional and unlabelled notices survive', () async {
    final String license = await File('LICENSE').readAsString();
    final List<PackageNotices> packages = await collectLicenses(
      Stream.fromIterable([
        const LicenseEntryWithLineBreaks(['Zulu', 'alpha'], '  Keep indentation\n\nand line breaks'),
        LicenseEntryWithLineBreaks(const ['thinkdumb'], license),
        const LicenseEntryWithLineBreaks([], 'Unknown author'),
        const LicenseEntryWithLineBreaks(['alpha'], 'Another notice'),
      ]),
    );
    expect(packages.map((entry) => entry.package), ['thinkdumb', '', 'alpha', 'Zulu']);
    expect(packages.first.notices, [license]);
    expect(license, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(license, contains('Version 3, 29 June 2007'));
    expect(license, contains('END OF TERMS AND CONDITIONS'));
    expect(packages[1].notices, ['Unknown author']);
    expect(packages[2].notices, ['  Keep indentation\n\nand line breaks', 'Another notice']);
    expect(packages.last.notices.single, packages[2].notices.first);
    expect(packages.clear, throwsUnsupportedError);
    expect(packages.first.notices.clear, throwsUnsupportedError);
  });
}
