import 'dart:async';

import '../logging/app_log.dart';

/// Coalesces rapid changes into one write and chains writes so they land in the
/// order they were made.
///
/// Sliders fire on every frame of a drag, so writing on each change would put
/// disk work on the frame and queue dozens of writes for one value. The writer
/// waits a short moment for the drag to settle, then writes a snapshot.
class DebouncedWriter {
  DebouncedWriter({this.delay = const Duration(milliseconds: 200)});

  final Duration delay;

  Timer? _timer;
  Future<void> _chain = Future<void>.value();

  /// The last scheduled write, so a caller that must not lose the change (or a
  /// test) can wait for it.
  Future<void> get saved => _chain;

  /// Writes [snapshot] after the delay unless another change comes first.
  void schedule(Future<void> Function() write) {
    _timer?.cancel();
    _timer = Timer(delay, () => _enqueue(write));
  }

  /// Writes now and waits for the chain, for a caller that needs the change on
  /// disk before it continues.
  Future<void> flush(Future<void> Function() write) async {
    _timer?.cancel();
    _timer = null;
    _enqueue(write);
    await _chain;
  }

  void dispose() => _timer?.cancel();

  void _enqueue(Future<void> Function() write) {
    _chain = _chain.then((_) => write()).catchError((Object error) {
      // A failed write must not stop the next one, and the value stays in
      // memory either way.
      AppLog.info('storage_write_failed: $error');
    });
  }
}
