enum FailureMessageType {
  unexpected,
  networkConnection,
  requestCancelled,
  unexpectedNetwork,
  server,
  unauthorized,
  validation,
}

sealed class Failure {
  const Failure({
    required this.messageType,
    this.message,
    this.code,
    this.cause,
  });

  /// An optional message supplied by an application's data layer.
  final String? message;
  final FailureMessageType messageType;
  final int? code;
  final Object? cause;
}

/// Native connectivity confirmed that no network connection is available.
/// Timeouts, DNS and TLS failures alone must use unexpectedNetwork instead.
final class NetworkFailure extends Failure {
  const NetworkFailure({super.message, super.code, super.cause})
    : super(messageType: FailureMessageType.networkConnection);
}

final class CancelledFailure extends Failure {
  const CancelledFailure({super.message, super.code, super.cause})
    : super(messageType: FailureMessageType.requestCancelled);
}

final class ServerFailure extends Failure {
  const ServerFailure({super.message, super.code, super.cause})
    : super(messageType: FailureMessageType.server);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message, super.code, super.cause})
    : super(messageType: FailureMessageType.unauthorized);
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    super.message,
    this.fieldErrors = const {},
    super.code,
    super.cause,
  }) : super(messageType: FailureMessageType.validation);

  final Map<String, List<String>> fieldErrors;
}

final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message,
    super.code,
    super.cause,
    super.messageType = FailureMessageType.unexpected,
  });
}
