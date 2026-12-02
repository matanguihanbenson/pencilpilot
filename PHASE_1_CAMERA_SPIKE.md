# Phase 1 camera spike plan

Status: written, not run. The `camera` package is pinned at 0.12.2 and the preview is wired into the trace
stage at riv's direction (D-050), which replaces the hold in D-034/D-021 for the preview only. The rows below
are still owed on a device before any finding here counts: the plan, not the package choice, is what decides
the provisional numbers, torch, zoom, focus and lifecycle behaviour. Owner: riv runs the device passes; every
result is recorded back into this file.

## Why this spike exists

D-013 leaves the camera package, storage library and conversion pipeline to be chosen on device evidence.
The trace screen is the product's core surface, so the camera stack has to be proven against the four things
the overlay depends on: a preview that tracks a real sheet of paper, torch, zoom and focus. A package that
looks right in a simulator can still fail on a mid-range phone with a legacy camera HAL.

This spike also settles the numbers D-030 marked provisional: overlay scale range, default opacity and whether
the torch and zoom controls are usable one-handed while tracing.

## What it decides

1. The camera package, recorded in DECISIONS.md with the rejected alternative.
2. Whether preview, torch, zoom and focus meet the trace screen's needs on the test device.
3. Whether keep-screen-on needs a package or a small platform channel.
4. The provisional numbers in D-030, confirmed or amended with the measured values.
5. Whether the adapter interface in `TRACE_SESSION_CONTRACT.md` needs any intent beyond torch, zoom and
   focus point to drive the device.

## What it does not decide

- The photo-to-outline pipeline and storage library (Phase 2).
- Billing (Phase 3) and lesson content (Phase 4).
- Any user-facing copy. Permission explanations and error text are product copy and are flagged, never
  invented here.

## Prerequisites

- One mid-range Android device, ideally at or near API 26, which is the minimum in the spec. If only a newer
  device is available, run on it and record the gap as a limitation; rules.md section 10 forbids counting
  emulator results for camera gates.
- USB debugging enabled, `adb devices` showing the device, screen recording available.
- Builds run in profile mode (`flutter run --profile`). Debug mode frame timings are not evidence.
- Record per device: model, Android version and API level, chipset, RAM, camera API level, number of camera
  IDs, and whether the device has a physical flash on the rear camera.

## Test matrix

Every row gets a result line in this file: what was seen, the measured value, pass or fail, and the date.
Thresholds marked provisional are placeholders set before measurement; the spike replaces them with the
measured baseline or with a number justified by what tracing needs.

| ID | Area | Procedure | Measurement | Provisional pass |
|---|---|---|---|---|
| C1 | Preview start | Open the trace screen cold, three times, with the app already installed | Time from screen entry to first camera frame on screen | First frame within 2 s every run |
| C2 | Preview correctness | Hold the phone over a sheet of paper at reading distance | Aspect correct, no stretch, no visible tearing while a still image is composited over it | Paper looks square, no tearing during a 60 s hold |
| C3 | Legibility | Fill the frame with a sheet of paper and look at pencil-thin printed lines | Are thin lines resolved at arm's length | Thin printed lines are distinguishable without leaning in |
| C4 | Torch | Toggle torch on, trace for 10 minutes, toggle off | Torch state changes on first tap, stays on, device temperature and any OS torch timeout | No unwanted off, no thermal warning in 10 min |
| C5 | Zoom | Step zoom from minimum to maximum in the control, then pinch the overlay separately | Device zoom factor range reported by the plugin, number of usable steps, legibility at each end, and that overlay zoom never moves the camera | At least three usable steps, no visible focus hunting between steps |
| C6 | Focus and exposure | Tap-to-focus on paper at near and far distance, then trace while the hand moves in frame | Whether focus locks, how often it hunts, whether exposure re-adjusts when the hand shadows the paper | Focus holds through a 60 s trace with a hand in frame |
| C7 | Lifecycle | Background and foreground mid-session, screen lock and unlock, incoming call, task removal from recents | Whether preview resumes, whether overlay state survives, whether the camera is released when backgrounded | Preview returns within 2 s on resume, overlay state unchanged, camera released on background |
| C8 | Permissions | First ask, deny, deny twice, revoke in settings, return to app | Whether the explanation appears before the OS dialog, what the OS dialog offers, what the screen shows after each denial | Every denial path shows a coded, actionable state and a route to settings, no dead end |
| C9 | Orientation | Locked portrait use, then physically rotate the device and return | Whether preview rotates or letterboxes, whether the overlay stays aligned to the paper | Overlay and preview stay aligned in the supported orientation |
| C10 | Sustained use | 15 minutes of continuous tracing with torch on for half of it | Frame timings, memory growth, thermal state, battery drop | No camera stall, no memory growth across the run, no thermal shutdown |
| C11 | Keep screen on | Trace without touching the screen for 5 minutes | Whether the display sleeps | Display stays awake for the whole session |
| C12 | Low light | Paper on a desk at night with room light only, then torch on | Paper and overlay contrast, whether thin lines are still traceable | Paper readable and overlay visible in both conditions |
| C13 | Overlay composite cost | Move, zoom, rotate and flip the overlay over the live preview using the existing controller state | Frame timings with and without the overlay, and whether gestures stay responsive | Gestures respond without visible lag while the preview is live |
| C14 | Camera selection | Enumerate cameras, open rear then front, reopen rear | Whether the rear camera is chosen by default, switch cost, whether a missing camera degrades cleanly | Rear chosen by default, a missing camera produces a coded error, not a crash |

## Evidence to keep

Video, screenshots, logcat and timing notes go to `phase1-spike-evidence/`, beside the project folder and
outside this repo,
so the repository stays small. This file keeps the conclusions, the measurements and the file names. The
same rule as the research package applies: evidence is referenced, not committed.

## How results turn into decisions

| Result | Decision record |
|---|---|
| One package passes C1 to C14 on the test device | Adopt and pin it, record the rejected alternative, note the running device |
| A package fails a single gate with a workaround | Ship only with the four-part workaround note required by rules.md section 4 |
| Every candidate fails focus or torch | Reopen D-013 with the failing measurements, do not silently accept a worse flow |
| Zoom or focus needs controls the contract does not have | Add the intent to `TRACE_SESSION_CONTRACT.md` first, then implement |
| The device is not available | Phase 1 stays open. No package is added to compensate for not testing |

## Exit criteria for this phase

- Every row C1 to C14 has a recorded result, including the ones that fail.
- One camera package is adopted and pinned, or the phase is explicitly reported as blocked.
- D-030's provisional numbers are confirmed or amended with device values.
- The trace screen renders preview plus overlay state with no widget keeping its own copy
  (`TRACE_SESSION_CONTRACT.md`, invariants section).
- The 20 QA gates that touch camera, performance and lifecycle have run at least once on the device.

## Open decisions to settle with this spike

- OD-7: which device or devices riv can make available, and whether an API 26 device is reachable at all.
- OD-8: keep-screen-on as a small package or as a platform channel, decided by whether the chosen camera
  package already brings a suitable dependency.
- OD-9: the one-sentence permission explanation and the denial copy. Product copy, so riv approves it.
