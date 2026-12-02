# TraceSessionController contract

The durable agreement between the trace screen, the camera adapter and `TraceSessionController`. The
controller is the single owner of trace state (D-008, rules.md section 1). This file states what it owns, what
it must never own, and the invariants that are tested. A screen that keeps its own copy of any field below is
a bug against this contract, not a style choice.

Current implementation: `lib/features/trace/state/trace_session_state.dart` (immutable state and all
arithmetic) and `trace_session_controller.dart` (the Riverpod notifier). Preview status and camera failure are
implemented (`lib/features/trace/camera/`). Sections marked **planned** describe the torch, zoom and focus
intents, which arrive with the device spike and are not in the code yet.

## Boundary

```
trace screen  ->  reads state, forwards gestures and control taps
                    |
                    v
        TraceSessionController  (owns session state, no hardware)
                    ^
                    |  reports preview started, stopped or failed
        TraceCameraSession  (adapter: owns the preview handle, applies intents)
                    |
                    v
        CameraPort  (the only code that touches the camera plugin)
```

- The controller never holds a plugin object, a `CameraController`, a texture id or a file path.
- The adapter is the only code that talks to the camera plugin. In code that is `TraceCameraSession` over a
  `CameraPort`; it reads intents from the controller and reports outcomes back through controller commands,
  never by mutating state directly.
- The screen owns no camera state of its own: it asks the port whether a camera exists, shows the permission
  explanation, and paints whatever the session state says to paint.
- `CameraPort` lives in `lib/features/trace/camera/` while only the trace feature uses a camera. If a second
  feature needs one, it moves to `lib/core/` in the change that adds the second user (rules.md section 2).

The presentation layer is five widgets in `lib/features/trace/widgets/`: `TraceStage` (backdrop plus a
clipped, interactive overlay), `TraceBackdrop` (the live preview once `preview` is ready, otherwise the flat
surface with a coded notice), `TraceOverlay` (the transform, opacity, flip and grid), `TraceGestureLayer`
(pointer input to controller commands) and `TraceControls` (lock, grid and opacity, forwarded to the same
controller). The controls keep no state of their own, so their tests hold whether the stage is a stand-in or
a live preview. The stage takes its backdrop as a parameter rather than a camera, so the same widgets run
over the preview and over the fallback without a rewrite.

## State the controller must own

Overlay state, preview status and camera failure are implemented. Torch, zoom and focus are planned and land
with the device spike, and so does the adapter that applies them.

| Field | Type | Default | Invariant | Under lock |
|---|---|---|---|---|
| `offset` | `Offset` | `Offset.zero` | Free, in logical pixels of the preview viewport | Refused |
| `scale` | `double` | `1.0` | Clamped to 0.3 to 4.0 (D-030, revisited on device) | Refused |
| `rotation` | `double` | `0.0` | Radians, accumulates without wrapping | Refused |
| `flipped` | `bool` | `false` | Horizontal mirror only; the spec lists no vertical flip | Refused |
| `opacity` | `double` | `0.5` | Clamped to 0.05 to 1.0 | Allowed |
| `locked` | `bool` | `false` | Freezes the transform layer and hides the gesture layer | Toggled here |
| `showGrid` | `bool` | `false` | Thirds grid over the overlay, a setting rather than a transform | Allowed |
| `torchOn` | `bool` | `false` | **Planned.** Requested torch state, not the hardware's actual state | Allowed |
| `zoom` | `double` | `1.0` | **Planned.** Requested camera zoom factor; the adapter clamps to the device range and reports the applied value back | Allowed |
| `focusPoint` | `Offset?` | `null` | **Planned.** Normalized 0 to 1 in preview space, or null when focus rests on the default point | Allowed |
| `preview` | enum | `starting` | `starting`, `ready`, `unavailable`; drives what the stage paints instead of conditional widgets | Read only |
| `cameraFailure` | `AppFailure?` | `null` | Coded error from the adapter, cleared when a preview becomes ready or the sensor is released | Read only |

`torchOn`, `zoom` and `focusPoint` are intents. The controller records what the user asked for; the device
decides what it can do, and the adapter reports back. This is what keeps the controller testable with a fake
port and no hardware.

Not owned here: lesson step state. Lesson flow arrives in Phase 4, and when it does it lives in this
controller as the lesson session, never in a widget (rules.md section 1). It is called out now so nobody
adds a second session object later.

Not persisted yet (D-031). The resume record from spec Section 10 lands with the storage choice in Phase 2,
serialising this same state rather than a parallel copy.

## Commands

Implemented in `TraceSessionController` today:

| Command | Effect | Guarded |
|---|---|---|
| `applyGesture({panDelta, scaleFactor, rotationDelta})` | One update from a two-finger gesture, composed in one place | Returns unchanged state when locked |
| `panBy(delta)` | Adds to `offset` | Locked |
| `setScale(value)` | Sets `scale`, clamped | Locked |
| `zoomBy(factor)` | Multiplies `scale`, clamped | Locked |
| `rotateBy(radians)` | Adds to `rotation` | Locked |
| `toggleFlip()` | Mirrors horizontally | Locked |
| `setOpacity(value)` | Sets `opacity`, clamped | Always allowed |
| `toggleGrid()` | Shows or hides the thirds grid | Always allowed |
| `toggleLock()` | Flips `locked` | Always allowed |
| `reset()` | Clears offset, scale, rotation, flip and opacity, keeps `showGrid` | Locked |
| `reportPreviewStarted()` | Sets `preview` to ready and clears `cameraFailure` | Adapter only |
| `reportCameraFailure(AppFailure)` | Sets `preview` to unavailable with a coded error, logged through `AppLog` | Adapter only |
| `reportPreviewStopped()` | Sets `preview` back to starting and clears `cameraFailure`, for a released sensor | Adapter only |

