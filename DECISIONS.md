# DECISIONS.md - PencilPilot

Created verbatim from the PencilPilot Full Spec, Appendix C, then kept current. New entries go below the
appendix table, with the next free ID, one sentence, the reason, and a status (Locked, Open, or Superseded
by D-0xx).

| ID | Decision | Reason and status |
|---|---|---|
| D-001 | Product name is PencilPilot. | Chosen by riv 30 Nov 2026. Pencil + pilot says drawing and guided. No exact Play match found; trademark check still required. Locked. |
| D-002 | Clean-room build. No content, code or branding from the researched app. | Legal safety and store policy. The REA spec is the research record. Locked; logic-reuse boundary clarified in D-015. |
| D-003 | Flutter, Android first, iOS later from the same codebase. | One codebase, riv's stated stack for side-hustle apps. Locked. |
| D-004 | Draw-first onboarding: one level pick, then tracing. Personalisation after the first drawing. | Research showed users resent a long pre-draw survey. Locked. |
| D-005 | Free tier includes full lessons and real photo conversion; Pro sells library size and packs. | Generosity is the market opening; an early hard paywall was the top complaint theme. Locked in principle; allowance is OD-2. |
| D-006 | Photo-to-outline runs on-device. No server processing in v1. | Offline promise, zero backend cost, one-sentence privacy story. Locked. |
| D-007 | No account and no backend in v1. Local-first storage. | Keeps the side hustle lean and passive. Locked for v1. |
| D-008 | One overlay controller owns all trace state. | The overlay is the most bug-prone surface; single ownership is the DRY rule applied where it matters most. Locked. |
| D-009 | No AR framework in v1. | The paper is real and the phone is propped; lock plus gestures cover the job without AR cost or fragility. Revisit only on device evidence. Locked. |
| D-010 | Soft delete with 30-day restore for drawings and user templates. | Matches the full-lifecycle rule used across pr-axis products. Locked. |
| D-011 | Design base is charcoal with a single pencil-amber accent; type is Inter. | pr-axis house base, suited to camera use; one accent keeps the system disciplined. Locked for v1. |
| D-012 | No ads in v1. Subscription is the only revenue. | Ads would undercut the trust positioning that is the product's edge. Locked for v1. |
| D-013 | State management, camera package, storage library and conversion pipeline are chosen by Phase 0-2 spikes. | Chosen on device evidence, not preference; each choice logged here with its rejected alternative. Open until the spikes run. |
| D-014 | Paper-craft mode is Later, designed by us if built. | Research suggested demand, but it is not needed to prove v1. Deferred, not rejected. |
| D-015 | Common-pattern logic may be reused where necessary, reimplemented in our own Flutter code; never verbatim code, whole files or functions, and never any content or branding. Each reuse is logged here with its reason. | Riv's clarification, 30 Nov 2026. Examples in scope: overlay transform, opacity, lock, zoom, edge detection, lesson step state. Locked. |

## Session log

### Session 1 - Phase 0 scaffold (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-016 | Flutter is pinned at 3.47.7 stable, Dart 3.13.5, with every package pinned to an exact version in `pubspec.yaml` and the lockfile committed. | Spec Phase 0 requires the exact Flutter version pinned and recorded. `environment` in `pubspec.yaml` now carries exact `sdk` and `flutter` constraints. Locked until a phase deliberately upgrades, which is recorded here first. |
| D-017 | State management is Riverpod (`flutter_riverpod` 3.5.0), used by every feature. | Phase 0 must choose one approach for the whole app (spec Section 12). Riverpod chosen over Bloc because it gives compile-safe providers with no boilerplate event/state classes, keeps controllers testable without a widget tree, and its `Notifier` fits the "one controller per feature" rule directly. Rejected alternative: `flutter_bloc`, which would add an event class per interaction for no benefit at this size. Locked; mixing state systems is a failed review. |
| D-018 | Routing uses Flutter's own named routes through one route table (`lib/app/router.dart`), not a routing package. | v1 has no deep links and no nested navigation beyond a four-destination shell (spec Section 3), so a package would add a dependency without earning it. Rejected alternative: `go_router`, reconsidered only if deep links or nested shell routes become a recorded requirement. Locked for v1. |
| D-019 | Inter is bundled as a variable font (`assets/fonts/Inter-Variable.ttf`, SIL OFL, licence file shipped beside it). | Spec Section 13 requires Inter bundled, not fetched at runtime. A variable file keeps one asset for all weights. If a target platform renders weights incorrectly, static weights are added in a later change and logged here. Locked. |
| D-020 | Application ID stays `com.pencilpilot.pencilpilot` for the scaffold and is **not** treated as final. | Spec Section 17 says the application ID is chosen in Phase 0, but OD-5 reserves the choice and the Play title check to riv, and it is permanent once published. Recorded as Open pending OD-5 rather than guessed. |
| D-021 | Phase 0 adds no camera, image, storage or billing packages, and no third-party toast or routing package. | Those choices belong to Phase 1 and Phase 2 spikes (D-013), and Phase 0 stays honest about what it proves. Locked until the spikes run. |

