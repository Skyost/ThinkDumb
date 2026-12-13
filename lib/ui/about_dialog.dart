import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/about/app_info.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/ui/licenses_page.dart';
import 'package:thinkdumb/ui/note_logo.dart';

/// A compact summary that stays usable with a large text scale or a small window.
class _AboutContent extends ConsumerWidget {
  /// Creates the body independently of the editor and its mutable document.
  const _AboutContent();

  /// Keeps the privacy notice and licenses available even if version lookup fails.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Translations$about$en strings = context.t.about;
    final FThemeData theme = context.theme;
    final FDialogStyle style = theme.dialogStyle;
    final AsyncValue<String> version = ref.watch(appVersionProvider);
    return SingleChildScrollView(
      padding: AppSpacing.dialogPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.dialogSection,
        children: [
          Row(
            spacing: AppSpacing.logoGap,
            children: [
              const NoteLogo(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.name, style: style.titleTextStyle),
                    version.when(
                      data: (number) => Text(strings.version(number: number), style: style.bodyTextStyle),
                      loading: () => const FCircularProgress(),
                      error: (_, _) => Text(strings.versionUnavailable, style: style.bodyTextStyle),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.dialogGap,
            children: [
              Row(
                spacing: AppSpacing.dialogGap,
                children: [
                  const Icon(FLucideIcons.shieldCheck, size: AppDimensions.privacyIcon),
                  Expanded(
                    child: Text(strings.privacy, style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              Text(strings.storage, style: theme.typography.body.sm),
              if (defaultTargetPlatform == TargetPlatform.android) ...[
                Text(strings.widget, style: theme.typography.body.sm),
                Text(strings.androidStorage, style: theme.typography.body.sm),
                Text(strings.contact, style: theme.typography.body.sm),
              ],
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.dialogGap,
              runSpacing: AppSpacing.dialogGap,
              children: [
                FButton(
                  mainAxisSize: MainAxisSize.min,
                  variant: .outline,
                  prefix: const Icon(FLucideIcons.scrollText),
                  onPress: () => showAppLicenses(context),
                  child: Flexible(child: Text(strings.licenses)),
                ),
                FButton(
                  autofocus: true,
                  mainAxisSize: MainAxisSize.min,
                  onPress: () => Navigator.pop(context),
                  child: Flexible(child: Text(strings.close)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the localized About dialog over the current editing session.
Future<void> showAppAbout(BuildContext context) => showFDialog<void>(
  context: context,
  useSafeArea: true,
  builder: (context, _, animation) => FDialog(
    animation: animation,
    semanticsLabel: context.t.about.title(app: AppConstants.name),
    constraints: AppDimensions.aboutConstraints,
    style: const .delta(insetPadding: .value(AppSpacing.dialogMargin)),
    builder: (_, _) => const _AboutContent(),
  ),
);
