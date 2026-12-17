// SessionStart: inject ground truth (versions + project memory).
// Helper hook: on any internal error it replies {} so work is never blocked.

import 'dart:io';

import 'hook_common.dart';

Future<void> main() async {
  try {
    final payload = await readPayload();
    final root = projectRoot(payload);
    if (!File('$root/pubspec.yaml').existsSync()) return reply({});

    final text = StringBuffer()
      ..writeln('## PROJECT FACTS (read from disk at session start; trust these over memory)')
      ..writeln();

    // 1. Exact versions of the packages this app declares.
    final declared = declaredPackages(root);
    final versions = lockVersions(root);
    final direct = declared
        .where(versions.containsKey)
        .map((name) => '$name ${versions[name]}')
        .toList()
      ..sort();
    if (direct.isNotEmpty) {
      text
        ..writeln('Packages (exact resolved versions; write code for THESE versions):')
        ..writeln(direct.join(', '))
        ..writeln();
    }

    // 2. Project memory (Step 2 files).
    for (final name in ['decisions.md', 'glossary.md', 'lessons.md']) {
      final body = _tail('$root/docs/ai/$name', 80);
      if (body.isNotEmpty) {
        text
          ..writeln('### docs/ai/$name')
          ..writeln(body)
          ..writeln();
      }
    }

    // 3. Unfinished long task, if any.
    final task = _tail('$root/docs/ai/current-task.md', 40);
    if (task.contains('- [ ]')) {
      text
        ..writeln('### docs/ai/current-task.md (has open items: continue from "Next")')
        ..writeln(task)
        ..writeln();
    }

    reply({
      'injectSteps': [
        {
          'systemMessage': {'systemMessage': text.toString()},
        },
      ],
    });
  } catch (e) {
    stderr.writeln('load_memory failed: $e');
    reply({});
  }
}

String _tail(String path, int maxLines) {
  final file = File(path);
  if (!file.existsSync()) return '';
  final lines = file.readAsLinesSync();
  final tail = lines.length > maxLines ? lines.sublist(lines.length - maxLines) : lines;
  final text = tail.join('\n').trim();
  return text.length > 6000 ? text.substring(text.length - 6000) : text;
}