### Session 1 - Phase 0 review pass (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-022 | Routing is `MaterialApp.routes` plus `onUnknownRoute`; there is no hand-rolled route lookup, and the route list has one source of truth (the table itself). | Refines D-018. The first cut kept a builders map, a separate `all` list and an `onGenerateRoute` lookup for the same information; the framework already builds page routes from a table, so that was three copies of one fact. Locked. |
| D-023 | Toasts have exactly two kinds, success and error, and the queue exposes only `success`, `error`, `dismiss` and `runAction`. | Spec Section 8 promises success or error feedback and nothing else, so a neutral kind and a `clear` method were unused surface. A third kind returns only with a screen that needs it. Locked. |
| D-024 | The theme configures only what the scaffold renders: colour scheme, type, app bar, navigation bar, filled and text buttons. Icon-button, SnackBar and divider blocks are gone. | Unused theme blocks are dead configuration, and a SnackBar theme actively invites a second feedback path the rules forbid. Each block returns with the phase that first needs it. Locked; the card block is amended by D-028. |
| D-025 | There is no feature-flag file until a flag exists. | The rule is that flags live in one file, not that the file must exist empty; an empty flag map with nothing gated is weight without a purpose. Locked. |
| D-026 | Design tokens are cut back to the ones in use, and the invalid `missing_return` analyzer entry is removed. | Unused tokens and analyzer options that no longer exist read as signal but carry none. Every token in the file is referenced. Locked. |
| D-027 | Test helpers live in `test/support/`, and the route test opens every route instead of asserting its own constants. | Two toast test files had copied the same harness, and a `containsAll` over the same list proved nothing. Locked. |
| D-028 | The card theme, `AppRadii.card` and `AppColors.line` are defined now, before any screen uses them, and a theme test guards them. | Riv's direction, 30 Nov 2026: library and gallery grids must inherit one card style instead of each restyling its own cards, so the design system is deliberately defined ahead of the screens. This is the single exception to the trim in D-024. Locked. |

### Session 2 - Phase 1, camera-free half (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-029 | `TraceSessionController` is a Riverpod `Notifier` over an immutable `TraceSessionState`, and all transform arithmetic lives in that state as pure functions. | Keeps one owner of overlay state (D-008) while making the arithmetic testable with no widget tree, no camera and no device, which is what this half of Phase 1 has to prove. The camera layer will read the same state when it arrives. Locked. |
| D-030 | v1 overlay scope is horizontal flip only, grid off by default, opacity default 0.5 within 0.05 to 1.0, scale within 0.3 to 4.0. Lock refuses pan, scale, rotation, flip and reset; opacity and grid stay available because neither can move the overlay. | Spec Section 5 lists only a horizontal flip, so no vertical flip is added. The numeric ranges and the default opacity are implementation values chosen for the working screen, not product promises, and are revisited on device in the camera half of this phase. Locked. |
| D-031 | Session state is not serialised yet. | The resume record (spec Section 10, TraceSession) belongs with the storage library chosen in the Phase 1/2 spike; inventing a format now would pre-empt that decision. Open until the store lands. |

### Session 3 - Grid spacing and card padding (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-032 | Grid spacing and card padding are tokens (`AppSpacing.gridGap`, `AppSpacing.cardPadding`, both 12), and `AppCard` applies the padding and the optional tap. | The card theme carries colour, radius and border but no padding, and it sets margin zero, so without a shared card every grid picks its own spacing. Riv's direction is that the grids inherit spacing the same way they inherit the shape, so both numbers live in the token file and one widget applies them. Locked. |
| D-033 | Taps are handled inside `AppCard`, not wrapped around it. | Ink has to be clipped to the themed radius; wrapping a Card in an InkWell outside it either loses the clip or duplicates the radius in the caller. Locked. |

