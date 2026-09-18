import 'dart:async';

final class Debouncer {
  Debouncer({required this.delay});

  final Duration delay;

  Timer? _timer;
  bool _isDisposed = false;

  void run(void Function() action) {
    if (_isDisposed) {
      throw StateError('Cannot run a disposed Debouncer.');
    }

    _timer?.cancel();
    _timer = Timer(delay, () {
      _timer = null;
      action();
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    cancel();
  }
}
