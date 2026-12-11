import 'dart:async';

import 'package:bloc/bloc.dart';

import 'internet_connection_service.dart';
import 'internet_status.dart';

class InternetCubit extends Cubit<InternetState> {
  InternetCubit(InternetConnectionService service)
    : _service = service,
      super(InternetState(status: service.currentStatus, recoveryTick: 0)) {
    _wasUnavailable = service.currentStatus.isUnavailable;
    _subscription = service.statusStream.listen(_handleStatus);
    service.start();
  }

  InternetCubit.noop() : _service = null, super(const InternetState.initial());

  final InternetConnectionService? _service;
  StreamSubscription<InternetConnectionStatus>? _subscription;
  bool _wasUnavailable = false;
  int _checkRevision = 0;

  Future<void> checkNow() async {
    final service = _service;
    if (service == null || isClosed) return;
    final checkRevision = ++_checkRevision;
    final confirmedStatus = await service.checkNow();
    if (isClosed ||
        checkRevision != _checkRevision ||
        confirmedStatus == null) {
      return;
    }
    // Explicit checks deduplicate offline results. A completed resume check
    // still needs to tell the banner the outage persists in the foreground.
    emit(state.copyWith(checkTick: state.checkTick + 1));
  }

  void _handleStatus(InternetConnectionStatus status) {
    var nextRecoveryTick = state.recoveryTick;
    if (status.isUnavailable) {
      _wasUnavailable = true;
    } else if (status == InternetConnectionStatus.online && _wasUnavailable) {
      _wasUnavailable = false;
      // recoveryTick is an event counter, so visible pages can reload once per restored connection.
      nextRecoveryTick += 1;
    }

    // A fresh native event or failed-request check can confirm the same outage
    // while superseding a pending resume check. Keep that confirmation visible.
    final confirmsUnavailable = status == state.status && status.isUnavailable;
    emit(
      state.copyWith(
        status: status,
        recoveryTick: nextRecoveryTick,
        checkTick: state.checkTick + (confirmsUnavailable ? 1 : 0),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
