import 'package:home_widget/home_widget.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/note/note.dart';

/// Android receiver class registered in the application manifest.
const _provider = 'NoteWidgetProvider';

/// Shared preference read by the native receiver on each widget update.
const _previewKey = 'preview';

/// Shares only the beginning of the saved Delta with Android. The receiver
/// formats this bounded preview locally, even when Flutter is not running.
Future<void> publishHomePreview(Note snapshot) async {
  final String preview = snapshot.encode(limit: AppConstants.previewLimit);
  if (await HomeWidget.saveWidgetData<String>(_previewKey, preview) != true || await HomeWidget.updateWidget(androidName: _provider) != true) {
    throw StateError('Could not update the Android widget.');
  }
}
