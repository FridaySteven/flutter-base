import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../connectivity/internet_status.dart';

/// Checks a configurable public endpoint without authentication or API headers.
/// A failed probe is advisory: it can also mean the probe host is unavailable.
final class ReachabilityApiProbe {
  ReachabilityApiProbe({
    required AppConfig config,
    HttpClientAdapter? httpClientAdapter,
  }) : _dio = Dio(
         BaseOptions(
           connectTimeout: const Duration(seconds: 5),
           receiveTimeout: const Duration(seconds: 5),
           sendTimeout: const Duration(seconds: 5),
           followRedirects: false,
           responseType: ResponseType.plain,
           validateStatus: (status) => status != null,
         ),
       ),
       _expectedStatusCode = config.internetProbeExpectedStatusCode,
       _probeUri = Uri.parse(
         config.apiBaseUrl,
       ).resolve(config.internetProbeUrl) {
    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }
  }

  final Dio _dio;
  final Uri _probeUri;
  final int _expectedStatusCode;

  Future<ApiReachability> check() async {
    try {
      final response = await _dio.getUri<String>(_probeUri);
      final statusCode = response.statusCode;
      if (statusCode == _expectedStatusCode) return ApiReachability.reachable;
      if (statusCode != null && statusCode >= 500 && statusCode < 600) {
        return ApiReachability.serverUnavailable;
      }
      return ApiReachability.unknown;
    } catch (_) {
      // DNS, TLS, redirects and timeouts do not prove the device is offline.
      return ApiReachability.unknown;
    }
  }

  void close() => _dio.close(force: true);
}
