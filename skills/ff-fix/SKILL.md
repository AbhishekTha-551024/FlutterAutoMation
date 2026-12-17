---
name: ff-fix
description: Fix a Flutter bug with reproduce → root cause → minimal fix → verify → adversarial check. Use for crashes, wrong behaviour, UI state bugs, Firebase errors or failing tests. Not for new features (use ff-feature).
---

# /ff-fix — prove it, then fix it

No fix without a reproduction. No "fixed" without evidence.

## Input
The user's message that invoked this skill: symptom, error text or stack trace, steps, platform.
If there is no error text and no steps, ask for them once.

## Steps
1. REPRODUCE — Delegate to the ff-test-writer subagent: write a test at the mirror path that reproduces the bug, run it, and show it FAILS for the right reason.
   If a test cannot reproduce it (device-only, platform channel), write exact manual steps and say why. If the app is running, Dart MCP `get_runtime_errors` can confirm the error.
2. ROOT CAUSE (yourself) — List 2–3 hypotheses. For each, name the evidence that would confirm or reject it (file:line, log line, test result). Check them in order and keep the one the evidence supports.
   Do not patch symptoms: no try/catch that swallows the error, no null check that hides a broken data flow, no changing the test.
3. FIX — Delegate to the ff-implementer subagent with: the root cause (file:line), and "make the smallest change that fixes it; no refactors".
4. VERIFY (yourself) — Run the reproduction test (must now PASS), then
   `dart .agents/skills/ff-verify/scripts/related_tests.dart <changed files>`,
   `dart analyze <changed files>` and `flutter test <TEST paths>`.
5. BREAK IT — Delegate to the ff-critic subagent: "Try to break this fix. Check other callers of the changed code and nearby edge cases." Include the bug report and changed files.
   FAIL → back to step 3 with the ISSUES.

Steps 3–5 run at most 3 times. After the 3rd FAIL, go to FAILURE.

## Output
BUG: <one line>
ROOT CAUSE: <file:line — why it happened>
FIX: <what changed>
| Check | Result |
|---|---|
| repro test before fix | FAILED: <line you saw> |
| repro test after fix | PASSED: <line you saw> |
| analyze | <line you saw> |
| related tests | <line you saw> |
| critic | PASS (round n) |

Then propose one lesson for /ff-learn: the rule that would have prevented this bug.

## FAILURE
Write "Bug NOT fixed." with the current hypothesis, the evidence so far, and the last test output. Never write "fixed" or ✅.