---
trigger: glob
globs: test/**/*.dart
description: How to write tests, fakes, and what never to do to a failing test.
---

# Testing

Index:
- T1 Mirror paths
- T2 Fake repositories, never real Firebase
- T3 Test names describe behaviour
- T4 Cover happy, empty, error and guard cases
- T5 Bug fix starts with a failing test
- T6 Never weaken a test

### T1: Mirror paths
**MUST:** `lib/features/orders/presentation/controllers/orders_controller.dart` is tested in `test/features/orders/presentation/controllers/orders_controller_test.dart`.

### T2: Fake repositories, never real Firebase
**Why:** Real Firebase makes tests slow, flaky, and can change real data.

✅ Correct:
```dart
class FakeOrdersRepository implements OrdersRepository {
  final saved = <Order>[];
  final stream = StreamController<List<Order>>.broadcast();
  Object? saveError;

  @override
  Stream<List<Order>> watchOrders(String uid) => stream.stream;

  @override
  Future<void> save(Order order) async {
    final error = saveError;
    if (error != null) throw error;
    saved.add(order);
  }
}
```

❌ Wrong:
```dart
setUpAll(() async {
  await Firebase.initializeApp();
});
```

Use `fake_cloud_firestore` or `firebase_auth_mocks` only if they are already in dev_dependencies.

### T3: Test names describe behaviour
✅ `test('save returns false and keeps the error code when the repository fails', ...)`
❌ `test('test 1', ...)`

### T4: Cover the important cases
For each controller: happy path, empty state, error path (repository throws or stream errors), and guards (empty input, double submit).

✅ Correct:
```dart
test('placeOrder ignores a second call while the first is saving', () async {
  final first = controller.placeOrder();
  final second = await controller.placeOrder();
  expect(second, isFalse);
  expect(await first, isTrue);
  expect(repo.placedCount, 1);
});
```

### T5: Bug fix starts with a failing test
**MUST:** Write the test that reproduces the bug, run it, and show it FAILS for the right reason. Then fix the code and show it passes.

### T6: Never weaken a test
**Why:** Changing the test to match broken code hides the bug. This is the most dangerous form of hallucination.

✅ Correct agent behaviour:
> "orders_controller_test fails: expected 3, actual 2. The duplicate check in the controller is wrong. I am fixing the controller."

❌ Wrong agent behaviour:
> "The test was failing, so I changed the expected value to 2. All tests pass now."

**MUST NOT:** delete a test, add `skip:`, loosen an `expect`, or comment out assertions. If you believe a test is wrong, explain why and ask the user.

<!-- marker: RULE-TESTING-V1 -->