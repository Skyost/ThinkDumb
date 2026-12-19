import 'package:fleather/fleather.dart' show FleatherLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/ui/note_page.dart';
import 'package:thinkdumb/ui/widget_settings_page.dart';

/// Installs the ForUI theme, including the Material bridge used by Fleather.
class ThinkDumbApp extends StatelessWidget {
  /// The editor for normal launches, or the isolated launcher configuration page.
  final Widget home;

  /// Creates the application.
  const ThinkDumbApp({this.home = const NotePage(), super.key});

  /// Selects the platform density, follows the system brightness and puts every screen on paper.
  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final FPlatformThemeData palette = dark ? FTheme.neutral.dark : FTheme.neutral.light;
    final FThemeData theme = (defaultTargetPlatform == TargetPlatform.linux ? palette.desktop : palette.touch).copyWith(
      scaffoldStyle: .delta(backgroundColor: dark ? AppColors.paperDark : AppColors.paperLight),
    );
    return MaterialApp(
      title: AppConstants.name,
      debugShowCheckedModeBanner: false,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: const [
        FleatherLocalizations.delegate,
        ...FLocalizations.localizationsDelegates,
      ],
      theme: theme.toApproximateMaterialTheme(),
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => FBasicTheme(
        data: theme,
        child: FTooltipGroup(child: child!),
      ),
      home: home,
    );
  }
}

/// Opens the one local note on the current platform.
void main() => _start(const ThinkDumbApp());

/// Android starts this entry point only when placing or reconfiguring a widget.
@pragma('vm:entry-point')
void widgetMain() => _start(const ThinkDumbApp(home: WidgetSettingsPage()));

/// Gives both entry points independent Riverpod state and the same Slang locale.
void _start(ThinkDumbApp app) {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.useDeviceLocaleSync();
  runApp(ProviderScope(child: TranslationProvider(child: app)));
}
