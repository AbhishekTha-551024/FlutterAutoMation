---
name: ff-screen
description: Build a UI-only Flutter screen with no new data source (settings, onboarding, about, empty or static screens) with a widget test and a UI review. Use when the user asks for a screen or layout that needs no Firestore or repository changes. For data-backed screens use ff-feature.
---

# /ff-screen — UI-only screen with a widget test

## Input
The user's message that invoked this skill: which screen, what it shows, where it opens from.
If the screen needs new Firestore data or a new repository, STOP and say: "This needs data. Use /ff-feature instead."
If layout details are unclear (sections, actions, where it is opened from), ask at most 2 short questions.

## Steps
1. READ — Read docs/ai/glossary.md, the app theme (lib/app/) and the closest existing screen, to copy real style.
2. BUILD — Delegate to the ff-implementer subagent with this mini-plan:
   - create lib/features/<feature>/presentation/screens/<name>_screen.dart
   - widgets used only here go in lib/features/<feature>/presentation/widgets/
   - wiring: add the route/entry point in lib/app/ (one change)
   - follow .agents/rules/ui-widgets.md and forms.md
3. TEST — Delegate to the ff-test-writer subagent: one widget test at the mirror path that pumps the screen in MaterialApp and checks the key texts and actions.
4. GATE (yourself) — `dart analyze <changed files>` and `flutter test <the widget test>`. Not clean → back to step 2 with the output.
5. REVIEW — Delegate to the ff-ui-reviewer subagent with the changed UI files.
   FAIL → send ISSUES to ff-implementer, then steps 4–5 again.

Steps 4–5 run at most 3 times. After the 3rd FAIL, go to FAILURE.

## Output
SCREEN: <name> — opened from <where>
FILES: <list>
| Check | Result |
|---|---|
| analyze | <line you saw> |
| widget test | <line you saw> |
| ui-reviewer | PASS (round n) |

## FAILURE
Write "Screen NOT complete." with the open ISSUES and the last analyze/test output. Never write "done" or ✅.