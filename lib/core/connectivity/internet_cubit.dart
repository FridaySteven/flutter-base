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

  Future<void> checkNow() async {
    await _service?.checkNow();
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

    emit(state.copyWith(status: status, recoveryTick: nextRecoveryTick));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
