// PreToolUse guard for MCP calls (call_mcp_tool and eager mcp_* tools).
// Second wall behind the Firebase enabledTools allowlist.
// GUARD: on any internal error it DENIES (fail-closed).

import 'dart:io';

import 'hook_common.dart';

final RegExp writeTools = RegExp(
  r'(firestore_(add|update|delete)_document'
  r'|firestore_(create|update|delete)_\w+'
  r'|firebase_(deploy|update_environment|create_\w+|init|login|logout)'
  r'|auth_(update_user|set_sms_region_policy)'
  r'|realtimedatabase_set_data'
  r'|remoteconfig_update_template'
  r'|messaging_send_message'
  r'|dataconnect_execute)',
);

Future<void> main() async {
  try {
    final payload = await readPayload();
    final root = projectRoot(payload);
    final call = asMap(payload['toolCall']);
    final toolName = '${call['name'] ?? ''}';

    // Tool name can be the eager name (mcp_firebase_x) or inside args (call_mcp_tool).
    final names = [toolName, ...collectStrings(call['args'], RegExp('tool|name', caseSensitive: false))];
    final hit = names.map(writeTools.firstMatch).whereType<RegExpMatch>().firstOrNull;

    if (hit == null) return reply({});
    final reason = 'MCP tool "${hit.group(0)}" changes Firebase data or config. Humans do this, not the agent.';
    audit(root, {'hook': 'guard_mcp', 'decision': 'deny', 'tool': hit.group(0), 'reason': reason});
    reply({'decision': 'deny', 'reason': '[guard] $reason'});
  } catch (e) {
    stderr.writeln('guard_mcp failed: $e');
    reply({
      'decision': 'deny',
      'reason': 'Safety hook guard_mcp crashed ($e). Fix .agents/hooks/guard_mcp.dart, then retry.',
    });
  }
}