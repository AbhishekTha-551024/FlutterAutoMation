---
trigger: always_on
description: Which tool to use instead of answering from memory.
---

# Tool-first protocol

Before you answer from memory, use the tool that knows the truth:

| Question | Use |
|---|---|
| Does this API / constructor / named parameter exist? | Dart MCP `lsp` (hover or signature help) on real code, or read the package source in the pub cache |
| Which package should we use? | Dart MCP `pub_dev_search`, then ask the user before adding |
| Is my code correct? | Dart MCP `analyze_files` on the changed paths, or `dart analyze <files>` |
| Why does the running app crash? | Dart MCP `get_runtime_errors` |
| What is on screen right now? | Dart MCP `widget_inspector` (ask for a small part, not the whole tree) |
| What fields does a Firestore document have? | Firebase MCP `firestore_get_document` on the DEV project |
| Are these security rules valid? | Firebase MCP `firebase_validate_security_rules` |

If a tool fails or is not available, say so clearly. Do not silently fall back to guessing.

<!-- marker: RULE-TOOLS-V1 -->