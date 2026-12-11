import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'internet_status.dart';

typedef InternetApiProbe = Future<ApiReachability> Function();

abstract interface class InternetConnectivityProvider {
  Stream<List<ConnectivityResult>> get onConnectivityChanged;

  Future<List<ConnectivityResult>> checkConnectivity();
}

final class ConnectivityPlusInternetProvider
    implements InternetConnectivityProvider {
  ConnectivityPlusInternetProvider({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() {
    return _connectivity.checkConnectivity();
  }
}

final class InternetConnectionService {
  InternetConnectionService({
    required this._connectivityProvider,
    required this._apiProbe,
    this._debounceDuration = const Duration(milliseconds: 700),
  });

  final InternetConnectivityProvider _connectivityProvider;
  final InternetApiProbe _apiProbe;
  final Duration _debounceDuration;
  final _controller = StreamController<InternetConnectionStatus>.broadcast(
    sync: true,
  );

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _debounceTimer;
  InternetConnectionStatus _currentStatus = InternetConnectionStatus.checking;
  int _checkVersion = 0;
  bool _started = false;
  bool _disposed = false;

  InternetConnectionStatus get currentStatus => _currentStatus;

  /// Status changes, including fresh offline confirmations from native events
  /// and failed-request checks even when the cached status is already offline.
  Stream<InternetConnectionStatus> get statusStream => _controller.stream;

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _connectivitySubscription = _connectivityProvider.onConnectivityChanged
        .listen(
          _handleConnectivityChanged,
          onError: (Object _) => _scheduleCheck(),
        );
    unawaited(checkNow());
  }

  /// A failed service check is advisory; only the device can confirm offline.
  ///
  /// Returns null if disposed or superseded, since no result was confirmed.
  Future<InternetConnectionStatus?> checkNow() async {
    if (_disposed) return null;
    _debounceTimer?.cancel();
    final checkVersion = ++_checkVersion;
    final connectivityResult = await _readConnectivity();
    if (_disposed || checkVersion != _checkVersion) return null;
    if (_hasNoNetwork(connectivityResult)) {
      _emit(InternetConnectionStatus.offline);
      return _currentStatus;
    }

    _emit(InternetConnectionStatus.checking);
    final reachability = await _probeApi();
    if (_disposed || checkVersion != _checkVersion) return null;
    _emit(switch (reachability) {
      ApiReachability.reachable => InternetConnectionStatus.online,
      ApiReachability.serverUnavailable =>
        InternetConnectionStatus.serverUnavailable,
      ApiReachability.unknown => InternetConnectionStatus.connectionFailed,
    });
    return _currentStatus;
  }

  /// Rechecks native connectivity after an actual request fails.
  Future<bool> isOfflineNow() async {
    final checkVersion = _checkVersion;
    final connectivityResult = await _readConnectivity();
    if (_disposed) return false;
    if (checkVersion != _checkVersion) {
      return _currentStatus == InternetConnectionStatus.offline;
    }
    final isOffline = _hasNoNetwork(connectivityResult);
    if (isOffline) {
      _checkVersion += 1;
      _debounceTimer?.cancel();
      _emit(InternetConnectionStatus.offline, confirmUnchanged: true);
    } else if (_currentStatus == InternetConnectionStatus.offline) {
      _checkVersion += 1;
      _emit(InternetConnectionStatus.checking);
      _scheduleCheck();
    }
    return isOffline;
  }

  /// A reachable API takes precedence over an older health check.
  /// Media responses must not be used to infer backend availability.
  void recordApiResponse(int? statusCode) {
    // Individual 5xx responses stay request-specific. Promoting every failed
    // endpoint to a global outage can create repeated recovery/reload cycles.
    if (_disposed ||
        statusCode == null ||
        statusCode < 200 ||
        statusCode >= 500) {
      return;
    }
    _checkVersion += 1;
    _debounceTimer?.cancel();
    _emit(InternetConnectionStatus.online);
  }

  Future<void> dispose() async {
    _disposed = true;
    _checkVersion += 1;
    _debounceTimer?.cancel();
    await _connectivitySubscription?.cancel();
    await _controller.close();
  }

  bool _hasNoNetwork(List<ConnectivityResult> result) {
    return result.isNotEmpty &&
        result.every((value) => value == ConnectivityResult.none);
  }

  Future<List<ConnectivityResult>> _readConnectivity() async {
    try {
      return await _connectivityProvider.checkConnectivity().timeout(
        const Duration(seconds: 2),
      );
    } catch (_) {
      // An unavailable platform check is not evidence of being offline.
      return const [];
    }
  }

  void _handleConnectivityChanged(List<ConnectivityResult> result) {
    if (_disposed) return;
    _checkVersion += 1;
    _debounceTimer?.cancel();
    if (_hasNoNetwork(result)) {
      _emit(InternetConnectionStatus.offline, confirmUnchanged: true);
      return;
    }
    if (_currentStatus == InternetConnectionStatus.offline) {
      _emit(InternetConnectionStatus.checking);
    }
    _scheduleCheck();
  }

  void _scheduleCheck() {
    if (_disposed) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      unawaited(checkNow());
    });
  }

  Future<ApiReachability> _probeApi() async {
    try {
      return await _apiProbe();
    } catch (_) {
      return ApiReachability.unknown;
    }
  }

  void _emit(InternetConnectionStatus status, {bool confirmUnchanged = false}) {
    if (_disposed || (_currentStatus == status && !confirmUnchanged)) return;
    _currentStatus = status;
    if (!_controller.isClosed) {
      _controller.add(status);
    }
  }
}
