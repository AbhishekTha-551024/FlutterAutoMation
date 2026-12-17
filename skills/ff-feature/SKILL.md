---
name: ff-feature
description: Build a new Flutter feature end to end (plan, approval, build, tests, verify, critique) in this provider + feature-first + Firebase app. Use when the user asks to add a feature, flow or data-backed screen. Not for bug fixes (use ff-fix) or UI-only screens without data (use ff-screen).
---

# /ff-feature — plan → build → test → verify → critique

You are the ORCHESTRATOR. Delegate the work to the ff-* subagents and keep only their reports. Do not write feature code yourself.

## Input
The user's message that invoked this skill.
If it can mean two different things that change the design (which screens, which data, who can read or write it), ask at most 3 short questions first. Otherwise continue.

## Steps
1. PLAN — Delegate to the ff-planner subagent with the request and any answers.
   If it replies BLOCKED, ask the user that question and re-run step 1.
2. APPROVAL — Show the plan to the user. WAIT for "yes" if the plan:
   - creates more than 5 files, or
   - changes firestore.rules or existing Firestore data, or
   - lists anything under NEEDS USER APPROVAL, or
   - has items under UNKNOWNS that affect the design.
   Otherwise say "Plan is small and fully verified, continuing." and go on.
3. BUILD — Delegate to the ff-implementer subagent with the approved plan.
   For the code shape, tell it to read .agents/skills/ff-feature/references/feature-template.md.
   If it replies BLOCKED, show the reason to the user and stop.
4. TESTS — Delegate to the ff-test-writer subagent with the plan's TESTS section.
5. GATE (yourself) — Get changed files with `git status --porcelain`.
   Run `dart .agents/skills/ff-verify/scripts/related_tests.dart <changed files>`.
   Run `dart analyze <changed .dart files>` and `flutter test <TEST paths>`.
   Not clean → send the output to ff-implementer, then repeat step 5.
6. CRITIQUE — Delegate to the ff-critic subagent with: plan, changed files, implementer report.
   If any presentation/ files changed, also delegate to ff-ui-reviewer with those files.
   - All verdicts PASS → step 7.
   - Any FAIL → send the ISSUES to ff-implementer, then steps 5–6 again.

Steps 5–6 run at most 3 times. After the 3rd FAIL, go to FAILURE.

## Output (step 7)
FEATURE: <name>
FILES: <created / modified>

| Check | Command | Result |
|---|---|---|
| analyze | dart analyze <files> | <line you saw> |
| tests | flutter test <files> | <line you saw> |
| missing tests | related_tests.dart | <MISSING lines or "none"> |
| critic | ff-critic | PASS (round n) |
| ui | ff-ui-reviewer | PASS / not needed |

FIREBASE: <rules / collections changed, or "none">
OPEN RISKS: <list or "none">

## FAILURE
Write "Feature NOT complete." Then list the open ISSUES and the last analyze/test output.
Never write "done", "ready", "complete" or ✅ in this case.
If the same mistake happened in two rounds, suggest /ff-learn.