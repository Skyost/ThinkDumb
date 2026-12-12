import 'dart:io';

import 'package:args/args.dart';

/// Runs the editor in Flutter's headless test engine from the project root.
Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('output', abbr: 'o', defaultsTo: 'docs/screenshots', help: 'Directory for the PNG files.')
    ..addOption('locale', abbr: 'l', allowed: ['en', 'fr'], help: 'Render only this locale. Defaults to all supported locales.')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage and exit.');

  final ArgResults options;
  try {
    options = parser.parse(arguments);
    if (options.rest.isNotEmpty || options.option('output')!.trim().isEmpty) {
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

  final Directory directory = Directory(options.option('output')!).absolute;
  final Process process = await Process.start(
    'flutter',
    [
      'test',
      '--no-pub',
      '--reporter=expanded',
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
