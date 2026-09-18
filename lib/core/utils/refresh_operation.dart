import 'dart:async';

/// Shares one in-flight refresh across pull gestures, tab presses, and reloads.
///
/// Every caller receives the same Future while an operation is running. Once
/// it finishes, the next call starts immediately; use `ManualRefreshCooldown`
/// separately when completed manual refreshes should also be rate limited.
/// The state callback belongs to the caller that starts the operation. Widget
/// owners should check `mounted` before updating their UI from that callback.
final class RefreshOperation {
  Future<void>? _inFlight;

  bool get isRefreshing => _inFlight != null;

  Future<void> run(
    Future<void> Function() operation, {
    required void Function(bool isRefreshing) onStateChanged,
  }) {
    final activeOperation = _inFlight;
    if (activeOperation != null) return activeOperation;

    final completer = Completer<void>();
    final future = completer.future;
    _inFlight = future;
    unawaited(
      Future<void>.sync(() {
            onStateChanged(true);
            return operation();
          })
          .whenComplete(() {
            _inFlight = null;
            onStateChanged(false);
          })
          .then(completer.complete, onError: completer.completeError),
    );
    return future;
  }
}
