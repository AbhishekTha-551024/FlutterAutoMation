---
trigger: glob
globs: lib/**/*.dart
description: Feature-first folder layout and layer boundaries.
---

# Architecture: feature-first

Index:
- A1 Folder layout
- A2 Layer direction (presentation → domain ← data)
- A3 Features do not import each other's internals
- A4 One public class per file, no grab-bag folders

### A1: Folder layout
```
lib/
  main.dart              bootstrap only
  app/                   App widget, MultiProvider composition root, router, theme
  core/                  code shared by 2+ features (errors, shared widgets, constants)
  features/<feature>/
    domain/
      entities/          plain immutable Dart classes (no Flutter, no Firebase)
      repositories/      abstract interface class <X>Repository
    data/
      models/            Firestore DTOs: fromFirestore / toFirestore
      repositories/      Firestore<X>Repository implements <X>Repository
    presentation/
      controllers/       ChangeNotifier controllers
      screens/           one screen per file
      widgets/           widgets used only by this feature
test/                    mirrors lib/ exactly
```

### A2: Layer direction
**Why:** If UI talks to Firebase directly, nothing can be tested and the backend cannot change.
**MUST:** presentation imports domain only. data implements domain. domain imports neither Flutter nor Firebase.

✅ Correct:
```dart
// lib/features/orders/presentation/screens/orders_screen.dart
import 'package:provider/provider.dart';
import '../controllers/orders_controller.dart';
```

❌ Wrong:
```dart
// lib/features/orders/presentation/screens/orders_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/firestore_orders_repository.dart';
```
→ Presentation imports data/ and Firebase. The layer wall is broken.

**Check:** Any `package:cloud_firestore`, `package:firebase_auth` or `/data/` import inside `presentation/` is a violation.

### A3: Features do not import each other's internals
**Why:** If orders imports profile's controller, changing profile breaks orders.
**MUST:** Code needed by two features moves to `core/`.

✅ Correct:
```dart
import 'package:my_app/core/auth/current_user.dart';
```

❌ Wrong:
```dart
import 'package:my_app/features/profile/presentation/controllers/profile_controller.dart';
```

### A4: One public class per file, named after it
**MUST:** `OrderTile` lives in `order_tile.dart`. No `utils/`, `helpers/`, `common/` or `misc/` folders. Name a file by what it is.

<!-- marker: RULE-ARCH-V1 -->