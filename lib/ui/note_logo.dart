import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';

/// Folded note mark shared by the editor and the About dialog.
class NoteLogo extends StatelessWidget {
  /// Creates the decorative mark shown beside the application name.
  const NoteLogo({super.key});

  /// Uses the same amber tile in light and dark themes.
  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppDimensions.logoRadius),
    child: Padding(
      padding: AppSpacing.logo,
      child: Icon(FLucideIcons.stickyNote, size: AppDimensions.logoIcon, color: AppColors.ink),
    ),
  );
}
