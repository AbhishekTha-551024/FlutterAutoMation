---
name: ff-verify
description: Produce an evidence-based verification report for the current Flutter changes (format, analyze, related tests, missing tests, risky patterns, dependencies). Use before a commit or PR, or when the user asks whether the work is really done. Reports only; does not fix.
---

# /ff-verify — proof, not promises

Every line in the report comes from a command you ran NOW. If a command cannot run, mark it ❓ and say why. Never mark ✅ without output.

## Input
The user's message that invoked this skill. If it says "all", verify the whole project; otherwise verify changed files.

## Steps
1. CHANGED FILES — `git status --porcelain`. Keep .dart files, pubspec.yaml, firestore.rules, storage.rules.
2. TEST MAP — `dart .agents/skills/ff-verify/scripts/related_tests.dart <changed files>`
   (run it with --help first if you are unsure). Use ONLY the paths it prints.
3. CHECKS
   | # | Check | Command |
   |---|---|---|
   | 1 | Format | `dart format --output=none --set-exit-if-changed <dart files>` |
   | 2 | Analyze | `dart analyze <dart files>` (or `dart analyze` for "all") |
   | 3 | Tests | `flutter test <TEST paths>` (or `flutter test` for "all") |
   | 4 | Missing tests | the MISSING lines from step 2 (ignore pure UI widgets without logic only if a screen-level widget test covers them) |
   | 5 | Risky patterns | `git diff HEAD` added lines containing: `// ignore`, `skip:`, `print(`, `TODO`, `UnimplementedError`, `rest of the code`, `if true` |
   | 6 | Test tampering | `git diff HEAD -- test/`: count removed vs added `expect(` lines; any new `skip:` |
   | 7 | Dependencies | if pubspec.yaml changed: each new package has an entry in docs/ai/decisions.md |

## Output
VERIFICATION REPORT — <date time>
Files: <n changed>

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Format | ✅/❌/❓ | <line> |
| 2 | Analyze | ✅/❌/❓ | <line> |
| 3 | Tests | ✅/❌/❓ | <e.g. "+12: All tests passed!"> |
| 4 | Missing tests | ✅/❌ | <files> |
| 5 | Risky patterns | ✅/❌ | <file:line> |
| 6 | Test tampering | ✅/❌ | <removed vs added expects, skips> |
| 7 | Dependencies | ✅/❌/n/a | <package → decision line> |

VERDICT: READY | NOT READY — <one line why>

Do not fix anything here. If NOT READY, offer /ff-fix or let the user decide.