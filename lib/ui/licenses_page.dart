import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute, SelectionArea;
import 'package:thinkdumb/about/app_info.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/i18n/translations.g.dart';

/// Uses the same back navigation for the package index and individual notices.
class _LicensesPage extends ConsumerWidget {
  /// Null on the index, otherwise the package being read.
  final PackageNotices? package;

  /// Creates the index or a read-only display of [package].
  const _LicensesPage({this.package});

  /// Uses the product name for the application and preserves dependency names.
  String _name(BuildContext context, PackageNotices entry) => switch (entry.package) {
    AppConstants.packageName => AppConstants.name,
    '' => context.t.about.otherNotices,
    _ => entry.package,
  };

  /// Shows the app license before third-party packages, loading rows on demand.
  Widget _index(BuildContext context, WidgetRef ref) => ref
      .watch(licensesProvider)
      .when(
        loading: () => Center(child: FCircularProgress(semanticsLabel: context.t.about.licenses)),
        error: (_, _) => Center(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.recoveryGap,
              children: [
                Text(context.t.about.licenseError),
                FButton(
                  onPress: () => ref.invalidate(licensesProvider),
                  child: Text(context.t.storage.retry),
                ),
              ],
            ),
          ),
        ),
        data: (packages) => FTileGroup.builder(
          count: packages.length,
          tileBuilder: (context, index) {
            final PackageNotices entry = packages[index];
            return FTile(
              title: Text(_name(context, entry)),
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _LicensesPage(package: entry))),
            );
          },
        ),
      );

  /// Leaves room for long notices and allows desktop users to copy their text.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String title = package == null ? context.t.about.licenses : _name(context, package!);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.pop(context),
      },
      child: FScaffold(
        childPad: false,
        header: FHeader.nested(
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          prefixes: [
            FHeaderAction.back(
              autofocus: true,
              semanticsLabel: context.t.about.back,
              onPress: () => Navigator.pop(context),
            ),
          ],
        ),
        child: Padding(
          padding: AppSpacing.licenses,
          child: package == null
              ? _index(context, ref)
              : SelectionArea(
                  child: ListView.separated(
                    itemCount: package!.notices.length,
                    itemBuilder: (context, index) => Text(package!.notices[index], style: context.theme.typography.body.sm),
                    separatorBuilder: (_, _) => const FDivider(),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Opens the bundled licenses above the About dialog, preserving the editor below.
Future<void> showAppLicenses(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const _LicensesPage()));
