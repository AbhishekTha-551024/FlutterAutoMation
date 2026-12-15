# Lessons (mistakes not to repeat)

Format: - date | Mistake: <real file/error> | Rule: <what to do instead> | Check: <lint/test/hook that catches it>
Keep under ~60 entries. When a lint, test or hook enforces a lesson, remove it from here.

## Starter lessons (common in provider + Firebase apps)
- 2026-12-15 | Mistake: context used after await (Navigator.pop after a save) → crash when the user left the screen | Rule: check context.mounted after await, or capture Navigator/ScaffoldMessenger before it | Check: lint use_build_context_synchronously
- 2026-12-15 | Mistake: fromFirestore used doc['field'] → crash on old documents missing that field | Rule: read every field from doc.data() with a type check and a default | Check: model test with a document missing each field
- 2026-12-15 | Mistake: notifyListeners() after the controller was disposed (async load finished after closing the screen) | Rule: _disposed flag + _notify() helper; cancel subscriptions in dispose() | Check: controller test that disposes during a pending load
- 2026-12-15 | Mistake: submit button tapped twice → duplicate Firestore documents | Rule: disable the button while saving and guard the controller method with _isSaving | Check: test "second call while saving returns false"

## Project lessons
<!-- Add real lessons from this project below, newest last. -->