import 'package:flutter/foundation.dart';

/// Desktop runners provide a keyboard-focused editor and a pinnable window.
bool get isDesktop => switch (defaultTargetPlatform) {
  TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows => true,
  _ => false,
};

/// Match Fleather's shortcuts, including external keyboards on iOS.
bool get usesCommandKey => defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.iOS;
