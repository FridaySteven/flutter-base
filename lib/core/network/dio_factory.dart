import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'app_network_log_interceptor.dart';
import 'internet_guard_interceptor.dart';
import 'language_interceptor.dart';
import 'upload_timeout_interceptor.dart';

/// Creates clients without prescribing authentication or a response envelope.
final class DioFactory {
  const DioFactory({
    required this.config,
    this.internetGuardInterceptor,
    this.languageInterceptor,
    this.networkLogInterceptor,
    this.interceptors = const [],
  });

  final AppConfig config;
  final InternetGuardInterceptor? internetGuardInterceptor;
  final LanguageInterceptor? languageInterceptor;
  final AppNetworkLogInterceptor? networkLogInterceptor;

  /// Add app-specific authentication, refresh or error interceptors here.
  final List<Interceptor> interceptors;

  Dio create() {
    final dio = Dio(_baseOptions(baseUrl: config.apiBaseUrl));
    dio.interceptors.addAll([
      UploadTimeoutInterceptor(config),
      ?internetGuardInterceptor,
      ?languageInterceptor,
      ...interceptors,
      if (config.enableNetworkLogging) ?networkLogInterceptor,
    ]);
    return dio;
  }

  /// A separate client for absolute public URLs, with no API credentials or
  /// app-specific interceptors. Public traffic does not report API health.
  Dio createPublic() {
    final dio = Dio(_baseOptions());
    dio.interceptors.add(UploadTimeoutInterceptor(config));
    if (config.enableNetworkLogging) {
      final interceptor = networkLogInterceptor;
      if (interceptor != null) dio.interceptors.add(interceptor);
    }
    return dio;
  }

  BaseOptions _baseOptions({String baseUrl = ''}) => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: config.networkTimeout,
    receiveTimeout: config.networkTimeout,
    sendTimeout: config.networkTimeout,
    headers: const {'Accept': 'application/json'},
  );
}
