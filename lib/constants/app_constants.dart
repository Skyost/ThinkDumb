/// Application identity and behaviour shared across features.
abstract final class AppConstants {
  /// Dart package identifier used in Flutter's bundled license registry.
  static const packageName = 'thinkdumb';

  /// Product name in every locale.
  static const name = 'Think Dumb';

  /// Idle time before the controller saves an edited document.
  static const autosaveDelay = Duration(milliseconds: 500);

  /// Fleather's undo grouping interval, independent of [autosaveDelay].
  static const historyBatchDelay = Duration(milliseconds: 500);

  /// Maximum number of UTF-16 code units sent to the Android launcher.
  static const previewLimit = 2048;
}
