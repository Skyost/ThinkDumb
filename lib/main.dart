import 'package:fleather/fleather.dart' show FleatherLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/ui/note_page.dart';

/// Installs the ForUI theme, including the Material bridge used by Fleather.
class ThinkDumbApp extends StatelessWidget {
  /// Creates the application.
  const ThinkDumbApp({super.key});

  /// Selects the platform density and follows the system brightness.
  @override
  Widget build(BuildContext context) {
    final FPlatformThemeData palette = MediaQuery.platformBrightnessOf(context) == Brightness.dark ? FTheme.neutral.dark : FTheme.neutral.light;
    final FThemeData theme = defaultTargetPlatform == TargetPlatform.linux ? palette.desktop : palette.touch;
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
      home: const NotePage(),
    );
  }
}

/// Opens the one local note on the current platform.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.useDeviceLocaleSync();
  runApp(ProviderScope(child: TranslationProvider(child: const ThinkDumbApp())));
}
