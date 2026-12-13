import 'dart:io';

import 'package:args/args.dart';

/// Runs the editor in Flutter's headless test engine from the project root.
Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag('play', negatable: false, help: 'Generate Google Play artwork and phone screenshots in build/google-play/metadata.')
    ..addOption('output', abbr: 'o', help: 'Override the output directory. README captures default to docs/screenshots.')
    ..addOption('locale', abbr: 'l', allowed: ['en', 'fr'], help: 'Render only this locale. Defaults to all supported locales.')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage and exit.');

  final ArgResults options;
  try {
    options = parser.parse(arguments);
    if (options.rest.isNotEmpty || (options.option('output')?.trim().isEmpty ?? false)) {
      throw const FormatException('Expected a non-empty output directory and no positional arguments.');
    }
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    stderr.writeln(parser.usage);
    exitCode = 64;
    return;
  }
  if (options.flag('help')) {
    stdout.writeln('dart run tool/screenshots.dart [options]\n\n${parser.usage}');
    return;
  }

  final bool play = options.flag('play');
  final Directory directory = Directory(options.option('output') ?? (play ? 'build/google-play/metadata' : 'docs/screenshots')).absolute;
  final Process process = await Process.start(
    'flutter',
    [
      'test',
      '--no-pub',
      '--reporter=expanded',
      if (play) '--dart-define=SCREENSHOT_PLAY=true',
      '--dart-define=SCREENSHOT_DIRECTORY=${directory.path}',
      if (options.option('locale') case final String locale) '--dart-define=SCREENSHOT_LOCALE=$locale',
      'tool/screenshots/render_test.dart',
    ],
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  exitCode = await process.exitCode;
  if (exitCode == 0) {
    stdout.writeln('Saved screenshots in ${directory.path}');
  }
}
