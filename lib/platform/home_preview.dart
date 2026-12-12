import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:thinkdumb/note/note.dart';

/// Android receiver class registered in the application manifest.
const _provider = 'NoteWidgetProvider';

/// Shared preference read by the native receiver on each widget update.
const _previewKey = 'preview';

/// Launchers without pin support can still install the widget manually.
final canPinWidgetProvider = FutureProvider<bool>((_) async => await HomeWidget.isRequestPinWidgetSupported() ?? false);

/// Opens Android's confirmation dialog. Only the launcher can add the widget.
Future<void> requestHomeWidget() => HomeWidget.requestPinWidget(androidName: _provider);

/// Shares only the beginning of the saved Delta with Android. The receiver
/// formats this bounded preview locally, even when Flutter is not running.
Future<void> publishHomePreview(Note snapshot) async {
  final String preview = snapshot.encode(limit: AppConstants.previewLimit);
  if (await HomeWidget.saveWidgetData<String>(_previewKey, preview) != true || await HomeWidget.updateWidget(androidName: _provider) != true) {
    throw StateError('Could not update the Android widget.');
  }
}
