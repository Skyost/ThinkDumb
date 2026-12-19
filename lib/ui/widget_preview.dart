import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_colors.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/widget_paper.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/platform/widget_settings.dart';
import 'package:thinkdumb/ui/note_logo.dart';

/// Colours for both the paper selector and the live example.
extension WidgetPreviewColors on WidgetDraft {
  /// A fixed widget theme is independent of the settings screen's brightness.
  bool isDark(BuildContext context) => switch (theme) {
    WidgetPalette.system => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    WidgetPalette.light => false,
    WidgetPalette.dark => true,
  };

  /// Resolves the same opaque paper as the native launcher.
  Color surface(BuildContext context, WidgetPaper paper) => Color(isDark(context) ? paper.dark : paper.light);

  /// Lettering remains opaque even on fully transparent paper.
  Color ink(BuildContext context) => isDark(context) ? AppColors.widgetInkDark : AppColors.widgetInkLight;
}

/// Renders a localised sample without access to the private note or wallpaper.
class WidgetPreview extends StatelessWidget {
  /// Uncommitted settings the launcher will receive on confirmation.
  final WidgetDraft draft;

  /// Width of the landscape frame on the current screen.
  final double inset;

  /// Creates the live example for one widget.
  const WidgetPreview({required this.draft, required this.inset, super.key});

  /// Shows the wallpaper through the paper without fading the text or icon.
  @override
  Widget build(BuildContext context) {
    final Color ink = draft.ink(context);
    final TextStyle body = context.theme.typography.body.sm.copyWith(color: ink, fontSize: draft.size.fontSize);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.widgetCorner + inset),
      child: CustomPaint(
        painter: _Wallpaper(dark: draft.isDark(context)),
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: Container(
            constraints: AppDimensions.widgetPreview,
            decoration: BoxDecoration(
              color: draft.surface(context, draft.tint).withValues(alpha: draft.opacity / WidgetSettings.fullOpacity),
              borderRadius: AppDimensions.widgetRadius,
            ),
            padding: AppSpacing.widgetPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.settingsGap,
              children: [
                if (draft.showTitle)
                  Row(
                    spacing: AppSpacing.settingsGap,
                    children: [
                      const SizedBox.square(
                        dimension: AppDimensions.widgetIcon,
                        child: FittedBox(child: NoteLogo()),
                      ),
                      Expanded(
                        child: Text(
                          AppConstants.name,
                          style: context.theme.typography.body.sm.copyWith(color: ink, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                Text(context.t.homeWidget.sample, style: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small landscape makes opacity changes visible against more than one colour.
class _Wallpaper extends CustomPainter {
  /// Whether the sample should provide a darker backdrop for light ink.
  final bool dark;

  /// Creates the landscape for the selected widget theme.
  const _Wallpaper({required this.dark});

  /// Draws proportional contours so the same artwork fits every text scale.
  @override
  void paint(Canvas canvas, Size size) {
    final LandscapeColors colors = dark ? AppColors.nightLandscape : AppColors.dayLandscape;
    final brush = Paint()..color = colors.sky;
    canvas.drawRect(Offset.zero & size, brush);
    canvas.drawCircle(Offset(size.width * .82, size.height * .24), size.shortestSide * .19, brush..color = colors.sun);
    canvas.save();
    canvas.scale(size.width, size.height);
    canvas.drawPath(
      Path()
        ..moveTo(0, .20)
        ..cubicTo(.26, .12, .43, .86, 1, .32)
        ..lineTo(1, 1)
        ..lineTo(0, 1)
        ..close(),
      brush..color = colors.far,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, .84)
        ..cubicTo(.30, .65, .56, .87, 1, .43)
        ..lineTo(1, 1)
        ..lineTo(0, 1)
        ..close(),
      brush..color = colors.middle,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, .57)
        ..cubicTo(.27, .45, .49, 1.17, 1, .78)
        ..lineTo(1, 1)
        ..lineTo(0, 1)
        ..close(),
      brush..color = colors.near,
    );
    canvas.restore();
  }

  /// The paper and foreground can change without altering the landscape.
  @override
  bool shouldRepaint(_Wallpaper oldDelegate) => oldDelegate.dark != dark;
}
