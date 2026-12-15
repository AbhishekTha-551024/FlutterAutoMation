# Project decisions (binding for AI agents)

Entries marked [FILL] are NOT decided yet. Entries marked [CONFIRM] are a proposal.
For both: do not assume. Ask the user before writing code that depends on them.

Format: - date | Decision: ... | Why: ... | Rejected: ...

## Architecture
- 2026-12-15 | Decision: State management is provider with ChangeNotifier controllers in presentation/controllers/ | Why: team standard, simple | Rejected: Riverpod, Bloc, GetX (do not add them)
- 2026-12-15 | Decision: Feature-first layout lib/features/<feature>/{domain,data,presentation} | Why: features stay independent | Rejected: layer-first lib/{models,screens,services}
- 2026-12-15 | Decision: Shared code lives in lib/core/; no utils/ or helpers/ folders | Why: no grab-bag folders
- 2026-12-15 | Decision: Composition root is lib/app/ (MultiProvider with repositories) | Why: one place to wire dependencies
- 2026-12-15 | Decision: Navigation = [FILL: Navigator with named routes / go_router] | Why: [FILL]

## Backend (Firebase)
- 2026-12-15 | Decision: Backend is Firebase; Firebase packages are imported only in data/ and core/ | Why: testable UI and controllers
- 2026-12-15 | Decision: Per-user data lives under users/{uid}/... in Firestore | Why: one simple security rule per user | [CONFIRM]
- 2026-12-15 | Decision: Errors from Firebase become AppFailure(code) (lib/core/errors/app_failure.dart); UI maps code to message | Why: no raw exception text for users
- 2026-12-15 | Decision: Dates are stored as Firestore Timestamp and converted to DateTime in models | Why: correct ordering and time zones
- 2026-12-15 | Decision: AI agents use the DEV Firebase project only: [FILL: dev project id] | Why: never touch production data
- 2026-12-15 | Decision: Images are stored in Firebase Storage at [FILL: e.g. users/{uid}/products/{productId}.jpg] | Why: [FILL]

## Data rules
- 2026-12-15 | Decision: Money is stored as int in the smallest unit (paise: ₹10.50 → 1050), never double | Why: double rounding errors in totals | Rejected: double | [CONFIRM]
- 2026-12-15 | Decision: Enum values stored in Firestore as lowercase strings (e.g. "pending") | Why: readable data, safe parsing | [CONFIRM]

## Quality
- 2026-12-15 | Decision: Tests use hand-written fakes of domain repositories; no real Firebase in unit/widget tests | Why: fast, reliable tests
- 2026-12-15 | Decision: test/ mirrors lib/ exactly | Why: related tests are easy to find
- 2026-12-15 | Decision: New dependencies need user approval after checking pub.dev | Why: no invented or abandoned packages

## Product
- 2026-12-15 | Decision: Target platforms = [FILL: Android / iOS / Web] | Why: [FILL]
- 2026-12-15 | Decision: Minimum Android SDK = [FILL], minimum iOS = [FILL] | Why: [FILL]
- 2026-12-15 | Decision: App languages = [FILL: English only / English + Hindi] | Why: [FILL]
- 2026-12-15 | Decision: Design system / theme = [FILL: Material 3 default / custom theme in lib/app/theme.dart] | Why: [FILL]