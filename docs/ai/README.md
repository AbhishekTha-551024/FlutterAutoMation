# docs/ai — project memory for AI agents

These files are read by the agent at the start of every session. Keep them short, specific and true.

| File | What goes in | Who writes |
|---|---|---|
| decisions.md | Choices the team made (with why and what was rejected) | Team, via PR |
| glossary.md | Exact names of things in this app | Team, via PR |
| lessons.md | Mistakes that happened, and the rule that prevents them | Agent proposes, human approves |
| current-task.md | Progress of a long task across sessions | Agent (personal, not in git) |

## Rules for these files
- One line per entry, with a date.
- Max ~60 entries per file. Remove entries that a lint, test or hook now enforces.
- No secrets, keys or passwords. Ever.
- No copied code. Write a path instead: "see lib/core/money/money.dart".
- No package versions. The agent reads those fresh from pubspec.lock.
- A replaced decision is marked SUPERSEDED, not deleted silently.