Planned, added with the device spike:

| Command | Effect | Guarded |
|---|---|---|
| `setTorch(bool)` | Records the request, adapter applies it | Always allowed |
| `setZoom(double)` | Records the requested factor, adapter applies and reports the clamped value | Always allowed |
| `focusAt(Offset)` | Records a normalized focus point, adapter applies it | Always allowed |

Every mutation replaces the state with a new instance, so a rebuild happens only when something changed.

## Gesture input

- `TraceGestureLayer` builds a `GestureDetector` only while the session is unlocked, so a locked overlay has
  no recogniser to route around the guard.
- It holds no session state. Its two fields only convert the recogniser's cumulative `scale` and `rotation`
  into the per-update deltas `applyGesture` expects.
- The scale recogniser reports its values relative to the moment it accepts the gesture, after touch slop, so
  a raw pinch does not produce an exact absolute factor. Clamping and locking therefore live in the state,
  where they are exact, and gesture tests assert direction, clamping and reset rather than pixel maths.
- Double tap calls `reset` through the controller. While locked the layer is absent, so double tap does
  nothing, which is the same rule the state enforces.

## Gesture arithmetic rules

- Units: offsets in logical pixels, rotation in radians, scale as a multiplier.
- Scale and rotation are applied about the overlay's centre, which is why zooming never needs offset
  arithmetic. The widget must therefore compose `translate(offset)`, then `rotate`, then `scale`, all about
  the centre. Scaling about a corner instead will drift against these rules.
- Lock gating lives in the state functions, not in the widgets, so no caller can route around it.
- There is exactly one clamp for scale and one for opacity.

## Invariants to test

1. A locked session refuses pan, scale, rotation, flip, gesture updates and reset, and allows opacity, grid,
   torch, zoom and focus.
2. Scale and opacity never leave their ranges, from gestures or from direct setters.
3. An accepted command returns a new state instance; a refused one returns the same instance untouched, so a caller can tell "nothing happened" from "it moved by zero".
4. `reset` restores the starting placement and default opacity and keeps the grid preference.
5. Lock cannot be bypassed: the state has no public value constructor and no public `copyWith`, so a
   transformed state can only be reached through the commands above, all of which check the lock. A locked
   state may hold any placement (position, then lock), but no surface exists that moves it afterwards.
6. The controller is the only writer: widgets read and forward, adapters report.
7. A camera failure reaches the screen as a coded `AppFailure`, never as generic text, and is logged.
8. Overlay state survives a screen rebuild and a resume within the session; it is not recreated by a widget.

Invariants 1 to 6 are covered by `test/features/trace/` today: the state and controller tests cover 1 to 5,
and invariant 6 by driving a real drag and then resetting through the controller, which puts the rendered
template back at its starting rect. A widget or gesture layer holding its own copy of the transform would
have left it where the gesture put it. Invariant 7 is covered by the fake port in
`test/support/fake_camera_port.dart`: `trace_camera_session_test.dart` proves each outcome reaches the
controller as its own code, and `trace_screen_test.dart` proves the code is what the stage shows when the
preview cannot start. Invariant 8 is still open: the session lives in a provider that outlives the widget
tree, but no test rebuilds the screen and asserts the overlay did not move, and background and resume need
a device.

Restoring a saved session will need one deliberate, named entry point that builds a state from stored values,
since the value constructor is private. It is not added now (D-031); when storage lands it is added here
first, it is the only such constructor, and it is tested against a locked fixture so restore cannot smuggle
in a bypass.

## Test obligations still open

- A fake `CameraPort` that records applied intents, proving the adapter applies torch, zoom and focus in the
  order the controller requested them and mirrors back clamped values. The fake exists for the preview; the
  intents arrive with the device spike.
- Lifecycle on hardware: the sensor is released on background and on dispose (both covered against the fake
  port), and the preview comes back within 2 s on resume with the overlay state unchanged (C7, unmeasured).

Done: adapter failure mapping, including a plugin error that is not a `CameraException`; the preview that
starts, stops and starts again; and a preview that cannot start at all falling back to the flat backdrop.

Done: every visual value is driven from the controller by the overlay tests (rects for pan, scale and
rotation, the flip through an off-centre mark, opacity, a grid that stays fixed while the overlay moves, and
one that reads the stage's rendered pixels to show the guides paint over the template rather than under it),
and the gesture test above proves a controller reset reaches the screen, so no widget keeps its own copy.

## Open questions for the device spike

- Whether `zoom` should be a factor or a step index. The adapter reports the device range, so the contract
  keeps a factor and lets the control map steps onto it.
- Whether `focusPoint` should also carry an exposure point. The spec says tap to adjust focus and exposure, so
  the default is that one tap sets both; the spike confirms whether devices need them separated.
