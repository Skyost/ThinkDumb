import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkdumb/platform/links.dart';

/// Checks which links can leave the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only web and mail links reach the system, and launch errors are contained', () async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final TestDefaultBinaryMessenger messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final opened = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) {
      opened.add((call.arguments as Map)['url']);
      return Future.error(PlatformException(code: 'unavailable'));
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final String? link in [null, '', 'file:///etc/passwd', 'javascript:alert(1)', 'https://example.org/a', 'mailto:sam@example.org']) {
      await openLink(link);
    }
    expect(opened, ['https://example.org/a', 'mailto:sam@example.org']);
  });
}
