---
trigger: glob
globs: lib/**/presentation/**/*.dart
description: Forms, validation, text controllers and submit buttons.
---

# Forms

Index:
- FM1 Form + GlobalKey + validator
- FM2 Dispose every TextEditingController and FocusNode
- FM3 No double submit
- FM4 Correct keyboard, action and autofill
- FM5 Validators are pure, testable functions

### FM1: Form + GlobalKey + validator
**Why:** Manual `if (email.isEmpty)` checks get scattered and miss fields.

✅ Correct:
```dart
final _formKey = GlobalKey<FormState>();

Form(
  key: _formKey,
  child: Column(
    children: [
      TextFormField(controller: _email, validator: Validators.email),
      TextFormField(controller: _password, validator: Validators.password, obscureText: true),
    ],
  ),
);

Future<void> _submit() async {
  if (!_formKey.currentState!.validate()) return;
  // ...
}
```

❌ Wrong:
```dart
onPressed: () {
  if (_email.text.isEmpty) return;
  login(_email.text, _password.text);
}
```

### FM2: Dispose every TextEditingController and FocusNode
**Why:** Undisposed controllers leak memory every time the screen opens.
**MUST:** Controllers live in a `State` and are disposed in `dispose()`. Never create a `TextEditingController` inside `build()`.

✅ Correct:
```dart
class _LoginFormState extends State<LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }
}
```

❌ Wrong:
```dart
@override
Widget build(BuildContext context) {
  final email = TextEditingController(); // new controller every rebuild, never disposed
  return TextField(controller: email);
}
```

### FM3: No double submit
**Why:** A double tap creates two orders or two accounts.
**MUST:** The button is disabled while saving, and the controller method ignores calls while busy.

✅ Correct:
```dart
// screen
final isSaving = context.select<CheckoutController, bool>((c) => c.isSaving);
FilledButton(
  onPressed: isSaving ? null : _submit,
  child: isSaving
      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
      : const Text('Place order'),
);

// controller
Future<bool> placeOrder() async {
  if (_isSaving) return false;
  _isSaving = true;
  _notify();
  try {
    await _repository.placeOrder(_cart);
    return true;
  } on AppFailure catch (e) {
    _errorCode = e.code;
    return false;
  } finally {
    _isSaving = false;
    _notify();
  }
}
```

❌ Wrong:
```dart
FilledButton(onPressed: _submit, child: const Text('Place order'))
```

### FM4: Correct keyboard, action and autofill
✅ Correct:
```dart
TextFormField(
  controller: _email,
  keyboardType: TextInputType.emailAddress,
  textInputAction: TextInputAction.next,
  autofillHints: const [AutofillHints.email],
  validator: Validators.email,
)
```

❌ Wrong:
```dart
TextFormField(controller: _email) // default keyboard, no "next", no autofill
```

| Field | keyboardType | autofillHints |
|---|---|---|
| Email | `TextInputType.emailAddress` | `AutofillHints.email` |
| Phone | `TextInputType.phone` | `AutofillHints.telephoneNumber` |
| Password | `TextInputType.visiblePassword` + `obscureText: true` | `AutofillHints.password` |
| Pincode | `TextInputType.number` | `AutofillHints.postalCode` |

### FM5: Validators are pure, testable functions
**MUST:** Put validators in one place (for example `lib/core/validation/validators.dart`), with no `BuildContext`. If the app has localization, return messages through it.

✅ Correct:
```dart
abstract final class Validators {
  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'Use at least 8 characters';
    return null;
  }
}
```

❌ Wrong:
```dart
validator: (v) => v!.contains('@') ? null : 'bad', // copied into every screen, crashes on null
```

<!-- marker: RULE-FORMS-V1 -->