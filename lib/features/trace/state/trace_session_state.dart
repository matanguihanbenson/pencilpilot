import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';

/// Where the camera preview stands for this session. The screen renders its
/// fallback from this rather than from a widget's own flag, so a failed start
/// cannot leave the stage half switched (`TRACE_SESSION_CONTRACT.md`).
enum TracePreviewStatus { starting, ready, unavailable }

/// Everything the overlay can be. Immutable on purpose: the controller holds the
/// only reference and replaces it, so no widget can mutate overlay state behind
/// the controller's back.
///
/// There is exactly one way to reach a new state, and it is through the guarded
/// commands below. The value constructor and the field-copy helper are private,
/// because a public `copyWith` would let any caller assemble a moved state and
/// label it locked, which defeats the lock. A locked state can still exist at any
/// placement (that is a snapshot: position the overlay, then lock it), but it
/// cannot be moved afterwards through this surface.
///
/// Scale and rotation are applied about the overlay's centre, which is why
/// zooming never moves the centre and needs no offset arithmetic.
@immutable
class TraceSessionState {
  /// A fresh, unlocked session at its starting placement.
  const TraceSessionState() : this._();

  const TraceSessionState._({
    this.offset = Offset.zero,
    this.scale = 1,
    this.rotation = 0,
    this.flipped = false,
    this.opacity = defaultOpacity,
    this.locked = false,
    this.showGrid = false,
    this.preview = TracePreviewStatus.starting,
    this.cameraFailure,
  });

  /// Implementation range, not a product promise: wide enough for a full page
  /// inset and for tracing a small detail, narrow enough that the overlay can
  /// never be lost off screen or shrunk to nothing.
  static const minScale = 0.3;
  static const maxScale = 4.0;

  /// A faint guide still visible on paper, up to a solid reference.
  static const minOpacity = 0.05;
  static const maxOpacity = 1.0;
  static const defaultOpacity = 0.5;

  final Offset offset;
  final double scale;
  final double rotation;
  final bool flipped;
  final double opacity;
  final bool locked;
  final bool showGrid;
  final TracePreviewStatus preview;
  final AppFailure? cameraFailure;

  /// True once the overlay differs from its starting placement.
  bool get isTransformed =>
      offset != Offset.zero || scale != 1 || rotation != 0 || flipped;

  /// One update from a two-finger gesture: the composition of the three
  /// continuous values lives here so the gesture layer never adds its own.
  TraceSessionState applyGesture({
    Offset panDelta = Offset.zero,
    double scaleFactor = 1,
    double rotationDelta = 0,
  }) {
    if (locked) return this;
    return _copyWith(
      offset: offset + panDelta,
      scale: _clampScale(scale * scaleFactor),
      rotation: rotation + rotationDelta,
    );
  }

  TraceSessionState panBy(Offset delta) => applyGesture(panDelta: delta);

  TraceSessionState setScale(double value) {
    if (locked) return this;
    return _copyWith(scale: _clampScale(value));
  }

  TraceSessionState zoomBy(double factor) => applyGesture(scaleFactor: factor);

  TraceSessionState rotateBy(double radians) => applyGesture(rotationDelta: radians);

  TraceSessionState toggleFlip() {
    if (locked) return this;
    return _copyWith(flipped: !flipped);
  }

  /// Opacity stays adjustable while locked: fading the guide out to check your
  /// own lines is the point of the control, and it cannot move the overlay.
  TraceSessionState setOpacity(double value) {
    return _copyWith(opacity: value.clamp(minOpacity, maxOpacity).toDouble());
  }

  TraceSessionState toggleGrid() => _copyWith(showGrid: !showGrid);

  TraceSessionState toggleLock() => _copyWith(locked: !locked);

  /// Adapter only: a frame source exists for this session, so the stage shows
  /// the live preview and the last failure is cleared.
  TraceSessionState previewStarted() => _withPreview(TracePreviewStatus.ready, null);

  /// Adapter only: no preview can run, so the stage keeps the flat backdrop and
  /// carries the coded reason to the screen.
  TraceSessionState previewFailed(AppFailure failure) =>
      _withPreview(TracePreviewStatus.unavailable, failure);

  /// Adapter only: the sensor was released for a moment, for example while the
  /// app is in the background, so the stage drops to the flat backdrop until a
  /// preview starts again.
  TraceSessionState previewStopped() => _withPreview(TracePreviewStatus.starting, null);

  /// Double-tap and the reset control. Refused while locked, like every other
  /// transform, and it keeps the grid preference because that is a setting.
  TraceSessionState reset() {
    if (locked) return this;
    return TraceSessionState._(showGrid: showGrid);
  }

  TraceSessionState _copyWith({
    Offset? offset,
    double? scale,
    double? rotation,
    bool? flipped,
    double? opacity,
    bool? locked,
    bool? showGrid,
    TracePreviewStatus? preview,
    AppFailure? cameraFailure,
  }) {
    return TraceSessionState._(
      offset: offset ?? this.offset,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      flipped: flipped ?? this.flipped,
      opacity: opacity ?? this.opacity,
      locked: locked ?? this.locked,
      showGrid: showGrid ?? this.showGrid,
      preview: preview ?? this.preview,
      cameraFailure: cameraFailure ?? this.cameraFailure,
    );
  }

  /// Preview status needs to clear its failure, which `??` cannot express, so
  /// the three adapter transitions build the state through one helper.
  TraceSessionState _withPreview(TracePreviewStatus status, AppFailure? failure) {
    return TraceSessionState._(
      offset: offset,
      scale: scale,
      rotation: rotation,
      flipped: flipped,
      opacity: opacity,
      locked: locked,
      showGrid: showGrid,
      preview: status,
      cameraFailure: failure,
    );
  }

  static double _clampScale(double value) => value.clamp(minScale, maxScale).toDouble();

  @override
  bool operator ==(Object other) {
    return other is TraceSessionState &&
        other.offset == offset &&
        other.scale == scale &&
        other.rotation == rotation &&
        other.flipped == flipped &&
        other.opacity == opacity &&
        other.locked == locked &&
        other.showGrid == showGrid &&
        other.preview == preview &&
        other.cameraFailure == cameraFailure;
  }

  @override
  int get hashCode => Object.hash(
        offset,
        scale,
        rotation,
        flipped,
        opacity,
        locked,
        showGrid,
        preview,
        cameraFailure,
      );
}
