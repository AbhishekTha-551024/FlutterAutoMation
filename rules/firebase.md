---
trigger: glob
globs: lib/**/*.dart, firestore.rules, storage.rules, firebase.json
description: Firebase usage, Firestore parsing, error mapping and security rules.
---

# Firebase

Index:
- F1 Firebase only in data/ (and core/ services)
- F2 Parse Firestore data defensively
- F3 Map FirebaseException to AppFailure(code)
- F4 serverTimestamp is null locally at first
- F5 New collection = firestore.rules change
- F6 Generated and config files are not yours

### F1: Firebase only in data/
**Why:** Firebase in widgets cannot be tested and spreads logic across screens.
**MUST:** Only `features/*/data/` and `core/` import `cloud_firestore`, `firebase_auth`, `firebase_storage`. Repositories return domain entities, never `DocumentSnapshot`, `QuerySnapshot` or raw `Map`.

✅ Correct:
```dart
class FirestoreOrdersRepository implements OrdersRepository {
  FirestoreOrdersRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      _db.collection('users').doc(uid).collection('orders');

  @override
  Stream<List<Order>> watchOrders(String uid) => _orders(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => OrderModel.fromFirestore(d).toEntity()).toList());
}
```

❌ Wrong:
```dart
// inside a screen
StreamBuilder(
  stream: FirebaseFirestore.instance.collection('orders').snapshots(),
  builder: (context, snapshot) => ...,
)
```

### F2: Parse Firestore data defensively
**Why:** Any field can be missing or have another type (old documents, manual edits). One bad document must not crash the whole list.
**MUST:** Read every field with a type check and a default. Convert `Timestamp` to `DateTime` in the model.

✅ Correct:
```dart
factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  final created = data['createdAt'];
  return OrderModel(
    id: doc.id,
    totalPaise: (data['totalPaise'] as num?)?.toInt() ?? 0,
    status: data['status'] as String? ?? 'pending',
    createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
  );
}
```

❌ Wrong:
```dart
factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
  return OrderModel(
    id: doc.id,
    totalPaise: doc['totalPaise'],
    status: doc['status'],
    createdAt: doc['createdAt'].toDate(),
  );
}
```
→ `doc['field']` throws when the field is missing. A wrong type crashes too.

**Field names:** Never guess a field name. Check `docs/ai/glossary.md` or read one real document from the DEV project.

### F3: Map FirebaseException to AppFailure(code)
**Why:** Users must never see `[cloud_firestore/permission-denied] ...`. The UI needs a stable code to choose a message.
**MUST:** Catch `FirebaseException` / `FirebaseAuthException` in data/ and throw `AppFailure(e.code)`. The UI maps the code to a message.

✅ Correct:
```dart
// data/
try {
  await _orders(uid).add(model.toFirestore());
} on FirebaseException catch (e) {
  throw AppFailure(e.code);
}

// presentation/
String messageForCode(String code) => switch (code) {
  'permission-denied' => 'You do not have permission to do this.',
  'unavailable' => 'No connection. Please try again.',
  _ => 'Something went wrong. Please try again.',
};
```

❌ Wrong:
```dart
try {
  await FirebaseFirestore.instance.collection('orders').add(data);
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
}
```

### F4: serverTimestamp is null locally at first
**Why:** With `FieldValue.serverTimestamp()`, the local snapshot sees `null` until the server confirms.
**MUST:** The model handles a missing or null timestamp (see F2). Never `!` a timestamp field.

### F5: New collection = firestore.rules change
**Why:** Without rules, data is either blocked for everyone or open to everyone.
**MUST:** A new collection or access pattern updates `firestore.rules` in the same change. Explain the rule to the user. Never widen an existing rule silently.

✅ Correct:
```
match /users/{uid}/orders/{orderId} {
  allow read, write: if request.auth != null && request.auth.uid == uid;
}
```

❌ Wrong:
```
match /{document=**} {
  allow read, write: if true;
}
```
→ Anyone on the internet can read and delete all data.

**Check:** Validate with Firebase MCP `firebase_validate_security_rules`. `firebase deploy` is always the user's decision.

### F6: Generated and config files are not yours
**MUST:** Never edit `firebase_options.dart`, `google-services.json` or `GoogleService-Info.plist`. To change them, ask the user to run `flutterfire configure`.

<!-- marker: RULE-FIREBASE-V1 -->