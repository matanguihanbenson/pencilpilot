# rules.md - PencilPilot
The single durable rule set for this repo. Read in full
before writing code, in every phase. If this file and
the full spec disagree, the spec wins and this file is
corrected in the same change. New durable rules are
added here in the change that settles them.

## 1. DRY - one implementation per behaviour
- Before writing a function, widget, controller or
  pipeline, search the codebase for one that does it.
  If it exists, reuse or extend it. Never write a second.
- If two implementations of one behaviour exist, delete
  one and point all callers at the survivor.
- When fixing a bug, search for the same logic elsewhere.
  Eliminate the duplicate first, then fix once.
- Named single implementations: TraceSessionController
  (all overlay state), the outline conversion pipeline,
  the toast system, the soft-delete query helper, the
  billing client.
- The build report lists every duplication found and
  removed, and every shared utility created.

## 2. Modular structure
- Feature-first folders under lib/features/. A feature
  owns its screens, state and tests. A feature never
  imports another feature's folder.
- Shared needs move to lib/core/ (services) or
  lib/shared/ (widgets). A widget used by two features
  lives in shared/, never copied into both.
- Presentation renders state and forwards actions only.
  Data access lives in repositories. Business rules live
  in controllers, never in widgets.
- A file does one job. If it starts doing two, split it.
- New content is data (packs), not code. New features
  are new folders, not edits spread across old ones.

## 3. Comments
- A comment explains why, not what. Rename first; comment
  only if the why is still not obvious.
- No comment that restates the code. No file-header
  summaries. No commented-out code - delete it, git
  keeps history. No TODO or FIXME without an owner and
  a condition. Update or delete a comment in the same
  change as its code.

## 4. Workarounds - root cause first
- Find the root cause before any fix. Timing hacks,
  forced rebuilds and artificial delays are last resorts.
- A workaround ships only with a note stating: the root
  cause, why this workaround, what the proper fix is,
  and when to revisit. No note, no merge.
- Never copy a workaround to another place unless the
  root cause is proven identical there.

## 5. Version pinning
- Flutter, Dart and every package are pinned to exact
  versions. The lockfile is committed. Never depend on
  an unpinned or end-of-life line.
- At the start of every phase, check for security
  releases on the pinned lines and apply them first.
- A package is adopted only if maintained and licence-
  compatible, after any spike the spec requires. Every
  adoption is recorded in DECISIONS.md with the rejected
  alternative.

## 6. Data and lifecycle
- Every record type covers add, view, edit, soft-delete
  and restore. Soft delete is a deletedAt timestamp;
  normal queries exclude it through the one shared
  helper. Permanent deletion happens only on the
  30-day expiry or an explicit confirmed action.
- Deleting a record never silently redirects a link.
  A drawing keeps its own saved image even if its
  template is removed from a pack.
- Migrations are versioned and tested against the
  previous release's fixture before any release build.

## 7. Errors
- Every error has a code in the core/errors catalogue,
  a cause and a fix. The user sees plain language: what
  happened, what it means, what to do next. The log
  keeps the full detail. Every shown error is logged.
- Generic failure text is forbidden anywhere in the app.

## 8. Privacy and permissions
- Permissions are requested in context, at the moment
  of use, with a one-sentence explanation first. Denial
  never dead-ends a flow.
- Camera frames and user photos never leave the device
  in v1. No ads and no data sale, ever, without a new
  recorded decision.
- Guest first: no account is asked for before it is
  needed. The only two gates are cloud backup and a
  subscription (D-075), and backing out of either leaves
  the guest working exactly as before.
- An account never becomes a condition for drawing,
  tracing, saving locally or reading the library. A
  signed-in session keeps drawings on the device, and
  signing out never removes them.
- No sign-in action ships that cannot complete: an
  account service, an OAuth client or a store flow that
  does not exist yet is shown as unavailable with a
  sentence saying why, never as a button that fails.

## 9. Copy and feedback
- No em-dashes in user-facing copy. American English.
  Never invent copy; flag missing copy as an open
  decision. Free and Pro states are always labelled in
  text, never by colour alone.
- One toast system. Every mutation shows success or
  error feedback. Delete toasts offer Undo.

## 10. QA and reporting
- The spec's 20 QA gates run on real devices, including
  a mid-range device at the minimum OS. Emulator-only
  results do not count for camera, performance or
  billing gates.
- Report per step and per phase: what was built,
  tested and failed, gates pass/fail, duplications
  removed, shared utilities created, versions installed,
  analyse and test results. Every finished step reports
  the analyze result and the test count, not just the
  phase. Never claim done on a failed gate.
- Before every commit, in every step: `flutter analyze`
  clean and the full `flutter test` suite passing. A
  test run skipped for that commit means no commit.
- Bug-free as far as tests can prove: a behaviour lands
  with the test that would fail if it broke, and a
  failing check is fixed at its cause, never skipped,
  weakened or silenced to make a run pass.
- Every screen and feature stays in its own module, with
  one implementation per behaviour (section 1). No
  duplicated logic across features, ever.
- Scalable and secure by default: new behaviour arrives
  as a new module rather than by widening an old one, and
  no secret, key or credential ever ships inside client
  code or a committed file.
- Smooth and optimized use is part of done: no
  avoidable rebuilds, no work on the frame that can be
  computed once, and the overlay stays interactive over
  a live preview.
- User photos and data stay on-device, and no permission
  is declared that the current feature does not use.
- Do not push or publish. Riv publishes to Google Play.

## 11. Logic reuse from researched apps
- Common-pattern logic may be reused where necessary,
  never wholesale: overlay transform, opacity, lock and
  zoom, edge detection, lesson step state, and patterns
  like them.
