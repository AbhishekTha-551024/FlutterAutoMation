---
trigger: glob
globs: lib/**/*.dart, test/**/*.dart
description: Deprecated or removed Flutter APIs and their current replacements.
---

# Modern Flutter APIs

The analyzer is the source of truth. If `dart analyze` reports `deprecated_member_use`, follow the replacement in its message. This table helps you write it right the first time.

| Old (deprecated or removed) | Use instead |
|---|---|
| `WillPopScope(onWillPop: ...)` | `PopScope(canPop: ..., onPopInvokedWithResult: (didPop, result) {...})` (`onPopInvoked` is deprecated too) |
| `MaterialStateProperty`, `MaterialState`, `MaterialStatePropertyAll` | `WidgetStateProperty`, `WidgetState`, `WidgetStatePropertyAll` |
| `color.withOpacity(0.5)` | `color.withValues(alpha: 0.5)` |
| `color.value`, `.red`, `.green`, `.blue`, `.alpha` | `color.toARGB32()`, `.r`, `.g`, `.b`, `.a` (doubles from 0 to 1) |
| `MediaQuery.of(context).textScaleFactor` | `MediaQuery.textScalerOf(context)` |
| `ColorScheme` `background` / `onBackground` | `surface` / `onSurface` |
| `ColorScheme.surfaceVariant` | `surfaceContainerHighest` |
| `ButtonBar` | `OverflowBar` |
| `RaisedButton`, `FlatButton`, `OutlineButton` | `ElevatedButton`, `TextButton`, `OutlinedButton` |
| `Scaffold.of(context).showSnackBar` | `ScaffoldMessenger.of(context).showSnackBar` |
| `TextTheme.headline1` … `headline6` | `displayLarge`, `displayMedium`, `displaySmall`, `headlineMedium`, `headlineSmall`, `titleLarge` |
| `subtitle1`, `subtitle2`, `bodyText1`, `bodyText2` | `titleMedium`, `titleSmall`, `bodyLarge`, `bodyMedium` |
| `caption`, `button`, `overline` | `bodySmall`, `labelLarge`, `labelSmall` |
| `DragTarget` `onWillAccept`, `onAccept` | `onWillAcceptWithDetails`, `onAcceptWithDetails` |
| `window` (from `dart:ui`) | `View.of(context)` or `PlatformDispatcher.instance` |

**Prefer:** `MediaQuery.sizeOf(context)`, `MediaQuery.paddingOf(context)` and similar over `MediaQuery.of(context).size`. They rebuild only when that value changes.

If you are not sure an API exists in this project's Flutter version, check it with a tool before using it.

<!-- marker: RULE-MODERN-V1 -->