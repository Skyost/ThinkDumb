import 'package:fleather/fleather.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:thinkdumb/constants/app_dimensions.dart';
import 'package:thinkdumb/constants/app_spacing.dart';
import 'package:thinkdumb/constants/app_typography.dart';
import 'package:thinkdumb/i18n/translations.g.dart';
import 'package:thinkdumb/platform/links.dart';

/// A full-height writing surface. The empty hint is never part of the note.
class NoteEditor extends StatelessWidget {
  /// Shared with the formatting and history controls.
  final FleatherController controller;

  /// Allows the toolbar to return keyboard focus to the editor.
  final GlobalKey<EditorState> editorKey;

  /// Creates the writing surface.
  const NoteEditor({
    required this.controller,
    required this.editorKey,
    super.key,
  });

  /// Applies the same line metrics to plain paragraphs and lists.
  @override
  Widget build(BuildContext context) {
    final FThemeData theme = context.theme;
    final TextStyle style = AppTypography.editor(theme);
    final block = TextBlockTheme(
      style: style,
      spacing: const VerticalSpacing(bottom: AppSpacing.paragraph),
      lineSpacing: const VerticalSpacing(bottom: AppSpacing.paragraph),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimensions.editorMaxWidth),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: context.t.editor.label,
              // Fleather's inline checkboxes look up a Material ink surface.
              child: Material(
                type: MaterialType.transparency,
                child: FleatherTheme(
                  data: FleatherThemeData.fallback(context).copyWith(
                    paragraph: block,
                    lists: block,
                    link: TextStyle(color: theme.colors.foreground, decoration: TextDecoration.underline),
                  ),
                  child: FleatherEditor(
                    controller: controller,
                    editorKey: editorKey,
                    onLaunchUrl: openLink,
                    expands: true,
                    autofocus: defaultTargetPlatform == TargetPlatform.linux,
                    padding: AppSpacing.editor,
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, child) {
                if (controller.document.length != 1 || controller.getSelectionStyle().lineAttributes.isNotEmpty) {
                  return const SizedBox.shrink();
                }
                return IgnorePointer(
                  child: Padding(
                    padding: AppSpacing.editor,
                    child: Text(
                      context.t.editor.hint,
                      style: style.copyWith(color: theme.colors.mutedForeground),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
