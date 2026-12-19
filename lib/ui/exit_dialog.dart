import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/i18n/translations.g.dart';

/// Asks whether to discard edits that could not be saved. Dismissing keeps them.
Future<bool> confirmUnsavedExit(BuildContext context) async =>
    await showFDialog<bool>(
      context: context,
      useSafeArea: true,
      builder: (context, _, animation) => FDialog(
        animation: animation,
        semanticsLabel: context.t.storage.exitTitle,
        constraints: AppDimensions.dialogConstraints,
        style: const .delta(insetPadding: .value(AppSpacing.dialogMargin)),
        builder: (context, style) => SingleChildScrollView(
          padding: AppSpacing.dialogPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.dialogSection,
            children: [
              Text(context.t.storage.exitTitle, style: style.titleTextStyle),
              Text(context.t.storage.exitWarning, style: style.bodyTextStyle),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.dialogGap,
                runSpacing: AppSpacing.dialogGap,
                children: [
                  FButton(
                    variant: .destructive,
                    mainAxisSize: MainAxisSize.min,
                    onPress: () => Navigator.pop(context, true),
                    child: Flexible(child: Text(context.t.storage.exitAnyway)),
                  ),
                  FButton(
                    autofocus: true,
                    mainAxisSize: MainAxisSize.min,
                    onPress: () => Navigator.pop(context, false),
                    child: Flexible(child: Text(context.t.storage.exitCancel)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ??
    false;
