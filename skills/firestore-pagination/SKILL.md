---
name: firestore-pagination
description: How to paginate Firestore lists (infinite scroll, load more) with provider in this app, using cursors. Use when a list can grow past ~50 documents or the user asks for pagination, infinite scroll or "load more".
disable-slash-command: true
---

# Firestore pagination (cursor-based)

## Rule of thumb
Use `orderBy` + `limit` + `startAfterDocument`. Never load a whole collection. Never paginate by index offset.

## ✅ Repository (data/)
```dart
class OrdersPage {
  const OrdersPage(this.orders, this.cursor, {required this.hasMore});
  final List<Order> orders;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool hasMore;
}

Future<OrdersPage> fetchPage(
  String uid, {
  DocumentSnapshot<Map<String, dynamic>>? after,
  int pageSize = 20,
}) async {
  try {
    var query = _orders(uid).orderBy('createdAt', descending: true).limit(pageSize);
    if (after != null) query = query.startAfterDocument(after);
    final snap = await query.get();
    return OrdersPage(
      snap.docs.map((d) => OrderModel.fromFirestore(d).toEntity()).toList(),
      snap.docs.isEmpty ? after : snap.docs.last,
      hasMore: snap.docs.length == pageSize,
    );
  } on FirebaseException catch (e) {
    throw AppFailure(e.code);
  }
}
```
Note: `DocumentSnapshot` is a Firestore type. If the domain interface must stay Firebase-free, wrap the cursor in an opaque class defined in domain/ (e.g. `PageCursor` holding `Object? value`) and cast it back in data/.

## ✅ Controller guard (no double loading)
```dart
Future<void> loadMore() async {
  if (_isLoadingMore || !_hasMore) return;
  _isLoadingMore = true;
  _notify();
  try {
    final page = await _repository.fetchPage(_uid, after: _cursor);
    _orders.addAll(page.orders);
    _cursor = page.cursor;
    _hasMore = page.hasMore;
  } on AppFailure catch (e) {
    _loadMoreErrorCode = e.code;
  } finally {
    _isLoadingMore = false;
    _notify();
  }
}
```

## ✅ Trigger near the end of the list
```dart
ListView.builder(
  itemCount: orders.length + (hasMore ? 1 : 0),
  itemBuilder: (context, i) {
    if (i == orders.length) {
      context.read<OrdersController>().loadMore(); // guarded inside the controller
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return OrderTile(order: orders[i]);
  },
)
```

## ❌ Wrong
```dart
final all = await _orders(uid).get(); // every document = every read billed, slow screen
```
```dart
Future<void> loadMore() async {
  final page = await _repository.fetchPage(_uid, after: _cursor); // no guard: duplicates on fast scroll
  _orders.addAll(page.orders);
  notifyListeners();
}
```

## Checklist before done
- [ ] Query has orderBy + limit
- [ ] orderBy plus where on different fields → a composite index is needed: tell the user
- [ ] loadMore is guarded against double calls and stops when hasMore is false
- [ ] Errors become AppFailure(code)
- [ ] Test: two pages load in order, no duplicates, second call while loading is ignored