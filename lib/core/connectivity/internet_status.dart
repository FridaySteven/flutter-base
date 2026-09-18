import 'package:equatable/equatable.dart';

enum ApiReachability { reachable, serverUnavailable, unknown }

enum InternetConnectionStatus {
  checking,
  online,
  offline,
  serverUnavailable,
  connectionFailed;

  bool get isUnavailable =>
      this == offline || this == serverUnavailable || this == connectionFailed;
}

final class InternetState extends Equatable {
  const InternetState({required this.status, required this.recoveryTick});

  const InternetState.initial()
    : status = InternetConnectionStatus.checking,
      recoveryTick = 0;

  final InternetConnectionStatus status;
  final int recoveryTick;

  InternetState copyWith({
    InternetConnectionStatus? status,
    int? recoveryTick,
  }) {
    return InternetState(
      status: status ?? this.status,
      recoveryTick: recoveryTick ?? this.recoveryTick,
    );
  }

  bool get isOffline => status == InternetConnectionStatus.offline;
  bool get isChecking => status == InternetConnectionStatus.checking;
  bool get isOnline => status == InternetConnectionStatus.online;

  @override
  List<Object?> get props => [status, recoveryTick];
}
