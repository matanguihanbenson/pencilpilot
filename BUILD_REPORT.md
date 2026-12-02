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

Tests: 46 cases across `test/features/trace/`: state arithmetic, lock gating, reset and value semantics; the
controller through a real provider scope; ten overlay tests that assert the rendered rect for pan, scale and
rotation, the translate-outside-scale and translate-outside-rotation order, a flip read through an off-centre
mark, and a grid that stays fixed while the overlay moves; and ten gesture tests for drag, pinch in and out,
the clamp boundary, rotation, double-tap reset, locked input, unlocking, and a controller reset reaching the
screen. Suite total 67 passing, analyze clean.

Planning artifacts for the device half: `PHASE_1_CAMERA_SPIKE.md` (14 test rows covering preview, torch,
zoom, focus, lifecycle, permissions, sustained use, keep-screen-on and low light) and
`TRACE_SESSION_CONTRACT.md` (the state the controller must own, its commands, its invariants and the
`CameraPort` boundary). No camera or image package is in `pubspec.yaml` (D-034).

Still open in this phase: camera spike on a real mid-range device, torch and zoom, keep-screen-on, capture,
session resume. Session state is deliberately not serialised yet (D-031).

### Phase 1 review pass - overlay and gesture layer

A later report against the spec caught one real defect: `TraceOverlay` listed the thirds grid first in its
stack, so the template painted over the guides, and at the default placement it covered none of them. The
grid is now the last child and paints above the template, matching the contract's "third grid over the
overlay". The regression test renders the stage to pixels through a `RepaintBoundary` in the harness, with an
opaque black template scaled past the third line, and requires guide colour on the line and black beside it;
a 0.5 opacity template would have shown either order, so opacity is set to 1 in the test. Confirmed to fail
with the old order and pass with the new one.

The test was then read again for copies of the geometry it was checking. Its probe was a literal 266 and its
zoom a literal 3, so moving the stage or the guides would have left it measuring nothing. The probe now
comes from the stage size and `thirdsGuideFractions`, the same constant the painter draws with, the zoom is
solved from that probe's position, and the test first asserts the probe sits under the template so it cannot
pass by seeing a line that was never covered. The guide's 0.32 alpha moved to `AppOpacities.guideLine` (D-042).
The harness keeps its `RepaintBoundary` and key, which the pixel read needs, and the two capture helpers
collapsed into `renderedRedAt` in `test/support/pixels.dart`, shared by the overlay and grid tests, so the
raw-byte plumbing and its imports are gone.

