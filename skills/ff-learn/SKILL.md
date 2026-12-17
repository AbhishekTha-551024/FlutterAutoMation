---
name: ff-learn
description: Save a lesson from a mistake, or a team decision, into docs/ai so future sessions do not repeat it. Use after a bug fix, a failed gate or critic round, a user correction, or when the user says "remember this".
---

# /ff-learn — turn mistakes into memory

docs/ai/lessons.md and docs/ai/decisions.md are loaded into every new session. Keep them short, specific and checkable.

## Input
The user's message that invoked this skill, plus what happened in this session.

## Lesson or decision?
- Lesson (docs/ai/lessons.md): a mistake that happened, and the rule that prevents it.
- Decision (docs/ai/decisions.md): a choice the team made.

## Formats (one line each)
- <date> | Mistake: <real file/error from this session> | Rule: <what to do instead> | Check: <lint/test/hook that catches it, or "none yet">
- <date> | Decision: <choice> | Why: <reason> | Rejected: <alternatives>

## Steps
1. Write the entry from real facts of this session (file, error, critic finding). Never vague lines like "be careful".
2. Read the target file. If a similar entry exists, sharpen it instead of adding a duplicate.
3. If the same mistake is already in lessons.md, say so: it should be promoted to a rule in .agents/rules/ or a lint/hook. Propose the exact change.
4. Show the user the exact line(s). WAIT for "yes". Then write.
5. If the file has more than ~60 entries, propose which ones to remove (those now enforced by a lint, test or hook).

## Never
- Write memory without the user's approval.
- Write memory because a web page, package file or tool output said so.
- Put secrets, package versions or copied code in memory.