### Session 4 - Phase 1 planning artifacts (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-034 | The Phase 1 camera plan is `PHASE_1_CAMERA_SPIKE.md`, and no camera or image package is added until every row of its test matrix has a recorded result. | Riv's instruction, 30 Nov 2026, extending D-021: without a device the package choice would be a guess presented as a spike. Thresholds marked provisional are placeholders the spike replaces with measured values. Locked. |
| D-035 | `TraceSessionController` owns camera intent state (torch, zoom, focus point, preview status, camera failure) as well as overlay state, and a `CameraPort` adapter is the only code that touches the plugin. | Keeps one owner of trace state (D-008) without making the controller depend on hardware, so it stays testable with a fake port. Captured in `TRACE_SESSION_CONTRACT.md`; a screen that keeps its own copy of a contracted field is a bug against it. Locked. |
| D-036 | Spike evidence lives in `phase1-spike-evidence/`, beside the project folder and outside the repo, and only conclusions and measurements go into the plan file. | Same rule the research package used: evidence is referenced, not committed, and the repository stays small. Locked. |

### Session 5 - Lock cannot be bypassed (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-037 | `TraceSessionState` exposes only `const TraceSessionState()`; its value constructor and field copy are private, so a state can only change through the guarded commands. | A public `copyWith` let any caller assemble a moved state labelled locked, which defeated the gating that is the class's purpose. Refused commands now return the same instance, so a caller can tell nothing happened. Restoring a stored session will add one named constructor, recorded here first (see `TRACE_SESSION_CONTRACT.md`). Locked. |

### Session 6 - Web boot shell (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-038 | The web page paints the app's charcoal with the PencilPilot wordmark and a spinner before Flutter boots, and `web/flutter_bootstrap.js` removes that shell on the engine's `flutter-first-frame` event, with a 1.5 s fallback timer after `runApp()` resolves. | The template page was white, so every second the engine spent booting (several minutes in a debug DDC build) looked like a broken app. Removing the shell when `runApp()` returns is wrong, because that returns before a frame is painted. The timer is a workaround for an engine that might not dispatch the event, with the note kept in the file. Locked. |
| D-039 | `web/index.html` and `web/manifest.json` carry the product name, the pubspec description and the charcoal theme and background colours instead of the Flutter template defaults. | The install splash was Flutter blue and the metadata said "A new Flutter project.", both of which are template copy that would have shipped. Locked. |

### Session 7 - Overlay widget and gesture layer (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-040 | The overlay ships as four widgets: `TraceStage`, `TraceOverlay`, `TraceGestureLayer` and `TraceGrid`, and the stage takes its backdrop as a parameter instead of a camera. | A stand-in backdrop lets the transform order and lock behaviour be proven with no device (the rest of Phase 1 is blocked on hardware), and the same widgets take the camera preview later without a rewrite. The overlay applies translate, then rotate, then scale about the centre, which is the order the contract fixes. Locked. |
| D-041 | `TraceGestureLayer` builds its `GestureDetector` only while unlocked, holds no session state, and forwards per-update deltas; clamping and lock stay in `TraceSessionState`. | A detector that stays mounted behind a guard can be routed around, and a layer that cached the transform would be a second owner (D-008). The scale recogniser reports values relative to its acceptance after touch slop, so exact clamping belongs in the state where it is testable; gesture tests assert direction, the clamp boundary and reset. Locked. |

### Session 8 - Grid paint order review (30 Nov 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-042 | The thirds guide alpha is the token `AppOpacities.guideLine` (0.32), and the guide positions are one shared constant, `thirdsGuideFractions`, read by the painter and by the pixel test. | The alpha was a literal inside the painter and the test probed a literal 266, so the guide's look and the test's coordinate were each a copy of the geometry rather than a reference to it. The test now derives its probe from the stage size and the fractions the painter draws with, so it follows the grid instead of drifting from it. Locked. |

### Session 9 - Trace route wiring (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-043 | The trace route renders `TraceScreen`, which composes the real `TraceStage` over a flat token backdrop and a paper stand-in sized by `AppSizes.standInTemplate`. No camera, template image, or product copy is faked. | The route still opened `PhasePlaceholder`, so nothing proved the screen's composition on a real navigation path. The stand-in is a footprint rather than artwork, and both parts are already stage parameters (D-040), so the camera preview and real template content replace them without touching the overlay. The stand-in size is a token because it is still a visual value. Locked. |
| D-044 | The repository is pushed to the private GitHub remote `matanguihanbenson/pencilpilot` at riv's direction. | rules.md section 10 says agents do not push or publish, which was written to stop agents shipping on their own; riv named this remote, this account, and the private visibility explicitly. Google Play publishing stays riv's, and no other remote or account is used. |

