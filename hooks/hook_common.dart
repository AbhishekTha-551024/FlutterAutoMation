// Shared helpers for flutter harness hooks.
// Uses only dart:core, dart:io and dart:convert, so no pubspec is needed.

import 'dart:convert';
import 'dart:io';

/// Keys in tool args that usually hold a file path.
final RegExp pathKey = RegExp('path|file|target|uri', caseSensitive: false);

/// Keys in tool args that usually hold a shell command.
final RegExp commandKey = RegExp('command|cmd', caseSensitive: false);

/// Reads the whole hook payload from stdin.
Future<Map<String, dynamic>> readPayload() async {
  final text = await stdin.transform(utf8.decoder).join();
  final data = jsonDecode(text);
  if (data is Map<String, dynamic>) return data;
  throw const FormatException('Hook payload is not a JSON object');
}

/// Prints the hook response. NEVER print anything else to stdout.
void reply(Map<String, Object?> json) => stdout.write(jsonEncode(json));

Map<String, dynamic> asMap(Object? value) => value is Map
    ? value.map((k, v) => MapEntry(k.toString(), v))
    : <String, dynamic>{};

/// Forward slashes everywhere, file: URIs turned into paths.
String normalize(String path) {
  var p = path;
  if (p.startsWith('file:')) {
    p = Uri.parse(p).toFilePath(windows: Platform.isWindows);
  }
  return p.replaceAll('\\', '/');
}

bool isAbsolute(String p) =>
    p.startsWith('/') || RegExp(r'^[A-Za-z]:/').hasMatch(p);

/// Project root = first workspace path (fallback: agent cwd).
String projectRoot(Map<String, dynamic> payload) {
  final ws = payload['workspacePaths'];
  if (ws is List) {
    for (final w in ws) {
      if (w is String && w.isNotEmpty) return normalize(w);
    }
  }
  final cwd = payload['cwd'];
  if (cwd is String && cwd.isNotEmpty) return normalize(cwd);
  throw StateError('No workspacePaths or cwd in the hook payload');
}

String resolve(String raw, String root) {
  final p = normalize(raw);
  return isAbsolute(p) ? p : '$root/$p';
}

String basename(String path) => normalize(path).split('/').last;

String relativeTo(String path, String root) {
  final p = normalize(path);
  final r = root.endsWith('/') ? root : '$root/';
  return p.toLowerCase().startsWith(r.toLowerCase()) ? p.substring(r.length) : p;
}

/// Single-line string values whose key matches [keyPattern], anywhere in args.
/// We do not trust exact arg names, so we search by key pattern.
List<String> collectStrings(Object? node, RegExp keyPattern, [String key = '']) {
  final out = <String>[];
  if (node is Map) {
    node.forEach((k, v) => out.addAll(collectStrings(v, keyPattern, k.toString())));
  } else if (node is List) {
    for (final v in node) {
      out.addAll(collectStrings(v, keyPattern, key));
    }
  } else if (node is String &&
      keyPattern.hasMatch(key) &&
      node.isNotEmpty &&
      !node.contains('\n')) {
    out.add(node);
  }
  return out;
}

/// Every string value anywhere in args (used to scan file content).
List<String> allStrings(Object? node) {
  final out = <String>[];
  if (node is Map) {
    for (final v in node.values) {
      out.addAll(allStrings(v));
    }
  } else if (node is List) {
    for (final v in node) {
      out.addAll(allStrings(v));
    }
  } else if (node is String) {
    out.add(node);
  }
  return out;
}

/// Package names declared in pubspec.yaml (+ the app's own name).
Set<String> declaredPackages(String root) {
  final names = <String>{};
  final file = File('$root/pubspec.yaml');
  if (!file.existsSync()) return names;
  var inDeps = false;
  for (final line in file.readAsLinesSync()) {
    final top = RegExp(r'^([A-Za-z_][A-Za-z0-9_]*):').firstMatch(line);
    if (top != null) {
      final key = top.group(1)!;
      if (key == 'name') {
        final value = line.substring(line.indexOf(':') + 1).trim();
        if (value.isNotEmpty) {
          names.add(value.replaceAll(RegExp('["\']'), '').split(' ').first);
        }
      }
      inDeps = key == 'dependencies' ||
          key == 'dev_dependencies' ||
          key == 'dependency_overrides';
      continue;
    }
    if (inDeps) {
      final dep = RegExp(r'^  ([A-Za-z_][A-Za-z0-9_]*):').firstMatch(line);
      if (dep != null) names.add(dep.group(1)!);
    }
  }
  return names;
}

/// Exact resolved versions from pubspec.lock.
Map<String, String> lockVersions(String root) {
  final versions = <String, String>{};
  final file = File('$root/pubspec.lock');
  if (!file.existsSync()) return versions;
  String? current;
  for (final line in file.readAsLinesSync()) {
    final pkg = RegExp(r'^  ([A-Za-z0-9_]+):\s*$').firstMatch(line);
    if (pkg != null) current = pkg.group(1);
    final ver = RegExp(r'^    version: "(.+)"\s*$').firstMatch(line);
    if (ver != null && current != null) versions[current] = ver.group(1)!;
  }
  return versions;
}

/// Governance: one JSON line per guarded action in .agents/logs/audit.log
void audit(String root, Map<String, Object?> entry) {
  try {
    final dir = Directory('$root/.agents/logs');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final line = jsonEncode({'at': DateTime.now().toIso8601String(), ...entry});
    File('${dir.path}/audit.log').writeAsStringSync('$line\n', mode: FileMode.append);
  } catch (_) {
    // The audit log must never break a hook.
  }
}

/// Runs a process. On Windows, runInShell lets cmd find dart.bat / flutter.bat.
Future<ProcessResult> runTool(String exe, List<String> args, String cwd) =>
    Process.run(exe, args,
        workingDirectory: cwd,
        runInShell: Platform.isWindows,
        stdoutEncoding: const Utf8Codec(allowMalformed: true),
        stderrEncoding: const Utf8Codec(allowMalformed: true));