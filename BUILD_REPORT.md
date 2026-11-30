# Phase 0 build report - Scaffold

Session 1, 30 Nov 2026. Written to the format required by spec Section 15.

## What was built

**Repo instruction files** (verbatim from Appendices A, B and C, then kept current):

- `AGENTS.md`, `rules.md`, `DECISIONS.md`. DECISIONS.md carries the appendix table unchanged plus a
  session log with D-016 to D-021 for the choices this phase had to make.

**Structure** (spec Section 11):

```
lib/
  main.dart                      composition only
  app/
    app.dart                     MaterialApp, theme wiring, toast host mount
    app_shell.dart               four bottom-navigation destinations
    router.dart                  closed route inventory + route table
    theme/app_colors.dart        palette, radii, spacing, durations
    theme/app_theme.dart         the one theme
  core/
    errors/app_error_code.dart   catalogue of 11 named errors with user copy and log detail
    errors/app_failure.dart      failure type that carries a catalogue code
    logging/app_log.dart         local logging, every shown error logged by code
    flags/feature_flags.dart     the single flag file (empty by design)
  shared/
    toast/toast_message.dart     message model with optional Undo action
    toast/toast_queue.dart       the one toast system (Riverpod notifier)
    toast/toast_host.dart       host mounted above the navigator
    widgets/phase_placeholder.dart  renders not-yet-built destinations
  features/                      home, library, trace, lessons, outline, gallery,
                                 paywall, settings, content (folders only, later phases)
assets/                          templates, lessons, voice, icons (folders only) + fonts/Inter
test/                            mirrors lib/: app, core/errors, shared/toast
integration_test/                empty until flows A-F are built
.github/workflows/ci.yml         analyze + test on the pinned Flutter version
```

**Pinned toolchain and packages** (rules.md section 5): Flutter 3.47.7 stable, Dart 3.13.5, exact `sdk`
and `flutter` constraints in `pubspec.yaml`, `flutter_riverpod` 3.5.0, `flutter_lints` 6.0.0, lockfile
committed. No other dependency is present.

**Theme** (spec Section 13): charcoal scaffolding with warm paper content areas, one pencil-amber accent,
Inter bundled as a variable font with its OFL licence, a single radius and spacing scale.

**Routing**: one route table covering the complete Section 3 inventory (home, settings, template detail,
trace session, lesson player, outline studio, paywall), unknown routes resolving to a placeholder instead
of dead ending. No deep links, no routing package (D-018).

**Toast system**: one queue and one host, success/error/info kinds, an action slot used by Undo, a
three-toast cap, auto-dismiss (4 s, 6 s for errors), and a `runAction` path that fires then closes.
Features will call it; none may build their own.

**Error catalogue**: all eleven named v1 errors, each with title, what happened, what it means, what to do,
and a log detail string, each with a stable `PP-AREA-NNN` code.

**CI**: GitHub Actions workflow running `flutter pub get`, `flutter analyze`, `flutter test` on Flutter
3.47.7.

## What was tested, and how

| Check | Command | Result |
|---|---|---|
| Static analysis | `flutter analyze` | clean, no issues |
| Test suite | `flutter test` | 16 passed, 0 failed |
| App boot (widget test) | included above | shell renders, four destinations present, tab switch works |
| Toast behaviour | included above | queue cap, dismiss, Undo, auto-dismiss, host rendering |
| Error catalogue integrity | included above | all 11 codes present, all fields non-empty, no em dashes, no generic failure text, unique codes |
| Route table | included above | every named route resolves, unknown route resolves |

Not run in this phase: any device or emulator test, camera, billing, storage, integration flows A-F,
and the CI workflow itself (the file is in place; it has not executed on a hosted runner yet).

## What failed, and what was done about it

- `flutter pub get` accepted the exact SDK pins on first run; Flutter then appended `exclude` paths for
  `build/` and platform folders to `analysis_options.yaml`, which was kept.
- One analyzer finding (`prefer_const_constructors` on the snack bar theme) was fixed in the theme.
- One test assertion failed: the code-format test allowed 3 to 4 letter areas while `PP-DB-001` uses two.
  The assertion was corrected to 2 to 4. The catalogue code was not renamed to fit the test.

## Shared utilities created

`ToastQueue` + `ToastHost` + `ToastMessage` (one feedback path), `AppErrorCode` + `AppErrorDefinition` +
`AppFailure` (one error path), `AppLog` (one logging path), `AppTheme` + `AppColors` tokens (one visual
system), `AppRouter` + `AppRoutes` (one navigation path), `FeatureFlags` (one flag file).

## Duplications found and removed

The earlier scaffold from the superseded specification was deleted before this phase began: its models,
procedural template art, trace session controller and preferences store were removed so the repo contains
exactly one architecture. Nothing from it was carried forward.

## Open decisions surfaced

- OD-5 (application ID and Play title confirmation) is untouched and is now the only release-blocking open
  decision for configuration work; the scaffold keeps `com.pencilpilot.pencilpilot` and does not treat it
  as final (D-020).
