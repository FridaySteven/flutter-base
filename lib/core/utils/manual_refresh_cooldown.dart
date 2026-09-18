import 'dart:async';

/// Limits manual refresh starts independently for each page or category.
///
/// A rejected attempt does not extend the interval or queue work. Callers still
/// own in-flight request sharing (for example with `RefreshOperation`), and
/// should [reset] the key after a failure. Dispose this with its owner.
final class ManualRefreshCooldown<K> {
  ManualRefreshCooldown({this.interval = const Duration(seconds: 2)})
    : assert(!interval.isNegative);

  final Duration interval;
  final Map<K, Timer> _timers = {};

  bool isCoolingDown(K key) => _timers.containsKey(key);

  bool tryStart(K key) {
    if (isCoolingDown(key)) return false;
    _timers[key] = Timer(interval, () => _timers.remove(key));
    return true;
  }

  void reset(K key) => _timers.remove(key)?.cancel();

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