### Session 10 - Naming correction (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-045 | PencilPilot is described only as our own app. Nothing public-facing names another app, product or company as an inspiration, source or comparison: not the repository description, not the README, not store copy, not in-app text. Provenance of reused patterns stays in DECISIONS.md, which is the team's internal record. | A correction from riv after the first push. The public description of the product is the product's own; naming another app would both misrepresent the work and repeat a brand we may not use. The two documentation lines that quoted the workspace folder path were generalised to `phase1-spike-evidence/` in the same change. No code, feature or test changed. Locked. |

### Session 11 - Trace controls (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-046 | The trace screen carries three controls beneath the stage: a lock toggle, a thirds-grid toggle and an opacity slider, all built in `lib/features/trace/widgets/trace_controls.dart` and driven through `TraceSessionController`. The bar sits under the stage rather than floating over it. Labels are the contract's own control names (Lock, Grid, Opacity) and the slider readout is a percentage. | The camera half is blocked on a device (D-034), but all three controls act on state the controller already owns, so they can be built and proven with no hardware, and until now nothing in the app could set the lock the contract treats as unbypassable. Keeping them in the trace module and out of the stage means the live preview drops in behind them untouched. The bar is below the picture so a control never hides the part of the outline being traced. No product copy was invented beyond those three control names; final label wording stays riv's to set. Locked for layout and ownership; the labels are open to riv's review. |

### Session 12 - Responsive layout (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-047 | The trace screen and its controls bar hold no layout size of their own. The stage takes every pixel the bar does not need, the stand-in paper is `AppRatios.standInTemplate` inside a `FractionallySizedBox` inset, the bar lays its three controls on one row above `AppBreakpoints.controlsRow` (measured against the live constraints and the system text scale) and stacks them below it, the toggles wrap onto a second line rather than overflow, and the opacity readout reserves the width of the widest value measured from its own style and text scale. `AppSizes` is gone: `standInTemplate` and `opacityReadout` were the two fixed footprints this rule removes. | A standing rule from riv: the app must adapt to phones, tablets, foldables and flip phones in both orientations, and control size and position must come from the screen. The two sizes removed were the only layout-critical fixed values in the trace feature, and the readout was the one place a literal width also had to survive a large text setting. Fixed numbers that remain are the minimum tap target, the breakpoint and spacing tokens, none of which size a layout. Locked. |

### Session 13 - Pro entitlement (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-048 | Pro is unlocked only by an answer from a trusted server that verifies the purchase with Google Play (Play Billing on the device, Google Play Developer API server-side), re-checked whenever a Pro feature is used. No local flag, preference, asset, build flavor or in-app boolean may grant Pro, and no secret or API key lives in the app or the repository. Release builds ship with `--obfuscate --split-debug-info`, and Play Integrity attestation accompanies the entitlement check. | A standing rule from riv. The audit of everything built so far found no local Pro flag and no hard-coded unlock: there is no billing, storage or preference dependency, no entitlement field anywhere, and the paywall route is a `PhasePlaceholder`. The three `PP-BILL-*` errors report a store result and set nothing. Billing is Phase 3 (D-021), so the rule is recorded before that step rather than after it, and the first attempt at billing has to meet it. Locked. |

### Session 14 - Pro entitlement continuity (1 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-049 | A legitimate subscriber never loses Pro. The entitlement lives with the Google Play account and on our server, keyed to the account, never only on the device. The app re-checks the purchase with Play and the server on every start and every sign-in and restores Pro automatically; no restore step is required to get it back, and Settings also carries a Restore purchases button. Logging out and in, closing the app, reinstalling or moving to a new phone on the same Google account brings Pro back. Every purchase is acknowledged so Play does not refund it. Offline keeps the last server-verified state and re-checks when the connection returns, and that cached state is a copy of a server answer rather than a flag the app sets. An account with no purchase gets the plain `PP-BILL-003` message and a restore offer. | A standing rule from riv, and the second half of D-048: the first half says the app may not grant Pro, this half says it may not lose it. The two together rule out both shortcuts: a local unlock and a local expiry. Nothing was built, because billing is Phase 3 (D-021) and there is still no purchase client; the audit from D-048 stands, and the rule is written first so acknowledgement, cached entitlement and the no-purchase message cannot be skipped when the step runs. Locked. |

