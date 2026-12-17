---
name: ff-package
description: Check a Dart/Flutter package on pub.dev before adding it (real, maintained, compatible, really needed), get user approval, add it, and ground its API from the real package source. Use whenever a new dependency is considered.
---

# /ff-package — no invented or abandoned dependencies

## Input
The user's message that invoked this skill: the need (e.g. "image cropping") or a package name.

## Steps
1. NEED — Check PROJECT FACTS and the Flutter SDK. If an existing dependency or a built-in widget already does this, recommend it and stop.
2. SEARCH — Use Dart MCP `pub_dev_search`. Never answer from memory. For 2–3 candidates collect:
   | Field | Requirement |
   |---|---|
   | Exact name exists | required |
   | Latest version + release date | a release in the last ~12 months, or a stated reason |
   | Publisher | verified publisher preferred |
   | Pub points / likes | note them |
   | Platforms | covers the targets in docs/ai/decisions.md |
   | SDK constraint | compatible with this project's Dart/Flutter |
   | License | permissive (MIT/BSD/Apache) unless the user agrees |
   | Firebase packages | must be a FlutterFire package compatible with the current firebase_core |
3. ASK — Show a comparison table and one recommendation. WAIT for the user's "yes".
4. ADD — Run `flutter pub add <package>`. The command guard will ask the user again; that is expected.
   Read the resolved version from pubspec.lock.
5. GROUND — Before writing any usage, read the package README and example for THAT version in the pub cache:
   - Windows: %LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\<package>-<version>\
   - macOS/Linux: ~/.pub-cache/hosted/pub.dev/<package>-<version>/
   Write the first usage from that example, then let the analyzer confirm it.
6. RECORD — Propose this line for docs/ai/decisions.md and write it after the user approves:
   - <date> | Dependency: <package> <version> | Why: <need> | Rejected: <alternatives and why>

## FAILURE
If pub_dev_search is unavailable, say so and stop. Never suggest a package name you did not see in a search result.