- OD-1, OD-2, OD-3, OD-4 and OD-6 remain open and untouched by this phase.

## Review pass (same session)

A second read of the scaffold removed what it was not using. Net: 21 files touched, one file deleted
(`lib/core/flags/feature_flags.dart`), 16 tests still passing and analyze still clean.

- Deleted the dead `AppRoot` widget and the empty feature-flag file.
- Router now uses `MaterialApp.routes` with `onUnknownRoute`; the duplicate route list, the builders map
  and the `onGenerateRoute` lookup are gone, and `PhasePlaceholder` lost its `asRoute` flag because the
  router composes the scaffold.
- `AppShell` uses a record list instead of a private destination class.
- Toasts expose success and error only, with the neutral kind and `clear` removed; the host no longer
  applies the bottom inset twice.
- Theme keeps only the blocks the scaffold renders; the SnackBar theme went because it contradicts the
  one-toast rule. The card block stays by riv's direction (D-028), with `AppRadii.card` and
  `AppColors.line` kept and a theme test guarding them, so the library and gallery grids inherit one card
  style rather than restyling their own.
- Card spacing is defined with the shape (D-032): `AppSpacing.gridGap` and `AppSpacing.cardPadding` in the
  token file, and `AppCard` in `lib/shared/widgets/` applies the padding, the themed shape and the
  optional tap. Covered by `test/shared/widgets/app_card_test.dart`.
- Design tokens trimmed to the ones referenced; the obsolete `missing_return` analyzer entry removed;
  empty asset declarations removed so no `.gitkeep` files are bundled.
- Test harness for toasts extracted to `test/support/`; the route test now opens every route instead of
  asserting a copy of its own constants.

## Phase 1, in progress - Trace Session state (camera-free half)

Built without a device, so it can be proven now and wired to the camera later.

| Item | Detail |
|---|---|
| `lib/features/trace/state/trace_session_state.dart` | Immutable overlay state: offset, scale, rotation, flip, opacity, lock, grid. All arithmetic is pure functions on the state, so it is testable with no widget tree. |
| `lib/features/trace/state/trace_session_controller.dart` | The one owning Riverpod notifier, delegating every gesture to the state. No camera plugin, no widget, no storage. |

Behaviour encoded: pan accumulates; zoom multiplies and clamps to 0.3 to 4.0; rotation accumulates; flip toggles; opacity clamps to 0.05 to 1.0; lock refuses pan, scale, rotation, flip and reset while leaving opacity and grid available; reset clears placement and opacity and keeps the grid preference; one `applyGesture` call applies pan, scale and rotation together.

| `lib/features/trace/widgets/trace_stage.dart` | Backdrop plus a clipped overlay, with the backdrop as a parameter so a stand-in replaces the camera. |
| `lib/features/trace/widgets/trace_overlay.dart` | Applies translate, then rotate, then scale about the centre, plus opacity, horizontal flip and the optional thirds grid. |
| `lib/features/trace/widgets/trace_gesture_layer.dart` | Gesture detector that exists only while unlocked and forwards pan, scale and rotation deltas to the controller. Double tap resets. |
| `lib/features/trace/widgets/trace_grid.dart` | Thirds guides, ignored by the pointer. |

Tests: 45 cases across `test/features/trace/`: state arithmetic, lock gating, reset and value semantics; the
controller through a real provider scope; nine overlay tests that assert the rendered rect for pan, scale,
rotation and the translate-outside-scale order; and ten gesture tests for drag, pinch in and out, the clamp
boundary, rotation, double-tap reset, locked input and the layer holding no state of its own. Suite total 66
passing, analyze clean.

Planning artifacts for the device half: `PHASE_1_CAMERA_SPIKE.md` (14 test rows covering preview, torch,
zoom, focus, lifecycle, permissions, sustained use, keep-screen-on and low light) and
`TRACE_SESSION_CONTRACT.md` (the state the controller must own, its commands, its invariants and the
`CameraPort` boundary). No camera or image package is in `pubspec.yaml` (D-034).

Still open in this phase: camera spike on a real mid-range device, the overlay widget and gesture layer, torch and zoom, keep-screen-on, capture, session resume. Session state is deliberately not serialised yet (D-031).

## Web target

The web build is a development and preview convenience, not a v1 shipping target (Android first, D-003). It
rendered correctly but the page was white until Flutter painted, which read as a broken app during the slow
debug boot. `web/index.html` now paints a charcoal boot shell with the wordmark and a spinner, `web/flutter_bootstrap.js` removes it on the engine's first frame (with a fallback timer), and the page and
manifest carry the product name and charcoal colours instead of the template defaults (D-038, D-039).

Checked: `flutter build web --release` succeeds, the served page renders the shell app, and the built
`index.html` and `flutter_bootstrap.js` contain the shell and the first-frame listener.

## Phase gate status

Phase 0's deliverables are present and its checks pass. Per rules.md section 10 this is reported as what
it is: analyze clean and 16 tests passing, not a device-verified phase.
