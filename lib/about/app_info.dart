import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:thinkdumb/constants/app_constants.dart';

/// Reads the installed build, including any version overrides used by the build tool.
final appVersionProvider = FutureProvider<String>((_) async {
  final PackageInfo info = await PackageInfo.fromPlatform();
  if (info.version.isEmpty) {
    throw StateError('The installed app has no version metadata.');
  }
  return info.buildNumber.isEmpty ? info.version : '${info.version}+${info.buildNumber}';
}, retry: (_, _) => null);

/// All legal notices for one package, in registry order.
typedef PackageNotices = ({String package, List<String> notices});

/// Loads Flutter's bundled notices only while the license browser is open.
final FutureProvider<List<PackageNotices>> licensesProvider = FutureProvider.autoDispose<List<PackageNotices>>(
  (_) => collectLicenses(LicenseRegistry.licenses),
  retry: (_, _) => null,
);

/// Groups shared notices under every covered package, keeping the app's license first.
Future<List<PackageNotices>> collectLicenses(Stream<LicenseEntry> entries) async {
  final byPackage = <String, List<String>>{};
  await for (final entry in entries) {
    final String text = entry is LicenseEntryWithLineBreaks ? entry.text : entry.paragraphs.map((paragraph) => paragraph.text).join('\n\n');
    for (final String package in entry.packages.isEmpty ? const [''] : entry.packages) {
      (byPackage[package] ??= []).add(text);
    }
  }

  final List<String> names = byPackage.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  if (names.remove(AppConstants.packageName)) {
    names.insert(0, AppConstants.packageName);
  }
  return List.unmodifiable([
    for (final name in names) (package: name, notices: List<String>.unmodifiable(byPackage[name]!)),
  ]);
}
