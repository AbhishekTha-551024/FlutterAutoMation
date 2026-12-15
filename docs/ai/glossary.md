# Glossary (use these exact names in code)

Use the "Code name" exactly. Never invent synonyms from the "NOT" column.
If a term you need is missing here, ask the user instead of making a name up.

| Term | Meaning in this app | Code name | NOT |
|---|---|---|---|
| User | A signed-in person (Firebase Auth) | `AppUser`, uid from FirebaseAuth | not "Customer" in code unless listed below |
| Failure | An expected error with a stable code | `AppFailure(code)` | not "AppException", not "ErrorModel" |
| Controller | ChangeNotifier that owns a screen's state | `<Thing>Controller` | not "ViewModel", not "Bloc", not "Provider" |
| [FILL] Order | [FILL: e.g. a placed purchase after checkout] | [FILL: `Order`, collection `orders`] | [FILL: not a cart, not "Purchase"] |
| [FILL] Cart | [FILL: e.g. items before checkout, local only] | [FILL: `CartController`] | [FILL: not stored in Firestore] |
| [FILL] Product | [FILL] | [FILL: `Product`, collection `products`] | [FILL: not "Item"] |
| [FILL] Seller | [FILL] | [FILL] | [FILL: not "Vendor", not "Merchant"] |
| [FILL] Status | [FILL: e.g. order status flow] | [FILL: `OrderStatus` enum] | [FILL: only the values listed below] |

## Enums (exact values, in order)
- [FILL] OrderStatus: pending → packed → shipped → delivered | cancelled

## Firestore paths (exact)
- users/{uid}
- [FILL] users/{uid}/orders/{orderId}
- [FILL] products/{productId}

## Firestore field names (exact, per collection)
- [FILL] orders: id (doc id), items, totalPaise, status, createdAt, deliveryAddress { line1, city, pincode }