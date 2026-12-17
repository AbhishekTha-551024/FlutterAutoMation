---
trigger: glob
globs: lib/**/*.dart, test/**/*.dart
description: How to use provider and ChangeNotifier controllers correctly.
---

# Provider usage

Index:
- R1 Create controllers with `create:`, not `.value`
- R2 `watch`/`select` in build, `read` in callbacks
- R3 `select` for narrow rebuilds
- R4 `mounted` check after `await`
- R5 Screen state is a sealed class
- R6 Safe dispose in controllers

### R1: Create controllers with `create:`
**Why:** `create:` builds the object once and disposes it automatically.
**MUST:** A new ChangeNotifier is always provided with `create:`. Use `.value` only for an object that already exists.

✅ Correct:
```dart
ChangeNotifierProvider(
  create: (context) => CartController(context.read<CartRepository>())..start(),
  child: const CartScreen(),
)
```

❌ Wrong:
```dart
ChangeNotifierProvider.value(
  value: CartController(context.read<CartRepository>()),
  child: const CartScreen(),
)
```
→ A new controller is made on every rebuild, and the old one is never disposed (memory leak).

**Exception:** In tests, or for an existing list item, `.value` with an existing instance is correct.

### R2: `watch`/`select` in build, `read` in callbacks
**Why:** `watch` subscribes the widget. Calling it outside build trips a provider assertion.
**MUST:** Inside `onPressed`, `onTap`, `onChanged`, `initState` or any async function, use only `context.read<T>()`.

✅ Correct:
```dart
ElevatedButton(
  onPressed: () => context.read<CartController>().add(item),
  child: const Text('Add'),
)
```

❌ Wrong:
```dart
ElevatedButton(
  onPressed: () => context.watch<CartController>().add(item),
  child: const Text('Add'),
)
```

### R3: `select` for narrow rebuilds
**Why:** `watch` rebuilds on every change of the controller, which makes screens slow.
**MUST:** If a widget needs one field, use `context.select`.

✅ Correct:
```dart
final count = context.select<CartController, int>((c) => c.itemCount);
return Badge(label: Text('$count'), child: const Icon(Icons.shopping_cart));
```

❌ Wrong:
```dart
final cart = context.watch<CartController>();
return Badge(label: Text('${cart.itemCount}'), child: const Icon(Icons.shopping_cart));
```
→ The badge rebuilds when the address or total changes too.

### R4: `mounted` check after `await`
**Why:** The user can leave the screen during an `await`. Using `context` after that crashes.
**MUST:** After every `await` in a widget, `if (!context.mounted) return;` before using `context`. Or capture `Navigator.of(context)` / `ScaffoldMessenger.of(context)` before the `await`.

✅ Correct:
```dart
onPressed: () async {
  final ok = await context.read<AuthController>().signIn(email, password);
  if (!context.mounted) return;
  if (ok) Navigator.of(context).pushReplacementNamed('/home');
}
```

❌ Wrong:
```dart
onPressed: () async {
  await context.read<AuthController>().signIn(email, password);
  Navigator.of(context).pushReplacementNamed('/home');
}
```
→ Crashes if the screen closed. Also navigates even when sign-in failed.

**Check:** lint `use_build_context_synchronously`.

### R5: Screen state is a sealed class
**Why:** Separate booleans allow impossible states like "loading and error at the same time".
**MUST:** Model loading / data / error as a `sealed class`. Render it with an exhaustive `switch`.

✅ Correct:
```dart
sealed class OrdersState {
  const OrdersState();
}

class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

class OrdersLoaded extends OrdersState {
  const OrdersLoaded(this.orders);
  final List<Order> orders;
}

class OrdersError extends OrdersState {
  const OrdersError(this.code);
  final String code;
}

// In the screen:
return switch (state) {
  OrdersLoading() => const Center(child: CircularProgressIndicator()),
  OrdersError(:final code) => Center(child: Text(messageForCode(code))),
  OrdersLoaded(:final orders) when orders.isEmpty => const Center(child: Text('No orders yet')),
  OrdersLoaded(:final orders) => OrdersList(orders: orders),
};
```

❌ Wrong:
```dart
bool isLoading = false;
String? error;
List<Order>? orders;
```
→ `isLoading` and `error` can both be set, and `orders!` crashes.

### R6: Safe dispose in controllers
**Why:** Async work can finish after the screen is closed. `notifyListeners()` on a disposed ChangeNotifier throws.
**MUST:** Keep a `_disposed` flag, notify only when not disposed, and cancel subscriptions in `dispose()`.

✅ Correct:
```dart
class OrdersController extends ChangeNotifier {
  StreamSubscription<List<Order>>? _subscription;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
```

❌ Wrong:
```dart
Future<void> load() async {
  _orders = await _repository.fetch();
  notifyListeners(); // throws if the screen was closed during fetch
}
```

**General:** Controllers and repositories never take or store a `BuildContext`. Never create a ChangeNotifier inside `build()`. Never call `notifyListeners()` during `build()`.

<!-- marker: RULE-PROVIDER-V1 -->