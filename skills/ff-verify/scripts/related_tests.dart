// Maps changed files to their mirror tests, and lists lib files with no test.
// Run from the project root. Uses only dart:io.

import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty || args.contains('--help')) {
    stdout.writeln('''
Usage: dart .agents/skills/ff-verify/scripts/related_tests.dart <changed files...>

Run from the project root. For each changed file prints one line:
  TEST <path>      an existing test to run (mirror of a lib file, or a changed test)
  MISSING <path>   a changed lib file whose mirror test does not exist

Mirror rule: lib/a/b/c.dart -> test/a/b/c_test.dart''');
    return;
  }

  final tests = <String>{};
  final missing = <String>{};

  for (final raw in args) {
    var path = raw.replaceAll('\\', '/');
    if (path.startsWith('./')) path = path.substring(2);

    if (path.startsWith('test/') && path.endsWith('_test.dart')) {
      if (File(path).existsSync()) tests.add(path);
    } else if (path.startsWith('lib/') &&
        path.endsWith('.dart') &&
        !path.endsWith('.g.dart') &&
        !path.endsWith('.freezed.dart') &&
        path != 'lib/firebase_options.dart') {
      final mirror = 'test/${path.substring(4, path.length - 5)}_test.dart';
      if (File(mirror).existsSync()) {
        tests.add(mirror);
      } else {
        missing.add(path);
      }
    }
  }

  for (final t in tests.toList()..sort()) {
    stdout.writeln('TEST $t');
  }
  for (final m in missing.toList()..sort()) {
    stdout.writeln('MISSING $m');
  }
}