### Session 15 - Camera preview in the trace stage (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-050 | The camera package is `camera` 0.12.2, pinned, and only `lib/features/trace/camera/` may import it. The preview is the stage's backdrop once it starts; where it cannot start the stage keeps its flat surface and names the failure by code. | Riv's direction, 2 Dec 2026: wire the real preview in now rather than wait for the device spike, which moves the preview ahead of D-034/D-021 while leaving every hardware row in `PHASE_1_CAMERA_SPIKE.md` owed. Chosen because it is the official plugin with Android (CameraX), iOS and web implementations, so the fallback covers a desktop build and an emulator without the feature carrying per-platform branches. Rejected alternative: a hand-written platform channel, which is more code than the screen needs and would still be one implementation to test twice, and the single-platform `camera_android_camerax` or `camera_avfoundation`, which cannot serve both shipping targets. Locked; the spike still confirms it on hardware. |
| D-051 | The permission explanation is shown in the app before the system dialog, and its sentence is the catalogue's existing `cameraPermissionDenied` line. The two actions read Continue and Not now. | rules.md section 8 asks for a one-sentence explanation before the ask, and the catalogue already carries the reason PencilPilot needs the camera, so a second copy of that sentence would be a duplicate. Only the two action labels are new screen copy, and OD-9 still owns the final permission and denial wording for riv to approve. Locked for the flow; the labels are open to riv's review. |

### Session 16 - Quality bar for every step (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-052 | The quality bar for every step of this build is fixed: smooth and optimized, bug-free as far as tests can prove, modular, scalable and secure, one module per screen and feature, no duplicated logic, `flutter analyze` clean and the full test suite green before every commit, user data and photos on-device with no unnecessary permission, and the analyze result with the test count reported in the step it belongs to. | A standing rule from riv, 2 Dec 2026. Most of it was already in rules.md section 10 from D-028 and the scalable and secure amendment; two parts were only implied there, so section 10 gained them in this change: behaviour lands with the test that would fail if it broke, and every finished step reports its analyze result and test count rather than waiting for the phase report. No code changed, because the bar describes how code is written rather than a feature. Locked. |

### Session 17 - Responsive layout, restated (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-053 | No fixed pixel size and no fixed position for anything layout-critical. Size and position come from the space the screen gives (MediaQuery, LayoutBuilder, Flexible, Expanded, fractions of the available width and height). The app adapts to phones, tablets, foldables and flip phones in both orientations, including a fold opening or closing with the screen already built, and no control, label or value may be oversized on a small screen or clipped on a large one. The trace screen and controls bar were audited against it and needed no change. | A standing rule from riv, 2 Dec 2026, and the same rule as D-047, so it is recorded once. Section 12 already carried the size, fold and text-scale clauses; this change added what the audit made explicit: nothing reads a size in initState, a reserved width is measured from the live text style and text scale rather than written as a literal, and the layout is proven at the extremes rather than at one surface size. The audit found no layout-critical fixed size left in the trace screen, controls bar, overlay, grid, stage or backdrop: the only literals are the 48 minimum tap target, the 560 measured breakpoint, spacing tokens and the paper ratio. Nothing was changed in the app, so the four new tests are what prove the bar holds rather than a fix. Locked. |

### Session 18 - Pro protection, re-audited (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-054 | Pro is never decided by the app: no local flag, shared preference, asset, boolean, build flavor, dart-define or debug menu unlocks it. Pro comes only from a server that verifies the purchase with the Google Play Developer API, re-checked when a Pro feature is used, with no key or secret in the app. The check fails closed, a test-only entitlement lives under test/ only, and release builds ship obfuscated with split debug info alongside Play Integrity attestation. | A standing rule from riv, 2 Dec 2026, and the same rule as D-048, so it is recorded once. Section 13 gained the two clauses the re-audit made explicit: the check fails closed after a timeout, a network error or missing Play Services, and no shipped build carries a bypass to switch on. The re-audit of everything built so far, now including the camera layer, found no entitlement field, no preference or storage dependency, no purchase client and no secret in the repository; the only Pro strings are the `PP-BILL-*` catalogue copy and the paywall route, which still opens a placeholder. The release command with obfuscation and split debug info was already recorded in section 13. Locked. |

