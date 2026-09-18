import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

final class AppNetworkLogInterceptor extends Interceptor {
  AppNetworkLogInterceptor({required this._logger, required this._enabled});

  final Logger _logger;
  final bool _enabled;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_enabled) {
      options.extra[_requestStartedAtKey] =
          DateTime.now().microsecondsSinceEpoch;
      _logger.d({
        'type': 'request',
        'method': options.method,
        'path': options.uri.path,
        'query': AppNetworkLogSanitizer.sanitizeBody(options.queryParameters),
        'headers': AppNetworkLogSanitizer.sanitizeHeaders(options.headers),
        'body': AppNetworkLogSanitizer.sanitizeBody(options.data),
      });
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_enabled) {
      _logger.d({
        'type': 'response',
        'method': response.requestOptions.method,
        'path': response.requestOptions.uri.path,
        'statusCode': response.statusCode,
        'durationMs': _durationMs(response.requestOptions),
        'body': AppNetworkLogSanitizer.sanitizeBody(response.data),
      });
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_enabled) {
      _logger.e({
        'type': 'error',
        'method': err.requestOptions.method,
        'path': err.requestOptions.uri.path,
        'statusCode': err.response?.statusCode,
        'durationMs': _durationMs(err.requestOptions),
        'errorType': err.type.name,
        'body': AppNetworkLogSanitizer.sanitizeBody(err.response?.data),
      });
    }
    handler.next(err);
  }

  static const _requestStartedAtKey = 'app_network_log_started_at';

  int? _durationMs(RequestOptions options) {
    final startedAt = options.extra[_requestStartedAtKey];
    if (startedAt is! int) return null;

    final elapsedMicroseconds =
        DateTime.now().microsecondsSinceEpoch - startedAt;
    return (elapsedMicroseconds / Duration.microsecondsPerMillisecond).round();
  }
}

final class AppNetworkLogSanitizer {
  const AppNetworkLogSanitizer._();

  static const redactedValue = '<redacted>';
  static const skippedBodyValue = '<skipped>';

  static const _sensitiveHeaderParts = [
    'authorization',
    'api_key',
    'apikey',
    'credential',
    'cookie',
    'api-key',
    'token',
    'secret',
  ];

  static const _sensitiveBodyParts = [
    'password',
    'otp',
    'token',
    'secret',
    'authorization',
    'api_key',
    'api-key',
    'apikey',
    'credential',
  ];

  static Map<String, Object?> sanitizeHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      final normalizedKey = key.toLowerCase();
      final shouldRedact = _sensitiveHeaderParts.any(normalizedKey.contains);
      return MapEntry(
        key,
        shouldRedact ? redactedValue : _sanitizeValue(value),
      );
    });
  }

  static Object? sanitizeBody(Object? body) {
    return _sanitizeValue(body);
  }

  static Object? _sanitizeValue(Object? value) {
    if (value == null) return null;

    if (value is FormData) {
      final fieldNames = value.fields
          .map((field) => field.key)
          .toList(growable: false);
      final fileNames = value.files
          .map((file) => file.value.filename)
          .whereType<String>()
          .toList(growable: false);

      return {
        'type': 'multipart/form-data',
        'fields': fieldNames,
        'files': fileNames,
        'fieldCount': value.fields.length,
        'fileCount': value.files.length,
      };
    }

    if (value is MultipartFile || value is Uint8List) {
      return skippedBodyValue;
    }

    if (value is Map) {
      return value.map((mapKey, mapValue) {
        final key = mapKey.toString();
        final normalizedKey = key.toLowerCase();
        final shouldRedact = _sensitiveBodyParts.any(normalizedKey.contains);
        return MapEntry(
          key,
          shouldRedact ? redactedValue : _sanitizeValue(mapValue),
        );
      });
    }

    if (value is Iterable) {
      return value.map(_sanitizeValue).toList(growable: false);
    }

    if (value is String) {
      return value;
    }

    return value;
  }
}
