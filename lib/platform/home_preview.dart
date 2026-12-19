import 'package:home_widget/home_widget.dart';

/// Android receiver class registered in the application manifest.
const _provider = 'NoteWidgetProvider';

/// Refreshes the launcher only after the new note file is in place. Android
/// reads the same file, so even long notes need no separate text preference.
Future<void> publishHomePreview() async {
  if (await HomeWidget.updateWidget(androidName: _provider) != true) {
    throw StateError('Could not update the Android widget.');
  }
}