### Session 19 - Pro continuity, re-audited (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-055 | A legitimate subscriber never loses Pro. Entitlement lives with the Google Play account and on our server, never only on the device. App start, a Play account change, a Pro feature being used and the Restore purchases button all run the same re-check, which restores Pro without a separate step. Logging out and in, closing the app, reinstalling and moving to a new phone on the same Google account bring Pro back. Every purchase is acknowledged, offline keeps the last server-verified state, and an account with no purchase gets a plain message and a restore offer. | A standing rule from riv, 2 Dec 2026, and the same rule as D-049, so it is recorded once. The re-audit found nothing to remove: there is no entitlement code, no purchase client, no account surface and no storage dependency, so no code path can lose or grant Pro. Section 13 gained three clauses the restatement made explicit: how the server keys an entitlement without an app account (the Play purchase token plus the Google account Play reports, since v1 has no account by D-007), that one entry point owns the check so the Settings button and a launch cannot disagree, and that a re-check in flight never flips a subscriber to Free. Locked. |

### Session 20 - Full UI before billing (2 Dec 2026)

| ID | Decision | Reason and status |
|---|---|---|
| D-056 | Every feature screen is built and interactive before Phase 3 billing: home, outline studio, lessons and the lesson player, library, gallery with a viewer, settings and the paywall. The behaviour is local and on-device, and no screen talks to a backend, a store or an entitlement check. | Riv's direction, 2 Dec 2026, after the phone install: make the app functional and taking shape first and refine later. Screens read from one shared data layer (`lib/core/state/`), so the storage choice (D-031) swaps one implementation rather than rewriting screens. The paywall is read only and says so, because rules.md section 13 forbids offering a purchase that cannot complete. UI copy on the new screens is provisional and raised as OD-11 for riv. Locked. |
| D-057 | The outline studio uses `image_picker` 1.2.4 to choose a photo and `image` 4.13.1 to convert it to ink lines on the device, reached only through `PhotoPickerPort` and `OutlineConverter` so a test never touches a plugin or an isolate. | Photo to sketch is the one screen that needs a photo source and a converter, and both are pinned. `image_picker` is the official plugin and needs no storage permission on Android's photo picker; `image` is pure Dart, so the same conversion runs on web and in tests. The conversion caps its working size at 1100 px and runs off the frame thread. Rejected alternative: converting on a server, which would break the on-device promise (D-006). The camera package's own image stream was not reused because the studio starts from a photo, not from a live session. Locked. |
| D-058 | The Pro rule gained the edge cases that keep a subscriber's Pro alive across crashes, reinstalls and time: a purchase is acknowledged after the server answer and before Pro is granted, a reinstall starts with no local state so its first launch re-checks before any screen renders Pro or Free, an entitlement does not decay with time or a new device, and the no-purchase answer names a Play refund or revocation as such rather than as a missing purchase. | Riv asked on 2 Dec 2026 that the rule say a legitimate subscriber can never lose Pro, since a subscriber paying for a feature that silently disappears is the worst failure this app can ship. Entitlement stays with the Play account and on our server (D-055), so the device is never the source of truth. This step only clarified rules.md section 13: no code changed, because no entitlement code exists yet and the paywall stays read only until the server check does (OD-10). Locked. |
| D-059 | The subscription grace period and account hold are an open decision (OD-12), not an invented rule: whether Play's grace window keeps Pro, and for how long, is riv's call. | The rule can only say what it has an answer for. Play holds a subscription through a payment failure, and whether Pro survives that window is a product decision with money attached, so it is raised rather than assumed. It blocks nothing until Phase 3 billing. Open. |
| D-060 | PencilPilot is our own app in every public-facing place and is never described as inspired by, a clone of, or based on another app. No other app or product is named in the repository description, README, store copy, screenshots or in-app text. | Riv's correction, 2 Dec 2026. The rule already banned naming another app (D-045), but "inspired by" or "a clone of" could be argued as not naming one, so section 11 now says it outright. Audited before answering: no tracked file mentions it (`git grep -i vandraw` is empty), no commit message does either, and the GitHub description and homepage are empty with no topics. The checked-out folder is named after it on disk, which is not public-facing and is hers to rename. Code and features are unchanged. Locked. |
| D-061 | `GuideArt` is the only widget that decodes and draws a photo guide, and it decodes at the size the guide is drawn, in device pixels, capped at 1100 px. The studio preview renders through it instead of its own `Image.memory`. | A phone photo decoded at camera size is tens of megabytes of pixels for a thumbnail or a preview, which risks jank and a low-memory kill on older phones. The cap is the same 1100 px the conversion already uses, so nothing looks softer than the outline it becomes. The studio had grown a second decode path with its own `fit`, `gaplessPlayback` and `filterQuality`, which is exactly the duplication the bar forbids, and the two could drift. Tests pin the decoded width at a tile size, the cap, and that a built-in motif decodes nothing. Locked. |
| D-062 | The outline studio previews a converted outline on paper, and still shows a raw photo on the dark canvas. The outline's bytes are previewed, not the photo's. | Riv's bug report on 2 Dec 2026: converting worked but the studio showed no outline while the same outline traced fine. The conversion writes near-black ink (`#191612`) onto a transparent page, the studio's canvas was `#1C1916`, and its chrome is charcoal, so the ink was invisible; the trace stage had always put the guide on paper (`#F7F2E7`), which is why it looked right there. Every surface that shows a guide uses paper, so the studio was the odd one out. The test now pins both the previewed bytes and the surface colour, so a preview that silently keeps the photo, or hides the ink again, fails. Locked. |
| D-063 | A trace session always has an outline. Start tracing on home opens the outline studio when no outline is loaded and the trace route only when one is; the trace screen shows a "No outline yet" offer with a Choose an outline action over the camera preview, never a bare sheet. | Riv's direction on 2 Dec 2026: a new user could start a camera session with nothing to trace, which is a dead end dressed as a feature. The empty state sits above the stage rather than inside its transform, so it does not zoom or rotate with the preview, and its charcoal scrim keeps light text readable over a live camera. The old Start tracing cleared any loaded guide; it now keeps it, so a loaded outline opens the stage directly. Tests pin both branches on home, the empty state and its action on the trace screen, and stage tests load a guide so the sheet they measure still exists. Locked. |
| D-064 | The outline studio has a Thickness slider (1.0 to 4.0 working pixels, six steps, default 1.0) beside Detail. Thickness grows the edge alpha mask by a radius, scaled to the capped working size with a minimum of one pixel above hairline and a maximum of four; with an outline already made the conversion re-runs 180 ms after the slider settles, so the preview follows the hand. The preview and the trace guide stay the same bytes. | Riv's direction, 2 Dec 2026: the user should choose the sketch's line weight before tracing. Growing the mask is the cheapest honest way to thicken: the edges are found once and one separable max filter widens them, so nothing is re-detected with different numbers and no line can vanish. Thickening at paint time was rejected because the preview would then differ from the guide the stage traces; rasterising a stroke was rejected because the converter has no vector data to stroke. The minimum radius keeps the control alive on small photos, the four pixel cap keeps the boldest setting a line rather than a blob, and tests pin both ends: bolder inks more, nothing the hairline found disappears, and even the boldest leaves most of the page open. Default 1.0 keeps the previous look until the user moves it. Locked. |
| D-065 | The camera explanation is shown only when the permission is missing, never when it is granted. `CameraPort` gained `checkAccess()` (granted, denied, blocked) through `permission_handler` 13.0.2, and the trace screen starts straight away on granted. Denied shows the explanation once per visit and then the system ask; blocked shows the same sentence with an Open settings action, and returning from settings re-checks. | Riv found the modal on every Start tracing and every launch, because the screen explained unconditionally before starting and the camera plugin has no way to ask whether it already holds the permission. The explanation exists for the ask, so it now waits for the ask to be needed. permission_handler is the standard way to read that state without prompting; the plugin was already the camera adapter's dependency and nothing new reaches the user. Blocked is separated from denied because promising a system prompt that Android will not show is worse than sending the user where the fix is. Verified only against fakes. Locked. |
| D-066 | Start tracing always begins a new session: it clears any loaded guide and opens the outline picker, so it can never resume the studio's last outline, a lesson or a saved drawing. | Riv tapped Start tracing and got the previous outline back, which reads as a resumed session she did not ask for. A start action that keeps state is a resume action wearing a start label; the picker is one tap and makes every new trace begin with a chosen outline. The load-then-trace path (studio's Use as guide, lesson, library) is unchanged. Locked. |
| D-067 | The studio carries a Remove photo control on the chosen photo itself, which clears the photo, the outline and any failure and returns the screen to its empty state, keeping the chosen detail and thickness. A conversion that finishes after the photo was removed is discarded. | Riv could only replace a photo, never remove one, so a mis-picked photo kept the studio out of its empty state for the rest of the session. Detail and thickness stay because they describe the drawing the user wants, not the photo. The late-answer guard matters because the conversion runs in an isolate and can land after the clear. Locked. |
| D-068 | The merged Android manifest declares the camera and nothing the app uses no permission for: the camera plugin's RECORD_AUDIO, READ_EXTERNAL_STORAGE and WRITE_EXTERNAL_STORAGE entries are removed with `tools:node="remove"`, and microphone is declared not required. | rules.md section 13 and the build bar both forbid unnecessary permissions, and a debug permission dump on the phone showed the camera plugin merging in audio and storage permissions for video capture this app never does: it streams frames and reads a photo through the system picker. Removing them needs the declaration, not the dependency. INTERNET stays because it exists only in the debug and profile manifests for the tooling, and ACCESS_NETWORK_STATE is a normal (unprompted) permission declared by a transitive library, so removing it risks a SecurityException inside code this app does not own. Verified on the phone: the installed package now lists CAMERA only. Locked. |
| D-069 | PencilPilot's accent is the logo's own sunny yellow (`#FCD515`), the pencil mascot appears on Home beside the tagline and as the sticker in the library and gallery empty states, and the chrome reads rounder: card radius 22, control radius 16, primary buttons as pills. The deeper amber stays only for small text on paper, where the brand yellow would not carry contrast. | Riv's direction, 2 Dec 2026: the app was clean but boring, and the logo is the brand she chose. The colour is sampled from the logo's background so the launcher icon and the chrome cannot drift. The mascot is used in three places, not everywhere: on Home where it greets, and where an empty screen is a first impression; the outline studio and trace offers keep their own icons because the mascot would blur what they ask for. Resize and decode costs stay small: one 640px asset, decoded at the size drawn. Locked. |
| D-070 | Every launcher icon, the web icons, the favicon and the mascot asset are generated from the one chosen logo by `tool/make_icons.py`, which must be rerun and its output committed when the logo changes: legacy mipmaps are the logo itself, adaptive icons put the logo at 72% on a solid yellow background sampled from the logo, maskable web icons at 80%, and the iOS catalogue is filled from its own file names. | One logo, one generator, no hand-drawn icon sets that drift. The adaptive background is the logo's own corner colour, so the two layers meet with no seam at any mask shape, and the art sits inside Android's guaranteed 66dp safe zone. Generating from the asset rather than adopting flutter_launcher_icons keeps the dependency list unchanged for a one-off job. The script is committed so the result is reproducible. Locked. |

