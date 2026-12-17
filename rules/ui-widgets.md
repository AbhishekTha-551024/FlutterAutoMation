---
trigger: glob
globs: lib/**/presentation/**/*.dart, lib/app/**/*.dart, lib/core/widgets/**/*.dart
description: Widget composition, lists, theming and build() rules.
---

# UI and widgets

Index:
- U1 Extract widget classes, not _buildX() methods
- U2 Long lists use .builder
- U3 Colors and text styles come from Theme
- U4 No heavy work in build()
- U5 Responsive sizes, no device-specific numbers
- U6 Tap targets and semantics

### U1: Extract widget classes, not `_buildX()` methods
**Why:** A widget class can be `const` and rebuilds on its own. A method rebuilds with its whole parent.

✅ Correct:
```dart
class _OrderHeader extends StatelessWidget {
  const _OrderHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) =>
      Text(title, style: Theme.of(context).textTheme.titleLarge);
}
```

❌ Wrong:
```dart
Widget _buildHeader(String title) {
  return Text(title, style: const TextStyle(fontSize: 22));
}
```

### U2: Long lists use `.builder`
**Why:** `ListView(children: ...)` builds every item at once, even off-screen ones.

✅ Correct:
```dart
ListView.builder(
  itemCount: orders.length,
  itemBuilder: (context, i) => OrderTile(order: orders[i]),
)
```

❌ Wrong:
```dart
ListView(children: orders.map((o) => OrderTile(order: o)).toList())
```

### U3: Colors and text styles come from Theme
**Why:** Hardcoded colors break dark mode and make rebranding a 50-file change.

✅ Correct:
```dart
final scheme = Theme.of(context).colorScheme;
return Container(
  color: scheme.primaryContainer,
  child: Text('Paid', style: TextStyle(color: scheme.onPrimaryContainer)),
);
```

❌ Wrong:
```dart
return Container(
  color: const Color(0xFF2196F3),
  child: const Text('Paid', style: TextStyle(color: Colors.white)),
);
```

### U4: No heavy work in `build()`
**Why:** `build()` can run many times per second. Sorting or filtering there is slow, and `..sort()` mutates the controller's list.
**MUST:** Sort, filter and format in the controller, once, when data changes.

✅ Correct:
```dart
// controller
List<Order> get sortedOrders => _sortedOrders; // computed when data arrives
```

❌ Wrong:
```dart
@override
Widget build(BuildContext context) {
  final orders = context.watch<OrdersController>().orders
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  // ...
}
```

### U5: Responsive sizes
**Why:** Phones, tablets and web have different widths. Fixed sizes overflow.
**MUST:** Use `Expanded`, `Flexible`, `LayoutBuilder` or `MediaQuery.sizeOf(context)`. No fixed widths copied from one device (like `width: 375`).

✅ Correct:
```dart
LayoutBuilder(
  builder: (context, constraints) => constraints.maxWidth >= 600
      ? const OrdersTwoPane()
      : const OrdersSinglePane(),
)
```

❌ Wrong:
```dart
SizedBox(width: 375, child: OrdersList(orders: orders))
```

### U6: Tap targets and semantics
**MUST:** Tappable things are at least 48x48. Icon-only buttons have a `tooltip` (it is also read by screen readers). Prefer `IconButton`, `InkWell` with enough padding, or `ListTile` over a bare `GestureDetector` on a small icon.

✅ Correct:
```dart
IconButton(
  icon: const Icon(Icons.favorite_border),
  tooltip: 'Add to wishlist',
  onPressed: onToggle,
)
```

❌ Wrong:
```dart
GestureDetector(onTap: onToggle, child: const Icon(Icons.favorite_border, size: 16))
```

**Also:** Use `const` wherever possible (lint `prefer_const_constructors` checks it).

<!-- marker: RULE-UI-V1 -->