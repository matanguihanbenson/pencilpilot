import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';

void main() {
  const initial = TraceSessionState();
  const locked = TraceSessionState(locked: true);

  group('defaults', () {
    test('a new session is centred, unrotated, unflipped and unlocked', () {
      expect(initial.offset, Offset.zero);
      expect(initial.scale, 1);
      expect(initial.rotation, 0);
      expect(initial.flipped, isFalse);
      expect(initial.opacity, TraceSessionState.defaultOpacity);
      expect(initial.locked, isFalse);
      expect(initial.showGrid, isFalse);
      expect(initial.isTransformed, isFalse);
    });
  });

  group('gesture arithmetic', () {
    test('pan accumulates across updates', () {
      final moved = initial.panBy(const Offset(10, 5)).panBy(const Offset(-2, 3));

      expect(moved.offset, const Offset(8, 8));
      expect(moved.isTransformed, isTrue);
    });

    test('zoom multiplies and clamps to the working range', () {
      expect(initial.zoomBy(2).scale, 2);
      expect(initial.zoomBy(2).zoomBy(0.5).scale, 1);
      expect(initial.zoomBy(100).scale, TraceSessionState.maxScale);
      expect(initial.zoomBy(0.001).scale, TraceSessionState.minScale);
      expect(initial.setScale(99).scale, TraceSessionState.maxScale);
      expect(initial.setScale(0.01).scale, TraceSessionState.minScale);
    });

    test('rotation accumulates', () {
      final turned = initial.rotateBy(math.pi / 2).rotateBy(math.pi / 2);

      expect(turned.rotation, closeTo(math.pi, 1e-12));
    });

    test('flip toggles', () {
      expect(initial.toggleFlip().flipped, isTrue);
      expect(initial.toggleFlip().toggleFlip().flipped, isFalse);
    });

    test('one gesture update applies pan, scale and rotation together', () {
      final moved = initial.applyGesture(
        panDelta: const Offset(5, -5),
        scaleFactor: 1.5,
        rotationDelta: math.pi / 4,
      );

      expect(moved.offset, const Offset(5, -5));
      expect(moved.scale, 1.5);
      expect(moved.rotation, closeTo(math.pi / 4, 1e-12));
    });
  });

  group('opacity and grid', () {
    test('opacity clamps to a visible range', () {
      expect(initial.setOpacity(0.9).opacity, 0.9);
      expect(initial.setOpacity(5).opacity, TraceSessionState.maxOpacity);
      expect(initial.setOpacity(-1).opacity, TraceSessionState.minOpacity);
    });

    test('grid starts off and toggles', () {
      expect(initial.showGrid, isFalse);
      expect(initial.toggleGrid().showGrid, isTrue);
      expect(initial.toggleGrid().toggleGrid().showGrid, isFalse);
    });

    test('opacity and grid stay available while the overlay is locked', () {
      expect(locked.setOpacity(0.2).opacity, 0.2);
      expect(locked.toggleGrid().showGrid, isTrue);
    });
  });

  group('lock gating', () {
    test('lock toggles both ways', () {
      expect(initial.toggleLock().locked, isTrue);
      expect(initial.toggleLock().toggleLock().locked, isFalse);
    });

    test('every transform is refused while locked', () {
      expect(locked.panBy(const Offset(40, 40)), same(locked));
      expect(locked.setScale(2), same(locked));
      expect(locked.zoomBy(2), same(locked));
      expect(locked.rotateBy(math.pi), same(locked));
      expect(locked.toggleFlip(), same(locked));
    });

    test('a gesture update changes nothing while locked', () {
      final attempt = locked.applyGesture(
        panDelta: const Offset(30, 30),
        scaleFactor: 2,
        rotationDelta: math.pi / 2,
      );

      expect(attempt, locked);
    });

    test('unlocking restores every gesture', () {
      final unlocked = locked.toggleLock();
      final moved = unlocked.panBy(const Offset(10, 0)).zoomBy(1.5).rotateBy(0.2);

      expect(moved.offset, const Offset(10, 0));
      expect(moved.scale, 1.5);
      expect(moved.rotation, closeTo(0.2, 1e-12));
    });
  });

  group('reset', () {
    test('restores the starting placement and opacity', () {
      final moved = initial
          .panBy(const Offset(80, -40))
          .zoomBy(2)
          .rotateBy(math.pi / 3)
          .toggleFlip()
          .setOpacity(1);

      final reset = moved.reset();

      expect(reset.offset, Offset.zero);
      expect(reset.scale, 1);
      expect(reset.rotation, 0);
      expect(reset.flipped, isFalse);
      expect(reset.opacity, TraceSessionState.defaultOpacity);
      expect(reset.isTransformed, isFalse);
    });

    test('keeps the grid preference, which is a setting rather than a transform', () {
      final reset = initial.panBy(const Offset(5, 5)).toggleGrid().reset();

      expect(reset.showGrid, isTrue);
      expect(reset.offset, Offset.zero);
    });

    test('is refused while locked', () {
      final reset = locked.reset();

      expect(reset, locked);
    });

    test('unlocking then resetting clears the placement', () {
      final reset = locked.toggleLock().panBy(const Offset(20, 20)).reset();

      expect(reset.offset, Offset.zero);
      expect(reset.locked, isFalse);
    });
  });

  group('value semantics', () {
    test('identical states compare equal and hash alike', () {
      const a = TraceSessionState(offset: Offset(1, 2), scale: 1.5, opacity: 0.4);
      const b = TraceSessionState(offset: Offset(1, 2), scale: 1.5, opacity: 0.4);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(initial));
    });

    test('copyWith replaces only the named field', () {
      final changed = initial.copyWith(scale: 2);

      expect(changed.scale, 2);
      expect(changed.opacity, initial.opacity);
      expect(changed.offset, initial.offset);
    });
  });
}
