import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:thinkdumb/constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pasted notes may contain arbitrary schemes. Only hand these to other apps.
const _schemes = {'http', 'https', 'mailto'};

/// Opens a link from the note in the user's browser or mail app.
Future<void> openLink(String? link) async {
  final Uri? uri = Uri.tryParse(link ?? '');
  if (uri == null || !_schemes.contains(uri.scheme)) {
    return;
  }
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException catch (error) {
    debugPrint('${AppConstants.name} link: ${error.code}');
  }
}
