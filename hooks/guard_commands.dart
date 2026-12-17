// PreToolUse guard for run_command.
// GUARD: on any internal error it DENIES (fail-closed).

import 'dart:io';

import 'hook_common.dart';

/// (pattern, decision, reason). The strongest matching decision wins.
final List<(RegExp, String, String)> rules = [
  // --- deny: destructive, never by an agent ---
  (
    RegExp(r'rm\s+-[a-z]*r[a-z]*\s+(/|~|\*)(\s|$)', caseSensitive: false),
    'deny',
    'Recursive delete of a root, home or wildcard path.'
  ),
  (
    RegExp(r'git\s+push\b.*(--force\b|\s-f\b)', caseSensitive: false),
    'deny',
    'Force push rewrites shared history. Ask the user to do it.'
  ),
  (
    RegExp(r'firebase[\s\S]*(firestore:delete|database:(remove|set|push|update)|auth:import|projects:delete)',
        caseSensitive: false),
    'deny',
    'Firebase CLI command that changes or deletes data. Humans do this, not the agent.'
  ),
  // --- force_ask: allowed only with the user's yes ---
  (
    RegExp(r'firebase[\s\S]*\bdeploy\b', caseSensitive: false),
    'force_ask',
    'firebase deploy changes a live project.'
  ),
  (
    RegExp(r'firebase[\s\S]*\buse\b', caseSensitive: false),
    'force_ask',
    'Switching the active Firebase project. The agent must stay on the DEV project.'
  ),
  (
    RegExp(r'flutterfire\s+configure\b', caseSensitive: false),
    'force_ask',
    'Regenerates firebase_options.dart and platform configs.'
  ),
  (
    RegExp(r'(flutter|dart)\s+pub\s+(add|remove)\b', caseSensitive: false),
    'force_ask',
    'Dependency change. Check the package on pub.dev and get user approval first.'
  ),
  (
    RegExp(r'pub\s+upgrade\b.*--major-versions', caseSensitive: false),
    'force_ask',
    'Major upgrades can break APIs across the app.'
  ),
  (
    RegExp(r'git\s+(reset\s+--hard|clean\s+-[a-z]*f)', caseSensitive: false),
    'force_ask',
    'Permanently discards uncommitted work.'
  ),
  (
    RegExp(r'(rm\s+-[a-z]*r|\b(rmdir|rd)\s+/s|Remove-Item\b.*-Recurse)', caseSensitive: false),
    'force_ask',
    'Recursive delete.'
  ),
];

Future<void> main() async {
  try {
    final payload = await readPayload();
    final root = projectRoot(payload);
    final args = asMap(payload['toolCall'])['args'];

    var parts = collectStrings(args, commandKey);
    if (parts.isEmpty) parts = allStrings(args); // arg name unknown: scan everything
    final command = parts.join(' ');

    (RegExp, String, String)? worst;
    for (final rule in rules) {
      if (!rule.$1.hasMatch(command)) continue;
      if (worst == null || (rule.$2 == 'deny' && worst.$2 != 'deny')) worst = rule;
    }

    if (worst == null) return reply({});
    audit(root, {'hook': 'guard_commands', 'decision': worst.$2, 'command': command, 'reason': worst.$3});
    reply({'decision': worst.$2, 'reason': '[guard] ${worst.$3}'});
  } catch (e) {
    stderr.writeln('guard_commands failed: $e');
    reply({
      'decision': 'deny',
      'reason': 'Safety hook guard_commands crashed ($e). Fix .agents/hooks/guard_commands.dart, then retry.',
    });
  }
}