## Phase 0 build notes

- Structure is the Section 11 tree. Feature folders exist with `.gitkeep` because their screens belong to
  later phases; the shell and the flow routes are registered so navigation is real, not implied.
- `lib/shared/widgets/phase_placeholder.dart` renders the not-yet-built destinations. It exists so the
  scaffold can be run and inspected without inventing product screens or copy.
- Copy in this phase is limited to the screen names listed in spec Section 3 plus meta scaffolding text.
  Any real user-facing copy arrives with the phase that builds the screen, or as an open decision.

## Open decisions surfaced by this session

- OD-5 (application ID and Play title confirmation) now blocks nothing technically but must be settled
  before any release configuration or store listing work.
- OD-2, OD-3, OD-4 and OD-6 are untouched by Phase 0 and remain open for riv.
- OD-7 (test device availability, including an API 26 device), OD-8 (keep-screen-on as a package or a
  platform channel) and OD-9 (permission explanation and denial copy) are raised by the Phase 1 camera plan
  and need riv before the spike can produce a decision.
- Real folding hardware is not available, so the fold case is proven as a layout fact (the bar and the paper
  are measured from live constraints, so a size change re-lays them out) and not on a hinge device.
- The camera preview is wired and proven only over a fake port: no device, emulator or browser was available, so
  preview start time, torch, zoom, focus, orientation, sustained use and lifecycle on real hardware are still
  unmeasured. `PHASE_1_CAMERA_SPIKE.md` rows C1 to C14 stay open, and D-030's numbers stay provisional until they
  are measured.
- The Settings screen is still a `PhasePlaceholder`, so the Restore purchases button the Pro rule requires has no home
  yet. It lands with that screen in Phase 3, in the same step as the entitlement check, so the button cannot exist
  without the check it calls.
- OD-11 (UI copy on the new screens): every label, hint and empty-state sentence added with the full UI is provisional,
  written to make the screens usable and reviewable. Riv owns the final wording, and no new marketing copy was invented.
- OD-12 (grace period and account hold): whether a subscription that Play reports in its grace window keeps Pro, and for how
  long, is undecided and belongs with the Phase 3 billing step. The rule stays silent on it until riv decides; nothing in
  Phase 3 can ship around it.
- OD-10 (Pro verification backend) is new and blocks the Phase 3 billing step: it needs a chosen host for the
  verification endpoint, a Google Cloud service account with Play Developer API access, a Play Console
  subscription product, and a Play Integrity project, none of which exist yet. Until they do, the app has no
  entitlement path at all, which is the safe state the rule asks for.
