import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute, SelectionArea;
import 'package:thinkdumb/about/app_info.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/app_typography.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/ui/app_chrome.dart';
import 'package:thinkdumb/ui/recovery_view.dart';

/// Uses the same paper, header and navigation for the index and individual notices.
class _LicensesPage extends ConsumerWidget {
  /// Null on the index, otherwise the package being read.
  final PackageNotices? package;

  /// Creates the index or a read-only display of [package].
  const _LicensesPage({this.package});

  /// Limits the column width on desktop and keeps the back action accessible.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Translations$about$en strings = context.t.about;
    final PackageNotices? entry = package;

    /// Returns to the index or to the About dialog without touching the editor.
    void back() => Navigator.pop(context);

    final header = AppHeader(
      leading: AppTool(label: strings.back, icon: FLucideIcons.arrowLeft, onPress: back),
      title: Text(entry == null ? strings.licenses : _name(context, entry), maxLines: 2, overflow: TextOverflow.ellipsis),
      caption: entry == null ? null : Text(strings.licenses, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final Widget body = entry == null
        ? ref
              .watch(licensesProvider)
              .when(
                skipLoadingOnRefresh: false,
                loading: () => Center(child: FCircularProgress(semanticsLabel: strings.licenses)),
                error: (_, _) => RecoveryView(message: strings.licenseError, onRetry: () => ref.invalidate(licensesProvider)),
                data: (packages) => _LicenseIndex(packages: packages),
              )
        : SelectionArea(
            child: ListView.separated(
              padding: AppSpacing.licenses,
              itemCount: entry.notices.length,
              itemBuilder: (context, index) => _Notice(text: entry.notices[index]),
              separatorBuilder: (_, _) => const FDivider(),
            ),
          );

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): back},
      // Focus the route so Escape works without opening the back button's tooltip.
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: FScaffold(
          childPad: false,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: AppDimensions.licenseConstraints,
                child: LayoutBuilder(
                  builder: (context, bounds) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Long package names must leave room for the notice even at large text scales.
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: bounds.maxHeight / 2),
                        child: SingleChildScrollView(primary: false, child: header),
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Distinguishes the app's own license from bundled third-party notices.
class _LicenseIndex extends StatelessWidget {
  /// Registry entries, already sorted with the application first when present.
  final List<PackageNotices> packages;

  /// Uses the immutable index supplied by Riverpod.
  const _LicenseIndex({required this.packages});

  /// Scrolls both sections together and only builds visible dependency rows.
  @override
  Widget build(BuildContext context) {
    final Translations$about$en strings = context.t.about;
    final FThemeData theme = context.theme;
    final bool hasApp = packages.firstOrNull?.package == AppConstants.packageName;
    final int firstDependency = hasApp ? 1 : 0;
    final arrow = Icon(FLucideIcons.chevronRight, color: theme.colors.mutedForeground, size: AppDimensions.actionIcon);

    return ListView.builder(
      padding: AppSpacing.licenses,
      itemCount: packages.length,
      itemBuilder: (context, index) {
        final PackageNotices entry = packages[index];

        /// Keeps the index route and its scroll position below the selected notice.
        void open() => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _LicensesPage(package: entry)));

        if (entry.package == AppConstants.packageName) {
          return FTile(
            prefix: const Icon(FLucideIcons.scrollText, size: AppDimensions.logoIcon),
            title: Text(AppConstants.name, style: AppTypography.setting(theme)),
            subtitle: Text(strings.appLicense),
            suffix: arrow,
            onPress: open,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (index == firstDependency)
              Padding(
                padding: hasApp ? AppSpacing.licenseSection : EdgeInsets.zero,
                child: Row(
                  spacing: AppSpacing.licenseGap,
                  children: [
                    Expanded(child: Text(strings.thirdParty, style: AppTypography.setting(theme))),
                    Text('${packages.length - firstDependency}', style: AppTypography.readout(theme)),
                  ],
                ),
              )
            else
              FDivider(
                style: .delta(color: theme.colors.border, padding: const .value(EdgeInsets.zero)),
              ),
            FButton(
              variant: .ghost,
              style: const .delta(contentStyle: .delta(padding: .value(AppSpacing.licenseRow))),
              onPress: open,
              suffix: arrow,
              child: Expanded(
                child: OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  spacing: AppSpacing.licenseGap,
                  children: [
                    Text(_name(context, entry), style: theme.typography.body.sm),
                    if (entry.notices.length > 1) Text(strings.multipleNotices(count: entry.notices.length), style: AppTypography.caption(theme)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Reflows plain-text source lines only for display. The registry remains verbatim.
class _Notice extends StatelessWidget {
  /// Original notice, including hard line breaks and indentation.
  final String text;

  /// Creates a selectable reading surface for one notice.
  const _Notice({required this.text});

  /// Uses Flutter's license paragraph rules for headings and indented clauses.
  @override
  Widget build(BuildContext context) {
    final TextStyle body = AppTypography.license(context.theme);
    final Iterable<LicenseParagraph> paragraphs = LicenseEntryWithLineBreaks(const [], text).paragraphs;
    return Column(
      spacing: AppSpacing.licenseParagraph,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final LicenseParagraph paragraph in paragraphs)
          if (paragraph.indent == LicenseParagraph.centeredIndent)
            Text(
              paragraph.text,
              style: body.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            )
          else
            Padding(
              padding: EdgeInsetsDirectional.only(start: paragraph.indent.clamp(0, AppDimensions.licenseMaxIndent) * AppDimensions.licenseIndent),
              child: Text(paragraph.text, style: body),
            ),
      ],
    );
  }
}

/// Uses the product name for the application and preserves dependency names.
String _name(BuildContext context, PackageNotices entry) => switch (entry.package) {
  AppConstants.packageName => AppConstants.name,
  '' => context.t.about.otherNotices,
  _ => entry.package,
};

/// Opens the bundled licenses above the About dialog, preserving the editor below.
Future<void> showAppLicenses(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const _LicensesPage()));