- Never copy code verbatim. Never lift a whole file or
  function as-is. Reimplement in our own Flutter code,
  in our own structure and words.
- Never reuse assets, artwork, lesson content, voice,
  text or branding, under any circumstances.
- Every reuse is recorded in DECISIONS.md in the session
  it happens: what logic, where it came from, and why
  reuse was necessary.
- Never name another app, product or company in anything
  public-facing: the repository description, README, store
  listing, screenshots or in-app text. PencilPilot is
  described only as our own app, never as inspired by, a
  clone of, or based on another app, and no such
  comparison appears anywhere a user can read it.
  Provenance belongs in the internal DECISIONS.md log,
  nowhere else (D-045, D-060).

## 12. Responsive layout
- No fixed pixel size and no fixed position for anything
  layout-critical. Size and position from the space the
  screen gives: MediaQuery, LayoutBuilder, Flexible,
  Expanded, fractions of the available width and height.
- Every screen works on phones, tablets, foldables and
  flip phones, in portrait and landscape, and re-lays
  itself out when the window, the fold or the rotation
  changes, including a fold opening or closing with the
  screen already built. Nothing caches the size it was
  first built at and nothing reads a size in initState.
- Controls, text and buttons stay usable at every size: no
  oversized chrome on a small phone and no clipped or
  cut-off content on a large one.
- The two allowed fixed numbers are a minimum tap target,
  which is an accessibility floor, and a breakpoint, which
  compares rather than sizes. Everything inside a
  breakpoint is still built from available space. A width
  that has to be reserved for content is measured from the
  live text style and text scale, never written as a
  literal.
- The system text setting is part of the size: a large one
  must never clip a label, a value or a button.
- A visual value still comes from the token file. A ratio
  belongs there as a ratio, not as a pixel size.
- The layout is proven at the extremes, not at one surface
  size: a cover-size screen, a tablet, the largest system
  text setting, and a live resize on the already-built
  screen.

## 13. Pro entitlement and integrity
- The app never decides Pro status by itself. No local
  flag, shared preference, asset, build flavor or in-app
  boolean unlocks Pro.
- Pro is checked against a trusted server that verifies
  the purchase with Google Play: Play Billing on the
  device, server-side verification through the Google
  Play Developer API, and an answer the app cannot mint.
  The check runs again when a Pro feature is used, not
  only at launch or at purchase.
- No secret key or API key lives in app code, assets or
  the repository. Verification credentials stay
  server-side.
- Release builds ship with Dart obfuscation and split
  debug info: `flutter build appbundle --release
  --obfuscate --split-debug-info=build/symbols`. The
  symbol directory stays off the store upload and out of
  the repository.
- Play Integrity API attestation goes with the
  entitlement check, so a modified or repackaged app
  cannot pass as genuine.
- Reverse engineering cannot be stopped outright. The
  goal is a cracked copy that is useless for Pro: it
  cannot fake a server-verified purchase, so Pro stays
  locked.
- Pro is never lost by a legitimate subscriber.
  Entitlement lives with the user's Google Play account and
  on our server, keyed to the user's account, and never
  only on the device.
- On every app start and on every sign-in, the app
  re-checks the purchase with Play and with the server and
  restores Pro automatically. No separate restore step is
  needed to get it back, and Settings also carries a
  Restore purchases button.
- Logging out and back in, closing the app, reinstalling,
  or moving to a new phone on the same Google account must
  bring Pro back. A device change is not a cancellation.
  A reinstall begins with no local state at all, so its
  first launch re-checks before any screen renders Pro or
  Free; nothing on the device is trusted to remember.
- An entitlement does not decay. Time since the last
  check, a new phone or a cleared cache cannot end Pro:
  only an answer from the server can, and that answer is
  Play reporting a refund or a revoked purchase.
- Every purchase is acknowledged, so Play does not refund
  a purchase the app never confirmed. The acknowledgement
  waits for the server answer and lands before Pro is
  granted, so a crash or a kill in between leaves a
  purchase Play can still refund, never a subscriber
  with a silent hole.
- Never silently downgrade a paying user because the phone
  is offline. Keep the last server-verified state and
  re-check when the connection returns. A cached
  entitlement is a copy of a server answer, never a flag
  the app can set for itself, so the rule above still
  holds while offline.
- If the signed-in Google account holds no purchase, say
  so plainly and offer restore, through the shared error
  catalogue (section 7). Never fail silently and never
  show a generic message. The same answer names a
  purchase Play reports as refunded or revoked as such,
  so a lapsed subscription is never described as a
  missing one.
- The check fails closed. No answer from the server is no
  Pro; the only exception is the last server-verified
  state, which is a copy of an answer and never a default
  of unlocked after a timeout, a network error or a
  missing Play Services.
- A test-only entitlement lives only under test/ and is
  never behind a runtime flag, a dart-define, a build
  flavor or a debug menu that a shipped build carries.
  There is no bypass to switch on.
- v1 has no app account (section 10, D-007), so the
  server keys an entitlement to the Play purchase token
  and the Google account Play reports for it. "Sign-in"
  in this section means the Play account in use on the
  device: a change of that account triggers the same
  re-check a launch does.
- One entry point owns the check. App start, a Play
  account change, a Pro feature being used and the
  Restore purchases button all call the same module, so
  a button tap and a launch can never disagree.
- No screen shows Free to a subscriber while a re-check
  is still running: it renders the last server-verified
  state until the answer arrives, then follows the
  answer.
- A paywall never offers a purchase that cannot be
  completed. Until the server-verified check exists, the
  plan screen is read only, says so in plain words, and
  has no store call, no price and no unlock.
