# AGENTS.md - PencilPilot
Read this file, rules.md and DECISIONS.md in full before
writing code, in every build phase. Update DECISIONS.md
after finishing each session: what was decided, what was
built, what remains open.

## What this app is
PencilPilot is an original Flutter trace-drawing tutor:
a template is composited over the live camera view of a
sheet of paper and the user traces it by hand. Clean-room
product: never copy code verbatim, or any assets, artwork,
lessons, voice, text or branding. Common-pattern logic
(overlay transform, opacity, lock, zoom, edge detection,
lesson step state) may be reused only reimplemented in
our own Flutter code, each reuse logged in DECISIONS.md.

## Stack
Flutter (stable, exact version pinned in Phase 0 and
recorded in DECISIONS.md), Dart, Android first (API 26+),
Play Billing via the official in-app-purchase plugin.
Pin every package exactly; commit the lockfile.

## Structure
Feature-first: lib/features/<feature>/ per feature,
lib/core/ for services, lib/shared/ for widgets used by
2+ features. A feature never imports another feature's
folder. Pages compose; repositories hold data access.

## Non-negotiables
- DRY: search before writing; one implementation per
  behaviour. One overlay controller, one conversion
  pipeline, one toast system, one soft-delete helper.
- Comments explain why, not what. No commented-out code.
  No TODO without an owner and a condition.
- Root cause first. A workaround ships only with a note:
  cause, why this fix, the proper fix, when to revisit.
- Every error has a code, a cause and a fix. No generic
  failure message ever ships. Every mutation shows a
  toast through the one shared system; nothing is silent.
- Local-first and offline: no photo ever leaves the
  device in v1. Guest-first accounts are allowed only as
  D-073 to D-075 record: sign-in is asked for at cloud
  backup and at a subscription, never before, and the
  account session is local until the account service
  exists (OD-13).
- Copy: no em-dashes, American English, never invent copy.

## QA and reporting
All 20 QA gates run on real devices before any claim of
done. Report pass/fail per gate, what was built and what
failed, duplications removed, and versions installed.

## What NOT to do
Do not invent anything not in the spec. No ads, no digital
canvas, and no backend or cloud storage until OD-13 is
decided; guest-first accounts exist only as D-073 to D-075
record. Do not push or publish
to Google Play - riv publishes. Touch no other repo.
