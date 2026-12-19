import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/i18n/translations.g.dart';

/// Shared message and retry action for content that could not be loaded.
class RecoveryView extends StatelessWidget {
  /// Explains what could not be loaded.
  final String message;

  /// Starts another attempt.
  final VoidCallback onRetry;

  /// Creates a centred recovery screen that scrolls in small windows.
  const RecoveryView({required this.message, required this.onRetry, super.key});

  /// Announces the failure and keeps the retry button at its natural width.
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.recoveryGap,
        children: [
          const Icon(FLucideIcons.fileWarning, size: AppDimensions.warningIcon),
          Semantics(
            liveRegion: true,
            child: Text(message, textAlign: TextAlign.center),
          ),
          FButton(
            mainAxisSize: MainAxisSize.min,
            onPress: onRetry,
            child: Text(context.t.storage.retry),
          ),
        ],
      ),
    ),
  );
}
