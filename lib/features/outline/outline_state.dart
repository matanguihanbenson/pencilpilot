import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_error_code.dart';
import '../../core/errors/app_failure.dart';
import '../../core/logging/app_log.dart';
import '../../core/storage/debounced_writer.dart';
import 'outline_converter.dart';
import 'outline_store.dart';
import 'photo_picker_port.dart';

/// Everything the outline studio shows. Immutable, owned by one controller, so
/// the screen can be rebuilt or resized without losing the chosen photo.
@immutable
class OutlineState {
  const OutlineState({
    this.photo,
    this.outline,
    this.detail = 1,
    this.thickness = minOutlineThickness,
    this.busy = false,
    this.failure,
  });

  final Uint8List? photo;
  final Uint8List? outline;
  final double detail;

  /// How wide the ink is drawn, in working pixels (D-064).
  final double thickness;
  final bool busy;
  final AppFailure? failure;

  bool get hasPhoto => photo != null;
  bool get hasOutline => outline != null;

  /// Anything in the studio to show: a chosen photo or a restored outline. A
  /// restored outline has no photo, so converting again needs a new one.
  bool get hasContent => hasPhoto || hasOutline;

  OutlineState _copy({
    Uint8List? photo,
    bool clearPhoto = false,
    Uint8List? outline,
    bool clearOutline = false,
    double? detail,
    double? thickness,
    bool? busy,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return OutlineState(
      photo: clearPhoto ? null : (photo ?? this.photo),
      outline: clearOutline ? null : (outline ?? this.outline),
      detail: detail ?? this.detail,
      thickness: thickness ?? this.thickness,
      busy: busy ?? this.busy,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

/// The outline read from the store before the first frame, overridden by `main`
/// (D-078).
final restoredOutlineProvider = Provider<OutlineDraft?>((ref) => null);

final outlineControllerProvider =
    NotifierProvider<OutlineController, OutlineState>(OutlineController.new);

class OutlineController extends Notifier<OutlineState> {
  /// The same visible range the trace session clamps opacity to: a faint guide
  /// through to every edge the photo has.
  static const minDetail = 0.2;
  static const maxDetail = 2.0;

  /// Long enough that dragging the slider does not queue a conversion per pixel
  /// of travel, short enough that the preview follows the hand (D-064).
  static const reconvertDelay = Duration(milliseconds: 180);

  Timer? _reconvert;
  final _writer = DebouncedWriter();

  /// The last store write, so a caller that must not lose the outline can wait.
  Future<void> get saved => _writer.saved;

  @override
  OutlineState build() {
    ref.onDispose(() {
      _reconvert?.cancel();
      _writer.dispose();
    });

    final restored = ref.watch(restoredOutlineProvider);
    if (restored == null) return const OutlineState();

    return OutlineState(
      outline: restored.outline,
      detail: restored.detail.clamp(minDetail, maxDetail).toDouble(),
      thickness: restored.thickness.clamp(minOutlineThickness, maxOutlineThickness).toDouble(),
    );
  }

  Future<void> pickPhoto() async {
    try {
      final bytes = await ref.read(photoPickerProvider).pickPhoto();
      if (bytes == null) return;
      state = state._copy(photo: bytes, outline: null, clearOutline: true, clearFailure: true);
      // The stored outline belonged to the photo just replaced, so it goes.
      _persistSoon();
    } on AppFailure catch (failure) {
      _fail(failure);
    } catch (error) {
      _fail(AppFailure(AppErrorCode.imageUnsupported, cause: error, detail: 'photo_pick_failed'));
    }
  }

  void setDetail(double value) {
    state = state._copy(detail: value.clamp(minDetail, maxDetail).toDouble());
    _persistSoon();
  }

  /// Sets how thick the guide lines are drawn. With an outline already made the
  /// preview follows the slider, so the sketch is chosen before tracing starts;
  /// the conversion is the same one that made it, with a wider ink (D-064).
  void setThickness(double value) {
    final thickness = value.clamp(minOutlineThickness, maxOutlineThickness).toDouble();
    if (thickness == state.thickness) return;

    state = state._copy(thickness: thickness);
    _persistSoon();
    if (!state.hasOutline) return;

    _reconvert?.cancel();
    _reconvert = Timer(reconvertDelay, () => unawaited(convert()));
  }

  /// Puts the studio back to its empty state: no photo, no outline, no error.
  /// The chosen detail and thickness stay, because they describe the drawing
  /// the user wants, not the photo they happened to pick (D-065).
  void clearPhoto() {
    _reconvert?.cancel();
    state = state._copy(
      clearPhoto: true,
      clearOutline: true,
      clearFailure: true,
      busy: false,
    );
    _persistSoon();
  }

  Future<void> convert() async {
    final photo = state.photo;
    if (photo == null || state.busy) return;

    state = state._copy(busy: true, clearFailure: true);
    try {
      final outline = await ref.read(outlineConverterProvider).convert(
            photo,
            detail: state.detail,
            thickness: state.thickness,
          );
      // The photo may have been removed while the isolate was working, and a
      // late answer must not put an outline back on an empty studio.
      if (!state.hasPhoto) return;
      state = state._copy(outline: outline, busy: false);
      _persistSoon();
    } on AppFailure catch (failure) {
      _fail(failure);
    } catch (error) {
      _fail(AppFailure(AppErrorCode.conversionFailed, cause: error, detail: 'conversion_threw'));
    }
  }

  void _fail(AppFailure failure) {
    AppLog.error(failure.code, cause: failure.cause, detail: failure.detail);
    if (!state.hasPhoto) return;
    state = state._copy(busy: false, failure: failure);
  }

  /// Writes the outline now, for a caller that needs it on disk before it
  /// continues.
  Future<void> flush() => _writer.flush(_write);

  void _persistSoon() {
    _writer.schedule(_write);
  }

  /// Builds the draft at write time, so a burst of slider changes stores the
  /// value the user stopped on.
  Future<void> _write() {
    return ref.read(outlineStoreProvider).write(
          OutlineDraft(
            outline: state.outline,
            detail: state.detail,
            thickness: state.thickness,
          ),
        );
  }
}
