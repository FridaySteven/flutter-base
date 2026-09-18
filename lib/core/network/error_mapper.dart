import 'package:dio/dio.dart';

import '../errors/failure.dart';

/// Common transport/HTTP failures. Parse backend-specific messages and field
/// errors in the feature data layer, then return or throw a typed Failure.
final class ErrorMapper {
  const ErrorMapper._();

  static Failure map(Object error) {
    if (error is Failure) return error;
    if (error is! DioException) return UnknownFailure(cause: error);
    if (error.error is NetworkFailure) return NetworkFailure(cause: error);

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.connectionError => UnknownFailure(
        messageType: FailureMessageType.unexpectedNetwork,
        cause: error,
      ),
      DioExceptionType.cancel => CancelledFailure(cause: error),
      DioExceptionType.badResponse => switch (error.response?.statusCode) {
        401 => UnauthorizedFailure(code: 401, cause: error),
        422 => ValidationFailure(code: 422, cause: error),
        final code => ServerFailure(code: code, cause: error),
      },
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => UnknownFailure(
        messageType: FailureMessageType.unexpectedNetwork,
        cause: error,
      ),
    };
  }
}
