# flutter_blocx 1.4.0

## Change
- Added `BlocxFormWidgetState.initOnMount` (default `true`) to let responsive child layouts skip automatic `BlocxFormEventInit` when a responsive manager owns initialization.
- Added `BlocxCollectionWidgetState.externalSearchController` (default `null`) so responsive child layouts borrow a manager-owned search controller and dispose only controllers they create.
- Bumped `blocx_core` constraint to `^1.3.2`.

## Regression evidence
- Added 3-class responsive manager tests (`Mobile -> Tablet -> Windows -> Mobile`) in `test/form/form_widget_hydration_test.dart` and `test/widgets/composable_views_and_di_test.dart`.
- Both RM tests reproduced failures on 1.3.0 before adding these hooks (`initCalls` mismatch on form; empty `''` search controller on collection).
- Local pair verification passed against `blocx_core 1.3.2` via disposable `pubspec_overrides.yaml` (never committed): `flutter analyze` (0 issues) and all 88 tests.

## Release verification
- Resolve `blocx_core 1.3.2` from pub.dev with zero overrides, run CI matrix, verify tag `v1.4.0`, and confirm hosted package on pub.dev.
