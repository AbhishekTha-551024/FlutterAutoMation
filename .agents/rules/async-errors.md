---
trigger: glob
globs: lib/**/*.dart
description: Error handling, async safety and disposal.
---

# Async and errors

Index:
- E1 Never an empty catch
- E2 Catch specific exceptions
- E3 Controller methods called from UI handle their own errors
- E4 Dispose what you create
- E5 No silently dropped futures

### E1: Never an empty catch
**Why:** The error disappears. The user thinks it worked, but it did not. This is the most dangerous bug.

✅ Correct:
```dart
try {
  await _repository.save(order);
} on AppFailure catch (e) {
  _setState(OrdersError(e.code));
}
```

❌ Wrong:
```dart
try {
  await _repository.save(order);
} catch (_) {}
```

### E2: Catch specific exceptions
**MUST:** Use `on SomeException catch (e)`. A bare `catch (e)` is allowed only at a boundary that logs and rethrows or maps the error.

✅ Correct:
```dart
} on FirebaseException catch (e) {
  throw AppFailure(e.code);
}
```

❌ Wrong:
```dart
} catch (e) {
  return null; // hides bugs like TypeError and StateError
}
```

### E3: Controller methods called from UI handle their own errors
**Why:** An exception thrown from an `onPressed` future is never caught. It crashes or is lost.
**MUST:** Public controller methods catch expected failures, update state, and return a result (`bool` or a sealed result).

✅ Correct:
```dart
// controller
Future<bool> save(Order order) async {
  try {
    await _repository.save(order);
    return true;
  } on AppFailure catch (e) {
    _saveErrorCode = e.code;
    _notify();
    return false;
  }
}

// screen
onPressed: () async {
  final ok = await context.read<OrdersController>().save(order);
  if (!context.mounted || !ok) return;
  Navigator.of(context).pop();
}
```

❌ Wrong:
```dart
onPressed: () => context.read<OrdersController>().save(order), // save() throws, nobody catches
```

### E4: Dispose what you create
| You create | You must |
|---|---|
| `StreamSubscription` | `cancel()` in `dispose()` |
| `TextEditingController`, `ScrollController`, `FocusNode`, `TabController` | `dispose()` |
| `AnimationController` | `dispose()` |
| `Timer` | `cancel()` |

### E5: No silently dropped futures
**MUST:** `await` a future, or wrap it in `unawaited(...)` (from `dart:async`) only when the called method already handles its own errors.

✅ Correct:
```dart
unawaited(_analytics.logOpen()); // logOpen catches its own errors
```

❌ Wrong:
```dart
_repository.syncAll(); // future dropped: errors vanish, order of work is unknown
```

<!-- marker: RULE-ASYNC-V1 -->