The guide alpha is now guarded the way the card tokens are (D-028): `test/features/trace/trace_grid_test.dart`
renders the grid over black and compares the guide against paper's own red channel at
`AppOpacities.guideLine`, reading the two columns the one-pixel line crosses so their sum is the token's
value however the engine splits coverage, with the channel read from `AppColors.paper` rather than repeated
as a literal. The probe comes from `thirdsGuideFractions`, so a painter that drew somewhere else would sum to
zero as well.
Setting the painter to a literal 0.5 fails it (123 against the token's 79), which is the drift the card guard
covers for `AppRadii.card` and `AppColors.line`.

Read back against `TRACE_SESSION_CONTRACT.md`. The four widgets needed no change: the stage's backdrop
parameter, the translate-rotate-scale composition, the locked layer building no detector and the grid taking
no pointer all match the contract, and nothing in them is unused. The tests did need work.

- Proved the remaining half of the order claim. Translation was only shown to sit outside scale; nothing
  showed it sits outside rotation, so `translate(offset), then rotate, then scale` was partly assumed. The
  new case rotates a quarter turn and pans 40px, which puts the template at 215,150 only if the pan stays in
  stage pixels (a pan rotated with the template would land at 175,190).
- Replaced the flip check that scanned ancestor `Transform` matrices for a negative x scale with one that
  renders an off-centre mark on the template and asserts it crosses to the other edge. The matrix scan
  asserted the shape of the implementation; the mark asserts what the user sees, and it is what the harness
  `template` parameter existed for and never used.
- Replaced the gesture test that re-pumped the stage and compared the session to itself, which could not fail
  for a widget that cached the transform. It now drags, then resets through the controller and asserts the
  rendered rect back at its start.
- Dropped a rotation bound of `pi` that a quarter-turn gesture cannot approach, and corrected a pan test name
  that claimed to show scaling while running at scale 1. The grid test now also pins the guide to the stage
  across a pan, so `TraceGrid` is proven to be a setting rather than part of the transform.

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

## Trace route wiring

`AppRoutes.traceSession` opened a placeholder, so the route inventory was complete but the trace screen did
not exist. It now builds `TraceScreen` (`lib/features/trace/trace_screen.dart`): an app bar titled with the
section 3 screen name, and the real `TraceStage` over a flat `AppColors.charcoalRaised` backdrop and a paper
block sized from `AppSizes.standInTemplate`.

The stand-in is deliberate, not a shortcut around the device half. The camera and template image are the two
stage parameters (D-040), so they drop into the screen when the spike picks a package; nothing in the overlay
changed for this. No product copy was written: the only text is the screen name the route already carried.
The stand-in footprint sits in the token file because it is a visual value, even though it will be deleted
with the stand-in (D-043).

`test/features/trace/trace_screen_test.dart` walks the real navigation path and asserts the route renders a
`TraceStage`, which a placeholder left in the route table would fail. Analyze clean, 70 tests passing.

Both this session's commits were authored as `matanguihanbenson <mark.up1109@gmail.com>` at riv's request,
and the code was pushed to the private GitHub remote recorded in D-044.

## Trace controls

The screen could render the overlay but nothing in the app could drive it: the lock, the grid and the opacity
existed only in the session state, reachable from tests and not from a user. `TraceControls`
(`lib/features/trace/widgets/trace_controls.dart`) is the bar under the stage: a lock toggle, a thirds-grid
toggle and an opacity slider, each forwarding to `TraceSessionController`.

All three are state the controller already owns, so they were buildable while the camera half stays blocked
(D-034), and the camera preview drops in above the bar without any control changing. Each control watches only
its own slice of the session through `select`, so toggling the grid does not rebuild the slider and dragging
the slider does not rebuild the toggles. The lock takes the gesture detector out of the tree entirely
(`TraceGestureLayer` already did that), which is what makes it hold while a finger rests on the phone. Locked,
the grid and opacity stay live, matching the contract's table.

The bar sits below the stage instead of floating over it, because a control over the picture would hide the
edge of the outline being traced. Its surface is `AppColors.charcoal` with a `AppRadii.card` top edge against
the `charcoalRaised` stage, and the readout gets a fixed `AppSizes.opacityReadout` width so the slider does not
jump between one and three digits. Selected state is carried by a changed icon and announced as toggled, not by
colour alone.

Five new widget tests (`test/features/trace/trace_controls_test.dart`) pump the real screen and tap the real
controls: lock reaches the session and removes the gesture detector, unlock restores it; the grid appears and
disappears; the slider drives both the session and the rendered `Opacity`, clamping at 5% and 100% with the
readout following; a locked session still accepts the grid and opacity; and the bar sits at or below the stage
instead of over it.

Not verified: the bar has not been looked at on a screen or in a browser, only mounted and measured in tests.
Label wording ("Lock", "Grid", "Opacity") comes from the contract's control names and is still riv's to change.

Analyze clean, 75 tests passing.

## Responsive layout

The trace screen and its controls bar were audited against the new responsive rule (rules.md section 12,
D-047) and both carried fixed sizes.

- `AppSizes.standInTemplate` (200 x 260) became `AppRatios.standInTemplate` (10 / 13) inside a
  `FractionallySizedBox` inset of the stage. The sheet keeps its paper shape and takes its size from the
  stage, so a 360 wide phone and a 900 wide tablet no longer show the same block.
- `AppSizes.opacityReadout` (44 px) became a measured slot: the widest value the readout can show ("100%")
  is laid out with the same style and text scale the value is drawn in, and that width is reserved. The
  slider no longer jumps between one and three digits, and a larger system text setting widens the slot
  instead of clipping the percentage.
- The bar reads its constraints through `LayoutBuilder`: one row above `AppBreakpoints.controlsRow`, stacked
  below it, with the breakpoint scaled by the system text size. The stacked layout puts the toggles in a
  `Wrap`, so they fall onto a second line rather than overflow. This is what keeps the stage large on a
  landscape phone, where the old two-line bar ate a third of a short screen.
- The toggle icons lost their fixed 20 px size and follow the theme and the text setting. The 48 x 48
  minimum stays, because it is a minimum tap target and not a layout size.
- The opacity label and value moved above the slider, and that header is a `Wrap`. The new large-text test caught the label row
  overflowing by 23 px at 320 wide with a 2.0 text scale, which is exactly the case the rule exists for: the value now drops to
  a second line instead of pushing the label off the screen.
- The app bar title is one ellipsized line, so a large text setting shortens it instead of clipping it.

Four new widget tests run the real screen at several surfaces: one row at 1000 x 800, stacked at 360 x 700,
the bar still on screen and still tappable at 320 x 640 with a 2.0 text scale, and the stand-in paper
proportional to the stage on two different surfaces with its rect inside the stage. Analyze clean, 79 tests
passing.

Not verified: no device, emulator or browser was used, so nothing here was seen at any real size. The fold
case is proven as a layout fact (everything is measured from live constraints) and not on folding hardware.

## Pro entitlement security

A standing rule from riv: the app must never decide Pro status on its own, and every step from here is checked
against rules.md section 13 (D-048).

Audit of everything built so far, for a local flag, preference or hard-coded unlock:

- No billing, purchase, storage or preference package is a dependency. The only dependencies are `flutter` and
  `flutter_riverpod`, so there is no `shared_preferences`, no secure storage and no database to hold a flag in.
- No `isPro`, `premium`, `entitlement` or `unlocked` field exists in any state class, provider or widget. The
  session state's own `locked` flag is the trace overlay's placement lock (D-029), not an entitlement.
- `AppRoutes.paywall` is a placeholder route rendering `PhasePlaceholder`; it reads no state and grants nothing.
- The only Pro references in code are three billed error definitions in `lib/core/errors/app_error_code.dart`
  (`PP-BILL-001` purchase failed, `PP-BILL-002` pending, `PP-BILL-003` nothing to restore). They report a store
  result; they do not set entitlement.
- `AndroidManifest.xml` declares no permission and no billing service, and the repository holds no key, token or
  service-account file. The main manifest has no `INTERNET`; only Flutter's generated debug and profile
  manifests do, for the tooling.

No local Pro flag or hard-coded unlock existed, so nothing was removed and no code changed. Billing itself is
Phase 3 (D-021), and this session deliberately did not add a purchase client or an entitlement module ahead of
that spike: the rule is recorded first so the later step cannot quietly take the local-flag shortcut.

Not verified: there is no server, no Play Console product and no signing configuration yet, so none of the
server-side verification, Play Integrity attestation or obfuscated release build could be exercised. They are
recorded as the contracted shape of the entitlement, not as delivered behaviour. The server, hosting and
service-account setup is raised as OD-10 for riv.

Analyze clean, 79 tests passing.

## Pro entitlement continuity

Second half of the Pro rule from riv: a legitimate subscriber must never lose Pro, and the entitlement belongs to
the Google Play account and to our server, not to the device. Recorded in rules.md section 13 (D-049), together
with the shape it demands at Phase 3:

- Re-check on every app start and every sign-in, restoring Pro automatically. No restore step is required for a
  returning subscriber, and Settings still carries a Restore purchases button.
- Logging out and back in, closing the app, reinstalling and moving to a new phone on the same Google account all
  bring Pro back.
- Every purchase is acknowledged, so Play does not refund an unconfirmed purchase.
- Offline keeps the last server-verified state instead of downgrading a paying user, and the check re-runs when
  the connection returns. The cached state is a copy of a server answer, so it does not become a local flag.
- An account with no purchase gets a plain message and a restore offer from the shared error catalogue, which
  already carries `PP-BILL-003` ("Google Play has no Pro purchase for the account signed in on this device") for
  exactly that case.

Nothing was built and no code changed: billing is Phase 3 (D-021), there is still no purchase client, and the
audit from the previous step stands (no entitlement field, no local flag, no storage dependency). The rule is
written before the step so the step cannot quietly skip acknowledgement, caching or the no-purchase message.

Not verified: no Play Console product, no server and no signing configuration exist, so nothing about restore,
offline behaviour or acknowledgement could be exercised. OD-10 still blocks the Phase 3 billing step.

Analyze clean, 79 tests passing.

## Camera preview in the trace stage

Riv's direction, 2 Dec 2026: the real camera preview is the stage's backdrop instead of a pattern reserved for
the device spike. Recorded as D-050 and D-051, with `PHASE_1_CAMERA_SPIKE.md` amended so the hardware rows stay
owed rather than being treated as passed.

**What was built**

- `camera: 0.12.2` pinned in `pubspec.yaml`, lockfile committed. Only `lib/features/trace/camera/` imports it.
- `camera_port.dart`: the `CameraPort` and `CameraPreviewHandle` interfaces, so no widget ever holds a plugin
  object and a test can drive the screen with a fake.
- `plugin_camera_port.dart`: the one plugin adapter. It picks the rear camera (falling back to the first sensor
  when a device has only a front one), opens it at `ResolutionPreset.high` with audio disabled, and maps every
  plugin error to a catalogue code: a denial code becomes `PP-CAM-002`, anything else `PP-CAM-001`. Where the
  platform reports no plugin at all (a desktop build, a widget test, a browser without a camera API) it answers
  with an empty camera list instead of throwing.
- `trace_camera_session.dart`: the contract's adapter half. It owns the handle, reports `previewStarted`,
  `cameraFailure` and `previewStopped` through `TraceSessionController`, and never touches session state
  directly. A start failure of any kind is reported as a coded `AppFailure`, never as generic text.
- `camera_permission_dialog.dart`: the one-sentence explanation shown before the system dialog, reusing the
  catalogue's own `cameraPermissionDenied` sentence so the reason lives in one place.
- `trace_backdrop.dart`: paints the live preview while `preview` is ready and the flat charcoal surface with a
  coded notice everywhere else, read from session state rather than from a widget flag.
- `TraceScreen` now owns the camera lifecycle: start after the first frame, release on dispose, release on
  pause or hidden and restart on resume.
- `TraceSessionState` gained `preview` and `cameraFailure`, with adapter-only transitions, and the controller
  gained the three report commands (logged through `AppLog`). `TRACE_SESSION_CONTRACT.md` is updated to match.
- `AndroidManifest.xml` declares the camera permission and marks the camera feature as not required, so a device
  without one can still install. `Info.plist` carries the iOS usage description with the same sentence.

**What was tested**

- 12 new tests, 91 in total, `flutter analyze` clean.
- Fake-port tests prove each outcome reaches the controller with its own code, that a second `start` never opens
  a second sensor, that an unexpected exception is still reported as `PP-CAM-001`, and that stopping releases
  the handle and lets a later start run again.
- Widget tests prove the flat backdrop on a target with no camera, that the explanation comes before the ask and
  declining never calls the port, that a denied permission falls back to the flat backdrop with `PP-CAM-002`, and
  that with a live preview the overlay still takes gestures, lock still removes them, and grid and opacity still
  work.
- `flutter build web --release` succeeds, so the web target still compiles with the camera dependency: it is the
  fallback path there.

**Not verified**

No device, emulator or browser was available, so nothing about the real preview was exercised: no frame was
ever painted from a sensor, and permission, torch, zoom, focus, orientation, sustained use and resume timing are
unmeasured. Every row C1 to C14 in `PHASE_1_CAMERA_SPIKE.md` stays open, and D-030's numbers stay provisional.
The fallback is what the widget tests prove; the live path is proven only against the fake port.

**Duplications found and removed**: the trace screen test's `pumpTraceScreen` helper was copied into the new
camera tests, so it moved to `test/support/trace_screen_harness.dart` and both files import it.

**Shared utilities created**: `test/support/fake_camera_port.dart`, and `cameraPortProvider` as the single
override point for every test.

## Quality bar for every step

A standing rule from riv, 2 Dec 2026, recorded as D-052. The bar: smooth and optimized, bug-free as far as
tests can prove, modular, scalable and secure, one module per screen and feature, no duplicated logic,
`flutter analyze` clean and the full suite green before every commit, user photos and data on-device with no
unnecessary permission, and the analyze result with the test count reported in the step it belongs to.

Most of it was already rules.md section 10. Two parts were only implied there and are now written down in the
same section:

- Bug-free as far as tests can prove: a behaviour lands with the test that would fail if it broke, and a
  failing check is fixed at its cause, never skipped, weakened or silenced. Section 10 already banned a commit
  without a green run; this says what the run has to contain.
- Reporting cadence: every finished step reports its analyze result and test count, not only the phase report.

**Current state against the bar, re-checked in this step**

- Modules: each feature owns its folder (`lib/features/trace/` with `state/`, `camera/` and `widgets/`), and the
  camera plugin is reached only through `CameraPort` in that feature, so a second consumer moves it to
  `lib/core/` in the change that adds one.
- Duplication: none added by the camera work. One helper moved to `test/support/trace_screen_harness.dart` so the
  controls and screen tests share it instead of copying it, and `cameraPortProvider` is the single override point.
- Permissions: the release manifest declares `android.permission.CAMERA` only, which is what the preview uses.
  `INTERNET` appears in the debug and profile manifests alone, where Flutter's own tooling needs it, so no release
  build asks for it. iOS carries one usage description, for the camera.
- Secrets: no key, token or credential in the repository or in client code.
- On-device only: camera frames are painted to a texture and never read, stored or sent anywhere.

Analyze clean, 91 tests passing.

## Responsive layout, audited at the extremes

Riv restated the responsive rule on 2 Dec 2026 as a standing rule for every step (D-053). It is the same rule
already recorded in rules.md section 12 from D-047, so nothing was written twice; section 12 gained the three
clauses the audit made concrete: nothing reads a size in `initState`, a reserved width is measured from the live
text style and text scale, and the layout is proven at extreme sizes rather than at one surface size.

**Audit of the trace screen and controls bar, and everything they compose**

| File | Layout-critical literals found | Result |
|---|---|---|
| `trace_screen.dart` | none: `Expanded` stage, `FractionallySizedBox` inset and `AspectRatio` paper, ellipsized app bar title | no change |
| `trace_controls.dart` | only `Size(48, 48)` as a minimum tap target; the readout slot is measured with `TextPainter` from the live style and text scale; one-row breakpoint is multiplied by the live text scale | no change |
| `trace_backdrop.dart` | none: `FractionallySizedBox(widthFactor: 0.86)`, scrolling notice, token padding | no change |
| `trace_stage.dart`, `trace_overlay.dart`, `trace_gesture_layer.dart`, `trace_grid.dart` | none: `Stack(fit: expand)`, `Center`, transforms, painter drawing from the paint size | no change |
| `app_theme.dart` | `Size(48, 52)` and `Size(48, 48)` button minimums (tap floors) and text sizes | no change |

No fixed size or fixed position was left to fix, so no app code changed in this step. What was missing was proof
at sizes a single-surface test never reaches, which is what the new tests add.

**What was tested**

- `test/features/trace/trace_responsive_test.dart`, four new tests: a 280 x 480 cover-size screen (stage keeps
  more than half the height, every control still on screen), the largest system text setting (3.0) on a 280-wide
  surface (nothing clipped, bar inside the screen), a 1280 x 800 tablet (single compact row, bar under a quarter
  of the stage height), and a live resize from 360 x 720 to 1000 x 720 with the screen already built, which turns
  the stacked bar into one row and leaves the session untouched (grid preference still set, opacity and lock
  still default).
- The existing controls tests already cover one-row and stacked arrangement, a 320 x 640 surface at text scale 2,
  and paper that grows with the stage instead of staying a fixed block.

Not verified: no phone, tablet, foldable or flip phone was available, so a real fold hinge, a real rotation and
real accessibility text settings were never exercised. The extremes are simulated with test surfaces and a
resized view, which is what rules.md section 10 says about emulator and simulated results.

Analyze clean, 95 tests passing.

## Pro protection, re-audited

Riv restated the Pro security rule on 2 Dec 2026 as a standing rule (D-054). It is the same rule already in
rules.md section 13 from D-048, so it stays recorded once; section 13 gained the two clauses the re-audit made
explicit: the check fails closed after a timeout, a network error or missing Play Services, and no shipped build
carries a runtime flag, dart-define, flavor or debug menu that grants Pro.

**Audit of everything built so far, including the camera layer added since the last audit**

| Checked | Result |
|---|---|
| Local Pro flag, boolean, entitlement field or preference | none: no `isPro`, `premium`, `entitlement` or similar field exists; the only matches for `pro` are the `PP-BILL-*` catalogue copy and the paywall route |
| Storage or preference dependency that could hold one | none: dependencies are `camera` 0.12.2, `flutter_riverpod` 3.5.0 and the SDK |
| Hard-coded unlock, paywall bypass or debug toggle | none: `/paywall` opens `PhasePlaceholder`, and no feature gates on anything |
| Purchase client | none, so no code path can mint entitlement |
| Secret, key, token or credential in lib, assets, android, ios, web or CI | none: no API key, no signing material, no service account file |
| Assets that could carry a flag | only the Inter font and its licence |
| Release obfuscation | recorded in section 13: `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` |
| On-device Pro state | impossible today: there is no Pro feature to gate and no entitlement surface at all, which is the safe state the rule asks for |

Nothing needed removing, so no app code changed in this step.

Not verified: no Play Console product, Play Developer API service account, Play Integrity project or verification
host exists yet (OD-10), so no release build with obfuscation was produced and no attestation or server check could
be exercised. Phase 3 billing is still where this rule gets its implementation.

Analyze clean, 95 tests passing.

## Pro continuity, re-audited

Riv restated the continuity half of the Pro rule on 2 Dec 2026 (D-055). It is the same rule already in rules.md
section 13 from D-049, so it stays recorded once; section 13 gained the three clauses the restatement made
explicit:

- How the server keys an entitlement when v1 has no app account (D-007): the Play purchase token plus the Google
  account Play reports for it. "Sign-in" therefore means the Play account in use on the device, and a change of
  that account runs the same re-check a launch does.
- One entry point owns the check, called by app start, a Play account change, a Pro feature being used and the
  Restore purchases button, so a button tap and a launch can never disagree.
- A re-check still in flight never flips a subscriber to Free: the screen renders the last server-verified state
  until the answer arrives, then follows the answer.

**Audit of everything built so far**

| Checked | Result |
|---|---|
| Entitlement field, cache or stored Pro state | none exists, so nothing can be lost or restored by the app |
| Purchase client and acknowledgement path | none yet (Phase 3), so no unacknowledged purchase can exist |
| Account or sign-in surface | none, as D-007 records for v1 |
| Storage or preference dependency | none: dependencies are `camera` and `flutter_riverpod` |
| No-purchase message | already in the shared catalogue as `PP-BILL-003`, with the plain cause and the restore action the rule asks for |
| Restore purchases button | not built: the Settings route still opens `PhasePlaceholder`, so the button has no home yet |

Nothing needed removing and no app code changed. The one new obligation is recorded: the Restore purchases button
lands with the Settings screen in Phase 3, in the same step as the check it calls.

Not verified: no Play Console product, service account, Play Integrity project or verification host exists (OD-10),
so restore on reinstall, on a new phone, on an account change and offline behaviour could not be exercised at all.

Analyze clean, 95 tests passing.

## Full UI before billing

Riv's direction on 2 Dec 2026, after the phone install: build every feature screen and make it interactive
before Phase 3 billing, using local, on-device behaviour only (D-056). No backend, no store call and no
entitlement check was added.

**What was built**

- A shared data layer, so screens never duplicate state: `lib/core/models/` (guide source, drawing, guide
  template, lesson pack and step), `lib/core/data/sample_catalog.dart` (guides and lesson packs as data),
  `lib/core/state/` (drawings controller with soft delete and restore, catalogue providers, selected lesson,
  trace guide, local preferences).
- `HomeScreen`: the start action, photo to sketch, lessons, Pro, and the four most recent drawings.
- `OutlineStudioScreen` with `OutlineController`: pick a photo through `PhotoPickerPort`, choose detail,
  convert through `OutlineConverter` (decode, honour orientation, cap at 1100 px, Sobel edges, ink on a
  transparent page, `compute`d off the frame thread), then open the trace route with the outline as the guide.
  Failures use `PP-IMG-001`, `PP-IMG-002` and `PP-IMG-003`.
- `LessonsScreen` and `LessonPlayerScreen`: the packs as cards, one step at a time with Back and Next, the last
  step opening a trace session with the lesson's guide.
- `LibraryScreen`: search, open in trace, delete with an Undo toast, and empty states for both "nothing saved"
  and "no matches".
- `GalleryScreen` and `GalleryViewerScreen`: the drawings as pages swiped full screen, with the date.
- `SettingsScreen`: start-with-grid and default opacity (both read by `TraceSessionController.build`), clear all
  drawings with a confirmation and an Undo toast, the plan row, a disabled Restore purchases row with the
  reason, and the version.
- `PaywallScreen`: the Free and Pro comparison, with a disabled call to action and no price, no store call and
  no unlock, because a purchase that cannot complete is worse than a note (rules.md section 13).
- Shell and router now open the real screens; `/lessons` is added to the route table.
- The trace stage shows the guide it is given (`Image.memory` for a converted photo, a motif painter
  otherwise) and gained a save action that writes a drawing and offers Undo.
- Shared widgets so the screens do not each re-implement them: `SectionHeader`, `EmptyState`, `GuideArt` with
  the motif painter, `DrawingTile`, `DrawingGrid` (column count from the available width), and one
  `shortDateLabel`.
- `image_picker` 1.2.4 and `image` 4.13.1 pinned (D-057); iOS gains `NSPhotoLibraryUsageDescription` for the
  picker. Android needs no new permission: the picker uses the system photo picker.

**What was tested**

- 140 tests passing, `flutter analyze` clean. 45 new tests: home, library, gallery, lessons and player,
  settings, paywall, the outline studio over fake picker and converter, the conversion itself (ink produced,
  blank photo becomes `PP-IMG-003`, junk bytes become `PP-IMG-001`, large photo size preserved), the trace save
  with its Undo, and a responsive pass over every new screen at 280 x 640 with text scale 3 and at 1280 x 800.
- The route test still opens every route, including the lesson player with nothing selected, which shows a
  guided empty state rather than failing.

**Duplications found and removed**: a second date formatter in the library was replaced with the shared
`shortDateLabel`, and both the trace test helper and the new screens share one pump helper.

**Not verified**: no device was used for this step, so the photo picker was only exercised through its fake
port, and the conversion ran in tests at small sizes rather than on a phone-sized photo. Nothing is persisted,
so a restart loses the drawings and settings, which is the open storage decision (D-031).

## Quality bar audit, now that every screen exists

The bar was restated on 2 Dec 2026 (already recorded as D-052 and rules.md section 10). This step re-audited the
larger app against it rather than restating the rule.

| Checked against the bar | Result |
|---|---|
| One module per screen and feature | 10 screens, each inside its own feature folder; no feature imports another feature, and only `lib/app/` composes them |
| No duplicated logic | one grid delegate (`DrawingGrid`), one date label (`shortDateLabel`), one card, one empty state, one section header, one toast system, one photo picker port and one converter provider |
| Found and fixed | the outline studio showed two identical pick actions with no photo: the empty state's button and a second one in the controls bar. The bar's button now appears only once there is a photo to replace, and the studio test asserts exactly one pick action in each state |
| Work outside the frame | the photo conversion runs in `compute` at a capped working size; the only build-time measurement is the opacity readout, sized from the live text style |
| Permissions | release Android manifest declares the camera only; iOS declares camera and photo library, both in use; the picker needs no Android storage permission |
| On-device data | photos are read into memory for conversion and never written or sent; drawings and settings are in memory with no network dependency |
| Secrets | none in code, assets, platform files or CI |

Analyze clean, 140 tests passing.

## The Pro rule, written to cover every way Pro can go missing

Riv's request on 2 Dec 2026 (D-058). Most of it already held from D-054/D-055: never lost by a legitimate
subscriber, entitlement with the Play account and on our server, a re-check at app start and at every Play
account change that restores Pro automatically, a Restore purchases button in settings, every purchase
acknowledged, no silent downgrade offline, a plain message plus restore when the account holds no purchase, and
one entry point behind all of them.

Three edge cases were not stated, and section 13 now says them:

- **Acknowledgement order.** The acknowledgement waits for the server answer and lands before Pro is granted, so a
  crash or a kill between purchase and grant leaves a purchase Play can refund, never a subscriber with a silent hole.
- **Reinstall.** A reinstall begins with no local state at all, so its first launch re-checks before any screen
  renders Pro or Free. Nothing on the device is trusted to remember.
- **No decay.** Time since the last check, a new phone or a cleared cache cannot end Pro. Only an answer from the
  server can, and that answer is Play reporting a refund or a revoked purchase.
- **Lapsed is not missing.** The no-purchase answer names a refunded or revoked purchase as such, so a lapsed
  subscription is never described as a purchase that vanished.

Raised rather than invented: whether Play's subscription grace period and account hold keep Pro is OD-12, a
billing decision with money attached.

**Not built, on purpose:** no entitlement code exists and no store call, price or unlock was added, so this is a
rule and decision change only. The paywall stays read only until the server check exists (OD-10).

Analyze clean, 140 tests passing.

## No other app named in anything public-facing

Riv's correction on 2 Dec 2026 (D-060): PencilPilot is our own app, never "inspired by", "a clone of" or "based
on" another app, and no other app or product is named anywhere a user can read it. Section 11 of rules.md now says
that explicitly; before, it banned naming one, which "inspired by" could be argued around.

**Audited, with evidence:**

- `git grep -i vandraw` over every tracked file: no match, including README, `lib/`, `rules.md`, `pubspec.yaml`,
  the Android manifest and label, the iOS display name, `web/index.html` and `web/manifest.json`.
- Commit messages in every branch: no match.
- GitHub: description and homepage are empty and there are no topics; the repository is private.
- The in-app text names only PencilPilot, and the README opens with "PencilPilot is our own Flutter trace-drawing
  app".
- Provenance stays in DECISIONS.md, which is internal, as D-045 and D-060 already require.
- The checked-out folder on disk is named after the other app. That is not public-facing and does not touch the
  repository, the app or any store copy; renaming it is riv's choice and was not done here, because it would
  break the IDE paths and the generated iOS environment files that point at it.

Code and features are unchanged by this step: entries in README, `lib/` and the platform files already named only
PencilPilot.

Analyze clean, 140 tests passing.

## A guide photo is decoded at its drawn size

Found against the bar on 2 Dec 2026 (D-061): every photo guide was decoded with `Image.memory` at camera
resolution whatever size it was drawn, so a library tile or the studio preview held a full-size photo's pixels
in memory, and the studio had grown a second decode path with its own settings, the duplication the bar forbids.

`GuideArt` now owns the only decode: it measures the space it is given, decodes at that width in device pixels,
and never above 1100 px, the same cap the conversion already bakes into an outline, so the preview and the trace
stage cannot drift from each other. The studio preview renders through `GuideArt` instead of its own
`Image.memory`, and the built-in motifs still decode nothing.

Three tests pin it: a 200-wide tile at 2x decodes at 400 px rather than the photo's 1600, an 800-wide stage at
3x stops at the 1100 cap, and a motif produces no image at all. 143 tests passing, analyze clean.

Nothing else changed: no permission, no dependency, no stored data, and the picked photo still never leaves the
device.

## Bug: the studio previewed the photo after converting, not the outline

Riv's report from the phone on 2 Dec 2026 (D-062), build `c6ef3bb`: choosing a photo previewed correctly, but
after converting, the studio showed nothing while the same outline traced fine. The conversion was correct, the
preview was not.

Cause: the conversion writes near-black ink (`#191612`) onto a transparent page, and the studio drew it on the
same charcoal canvas as the raw photo (`#1C1916`), so the ink was there and invisible. The trace stage had always
put a guide on paper (`#F7F2E7`), which is why the outline looked right there; the library tile, gallery viewer
and lesson player do the same. The studio was the only surface showing a guide without paper under it.

Fix: the studio draws its preview on paper once an outline exists, and keeps the dark canvas for a raw photo,
which needs no sheet. Nothing else changed: the conversion, the bytes it produces and the guide it becomes are
untouched.

Tests, which could not have caught this by finding a widget alone: the fake converter now returns bytes that
differ from the fake photo's, and the studio tests assert that the preview renders the converter's bytes rather
than the photo's, on `AppColors.paper` after converting and on `AppColors.charcoalRaised` before.

143 tests passing, analyze clean.

## Start tracing requires an outline

Riv's direction on 2 Dec 2026 (D-063): a brand new user could tap Start tracing and land in a camera session
with nothing to trace. Start tracing now opens the outline studio when no outline is loaded and the trace
route only when one is, and the trace screen shows a "No outline yet" offer with one action, "Choose an outline",
over the dimmed camera preview instead of a bare paper sheet.

The empty state sits above the stage, not inside its transform, so it does not zoom, turn or fade with the
preview, and its charcoal scrim keeps the light text readable against whatever the camera sees. The old Start
tracing cleared a loaded guide; it now keeps it, so a loaded outline goes straight to the stage.

Tests changed with the behaviour: home pins both branches (studio when empty, stage when an outline is loaded),
a new trace test pins the offer, its action opening the studio, and the stage appearing once an outline exists,
and the stage, transform and layout tests now load `stageGuide` because a session with no outline has no sheet
to measure.

147 tests passing, analyze clean.

## A thickness control in the outline studio

Riv's direction on 2 Dec 2026 (D-064): the studio had Detail but no say over line weight, so the user could not
choose the sketch before tracing. It now has a Thickness slider, 1.0 to 4.0 in working pixels across six steps,
defaulting to 1.0, which is the hairline the converter always produced.

How it works: the converter builds the edge alpha mask first, then thickens it by growing the mask with a
separable max filter, so the cost is linear in the radius rather than quadratic and no edge is re-detected with
different numbers. The radius is scaled to the capped working size, with a minimum of one pixel once the line is
above hairline (so a small photo still thickens) and a cap of four (so the boldest setting stays a line). With
an outline already made, the conversion re-runs 180 ms after the slider settles, which keeps the preview live
without queueing one conversion per pixel of travel, and the stage traces exactly the bytes the preview shows.

Tests: bolder inks more of the page than a hairline; every pixel the hairline inked is still inked at the
boldest setting, so thickening cannot drop a line; even the boldest leaves under 60% of the page covered, so the
guide stays drawable; the slider clamps to its range; and moving it re-converts with the new thickness and the
preview shows the new page.

152 tests passing, analyze clean.

## Three gaps from riv's phone test

All three on 2 Dec 2026.

**The camera explanation repeated.** It was shown unconditionally before every start, so it appeared on every tap
and every launch even after the permission had been granted, because the camera plugin cannot report whether it
already holds the permission. `CameraPort` now has `checkAccess()` (granted, denied, blocked) through
`permission_handler` 13.0.2, and the screen branches on it: granted starts with no dialog at all, denied shows the
explanation once per visit and then the system ask, blocked shows the same sentence with an "Open settings" button
instead of a "Continue" that could not work, and the resume from settings re-checks.

**Start tracing resumed the last trace.** It kept a loaded guide and, with one loaded, opened the stage directly.
It now clears the guide and always opens the outline picker, so every start is a new session with a chosen
outline; the studio's Use as guide, a lesson and a library tap still load their own guide.

**The studio could not remove a photo.** The chosen photo now carries a Remove photo control that clears the
photo, the outline and any failure and returns the screen to its empty state, keeping the chosen detail and
thickness. A conversion that finishes after the removal is discarded instead of putting an outline back on an
empty studio.

Tests: a granted camera starts with no dialog and stays silent on a second visit; a blocked camera offers settings,
calls them, and never starts; start tracing clears a loaded guide and opens the studio; removing a photo returns
the studio to its empty state with both actions disabled.

156 tests passing, analyze clean.

### Permissions found and removed while installing

The install check dumped the installed package's permissions and showed the camera plugin had merged in
`RECORD_AUDIO`, `READ_EXTERNAL_STORAGE` and `WRITE_EXTERNAL_STORAGE` for video capture this app never does. The
manifest now removes all three with `tools:node="remove"` and declares the microphone not required, so the
installed package lists `CAMERA` only, plus `INTERNET` from the debug manifest and `ACCESS_NETWORK_STATE` from a
transitive library (an unprompted normal permission, left alone because removing it risks a SecurityException in
code this app does not own). See D-068.

The permission check also needed `compileSdk 37`: permission_handler 13.0.2 publishes its AAR against API 37,
Android 37 is installed on this machine, and `targetSdk` is untouched.

## The chosen logo becomes the app's brand

Riv supplied the logo on 2 Dec 2026: a cartoon pencil riding a paper plane on a sunny yellow square. It is now
the launcher icon and the app's look, without touching any flow.

**Icon.** `tool/make_icons.py` derives everything from the one artwork and its output is committed: legacy
mipmaps at five densities (the logo itself), adaptive icons with the logo at 72% on a solid `#FCD515` background
sampled from the logo's own corners (so the layers meet without a seam at any mask shape, with the art inside
Android's 66dp safe zone), a round-icon entry pointing at the same resource, web icons plus maskable variants at
80% and a favicon, and the whole iOS AppIcon catalogue. Web `theme_color` is the brand yellow too.

**In-app feel.** The accent moved from a muddy amber to the logo yellow (`AppColors.sunny`) for the colour scheme,
the navigation indicator, selected icons, primary buttons and text buttons; pills for primary actions; rounder
cards (22) and controls (16). The mascot appears on Home beside the tagline and as the sticker in the library and
gallery empty states, where an empty screen is a first impression. It is deliberately not everywhere: the studio
and trace offers keep their own icons, because a greeting mascot would blur what they ask for. Every screen and
flow is otherwise unchanged.

**Cost.** One 640 px asset, decoded at the size it is drawn (`cacheWidth` in both places), no animation and no
extra dependency; the generator is a one-off script, not a build step.

Tests: the accent is the logo yellow, Home carries the mascot beside the tagline, the mascot decodes below its
asset size, an empty library shows the mascot, and a search with no matches keeps its own icon instead.

161 tests passing, analyze clean.

## Paper mode: trace through the screen

Riv asked for a second way to trace: the phone or tablet flat with the outline full screen, thin paper on top, and the
outline shining through. The outline studio now offers **Trace on paper** beside **Use as guide** and **Start tracing**, with
the outline it just converted.

**The mode.** `/paper` paints the chosen outline across the whole screen (`GuideArt`, the shared renderer, so the guide looks
the same as everywhere), with the status and navigation bars hidden and the screen held at full brightness and awake. Nothing
on the stage reacts to a touch, so a palm resting on the paper cannot end the session; leaving takes a 700 ms hold on the
**Hold to exit** control (with a haptic), while the system back gesture still leaves. Sizes are fractions of the screen, so
the same screen holds on a small phone, a tablet, and a phone turned sideways.

**The device settings.** A port (`LightboxDisplayPort`) with one small Android channel in `MainActivity` sets the window
brightness to full and adds `FLAG_KEEP_SCREEN_ON`, then restores the remembered brightness and clears the flag on exit. No
plugin and no permission were added; a device that refuses the setting is logged at info and the outline is still shown.

Tests: the outline fills the screen, opening holds the screen bright and awake once, a tap on the stage does not close it, a
held exit closes it and restores the screen, the mode holds upright and sideways, it says what to do without an outline, the
studio offers paper mode only once an outline exists, and the studio hands it exactly the outline it just converted.

170 tests passing, analyze clean.

## Guest-first accounts and the profile screen

Riv asked for no sign-in upfront: a guest draws, traces and keeps drawings on the device, and an account is asked for
only at the two moments one is needed.

**Account surface.** The new account feature has a bottom-navigation Profile tab. A guest sees a login placeholder that
says what staying a guest costs (nothing local) and what it unlocks (cloud backup and Pro), with one Sign in action. A
signed-in user sees an avatar initial, display name, email, the method, the drawing count and Sign out. Signing out
returns the placeholder and never touches drawings.

**Signing in.** One sheet is used by every gate: it explains the reason, offers Continue with Google (shown disabled
because no OAuth client or account service exists yet, OD-13) and an email field with Continue with email, which signs
in or creates the profile in one action and validates the address instead of accepting an impossible one.

**The two gates.** Cloud backup sits in the library bar, the gallery bar and the profile, and goes through one shared
`requireAccount`; a guest signs in first, and only then is told the backup service is not connected. The paywall's guest
action is now Sign in to continue, and a signed-in user sees the existing read-only purchase note. Backing out of either
sheet leaves the guest exactly where they were.

**What is not wired.** The session lives in memory, as drawings and preferences do, and the cloud store and account
service are OD-13. No credential is in the app or the repository, and no sign-in action claims to have verified an
address it did not.

Tests: account state (guest default, email normalizes to a profile, invalid address refused, sign out), profile guest and
signed-in states, the sheet, a refused address, drawings surviving sign-in and sign-out, both cloud gates, the paywall
gate in both states, and Profiles presence in the shell.

184 tests passing, analyze clean.

## The account session survives a relaunch

Riv reported that a signed-in account vanished on every restart, which made the profile screen a decoration. The session is
now kept locally in `shared_preferences` (pinned 2.5.6) as one small JSON record of name, address and method: written before
the profile appears, read on the first frame of the next launch, and removed on sign out. Drawings, photos and preferences
are untouched, and no permission or network call is involved.

The profile shows one static loading line while the record is read instead of flashing the guest placeholder at a
signed-in user, and the shared account gate waits for that read so a tap on the launch frame cannot reopen the sign-in
sheet. A record that cannot be parsed is treated as a guest and dropped rather than crashing a launch. A platform without
the preferences plugin simply has no stored session and still draws.

The new persistence test signs in on one app container, disposes it, builds the next launch over the same store and proves
the profile is still there; two more prove sign out leaves a guest and that the preferences store round-trips and clears.
The account-state tests now assert what is stored on sign in and cleared on sign out.

189 tests passing, analyze clean.

## Drawings survive a relaunch

Saved drawings vanished on relaunch while the account did not. They are now kept in the same pinned `shared_preferences`
line as the account session, as one versioned JSON document of the drawing records: id, title, created at, motif and
soft-delete stamp. `main` reads the document before the first frame and hands it to the library, so a relaunch opens with
the drawings already there instead of an empty gallery filling in a moment later.

Every mutation writes a snapshot: save, soft delete, undo, clear all and restore all. Writes are chained so two quick
changes cannot land out of order, and a failed write is logged without dropping what is on screen. New ids continue past
the restored ones, so a relaunch cannot reuse an id and give two drawings the same one. An unreadable document or one from
another version loads as an empty library rather than crashing, and the version stays in the record for the migration step
rules.md section 6 asks for. No permission, network call or new dependency was added.

The new persistence test saves a drawing on one launch, waits for the write, disposes that app container and builds the
next launch over the same store, then proves the same id, title and motif came back. Further tests prove a delete and its
undo both survive, ids continue after a relaunch, and unreadable or foreign-version documents are ignored safely.

194 tests passing, analyze clean.

### Review pass on drawing persistence

A second look removed what the first cut did not need: the version envelope (there is no other version of this document and
no migration yet, so the branch could only ever see its own writes), the id scan (ids are appended and records are only soft
deleted, so the restored count is the next free number) and the duplicate preferences helper, which is now one shared
`platformPreferences` used by both the account and drawing stores. The test for a foreign version went with the version
branch; the corrupt-document test stays, because a damaged value can happen. The chained writer, the preload before the
first frame and the per-record guard stay: each covers a case that can happen (two fast writes, an empty-state flash, one
damaged record). 193 tests passing, analyze clean.

## Tracing preferences and the current outline survive a relaunch

The tracing settings and the outline were the last things to reset on restart. Both now persist in the same
`shared_preferences` line as the account and drawings, and `main` reads them before the first frame so the studio opens where
the user left off.

- **Preferences:** default outline opacity and start with grid, restored with the opacity clamped to the slider's working
  range and written whenever either changes.
- **Outline:** the converted outline plus its detail and thickness, never the raw photo (a photo can be large and is only an
  input). Clearing the studio keeps the two settings and drops the outline, and a restored outline gives the studio content
  to show while Convert stays disabled until a new photo is chosen.
- **Writes:** a shared `DebouncedWriter` coalesces slider changes into one write and chains writes so they land in order. It
  is used by both new stores, so the behaviour exists once.

Tests: settings survive a relaunch and a stored opacity outside the range is clamped; the outline survives a relaunch with
its detail and thickness and no photo; clearing removes the outline but keeps the settings; the studio renders a restored
outline with Convert disabled; an out-of-range draft is clamped; a damaged document loads empty. The real preferences and
outline stores are also round-tripped directly.

203 tests passing, analyze clean.
