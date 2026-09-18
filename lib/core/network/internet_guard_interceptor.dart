import 'package:dio/dio.dart';

import '../errors/failure.dart';

typedef OfflineChecker = Future<bool> Function();
typedef ApiStatusReporter = void Function(int? statusCode);

/// Classifies actual failures without blocking requests on a cached probe.
final class InternetGuardInterceptor extends Interceptor {
  InternetGuardInterceptor({
    required this._offlineChecker,
    this._apiStatusReporter,
  });

  final OfflineChecker _offlineChecker;
  final ApiStatusReporter? _apiStatusReporter;

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _apiStatusReporter?.call(response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response != null) {
      _apiStatusReporter?.call(err.response?.statusCode);
      handler.next(err);
      return;
    }

    final canBeOffline = switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      _ => false,
    };
    if (canBeOffline) {
      try {
        if (await _offlineChecker()) {
          handler.next(err.copyWith(error: const NetworkFailure()));
          return;
        }
      } catch (_) {
        // An inconclusive native check must preserve the original error.
      }
    }
    handler.next(err);
  }
}
