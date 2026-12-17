// PostToolUse helper for edit_file / write_file on .dart files.
// 1) Flags imports of packages that are not in pubspec.yaml (invented packages).
// 2) Runs dart analyze on the edited file and appends errors to the tool result.
// HELPER: on any internal error it replies {} so work is never blocked.

import 'dart:convert';
import 'dart:io';

import 'hook_common.dart';

const sdkPackages = {
  'flutter', 'flutter_test', 'flutter_localizations', 'flutter_web_plugins',
  'flutter_driver', 'integration_test',
};

final RegExp packageImport =
    RegExp(r'''^\s*(?:import|export)\s+['"]package:([a-zA-Z0-9_]+)/''', multiLine: true);

Future<void> main() async {
  try {
    final payload = await readPayload();
    if (payload['error'] != null) return reply({}); // the edit itself failed

    final root = projectRoot(payload);
    final args = asMap(payload['toolCall'])['args'];
    final file = collectStrings(args, pathKey)
        .map((raw) => resolve(raw, root))
        .where((p) => p.endsWith('.dart') && !p.endsWith('.g.dart') && !p.endsWith('.freezed.dart'))
        .where((p) => File(p).existsSync())
        .firstOrNull;
    if (file == null) return reply({});

    final rel = relativeTo(file, root);
    final problems = <String>[];

    // 1. Invented packages.
    final known = {...declaredPackages(root), ...sdkPackages};
    for (final m in packageImport.allMatches(File(file).readAsStringSync())) {
      final pkg = m.group(1)!;
      if (!known.contains(pkg)) {
        problems.add('$rel imports package "$pkg", which is NOT in pubspec.yaml. '
            'Use a declared package, or check pub.dev and ask the user before adding it.');
      }
    }

    // 2. Analyzer errors, warnings and deprecated APIs in this file.
    final result = await runTool('dart', ['analyze', '--format=machine', file], root);
    for (final line in LineSplitter.split('${result.stdout}\n${result.stderr}')) {
      final parts = line.split('|');
      if (parts.length < 8) continue;
      final severity = parts[0].trim().toUpperCase();
      final code = parts[2].trim().toLowerCase();
      if (severity == 'ERROR' || severity == 'WARNING' || code.contains('deprecated')) {
        problems.add('$severity $rel:${parts[4]} $code: ${parts.sublist(7).join('|').trim()}');
      }
    }

    if (problems.isEmpty) return reply({});

    final original = payload['result'];
    final base = original == null ? '' : (original is String ? original : jsonEncode(original));
    reply({
      'overwriteResult': '$base\n\n[analyzer] Fix these in the file you just changed before moving on:\n- '
          '${problems.take(12).join('\n- ')}',
    });
  } catch (e) {
    stderr.writeln('analyze_edit failed: $e');
    reply({});
  }
}