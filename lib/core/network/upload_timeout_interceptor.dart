import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Gives multipart file uploads longer timeouts without changing shared defaults.
final class UploadTimeoutInterceptor extends Interceptor {
  UploadTimeoutInterceptor(this._config);

  final AppConfig _config;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = options.data;
    if (data is FormData && data.files.isNotEmpty) {
      // Preserve request-specific timeouts that differ from the default.
      if (options.sendTimeout == _config.networkTimeout) {
        options.sendTimeout = _config.uploadSendTimeout;
      }
      if (options.receiveTimeout == _config.networkTimeout) {
        options.receiveTimeout = _config.uploadReceiveTimeout;
      }
    }
    handler.next(options);
  }
}
