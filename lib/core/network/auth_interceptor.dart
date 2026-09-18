import 'package:dio/dio.dart';

import '../storage/secure_token_storage.dart';

/// Optional bearer authentication for a single API origin. Install explicitly
/// through DioFactory.interceptors when a new app adds authentication.
final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, {required this.apiOrigin}) {
    if (!apiOrigin.hasAuthority ||
        (apiOrigin.scheme != 'https' && apiOrigin.scheme != 'http')) {
      throw ArgumentError.value(
        apiOrigin,
        'apiOrigin',
        'Expected an HTTP(S) URL',
      );
    }
  }

  final SecureTokenStorage _tokenStorage;
  final Uri apiOrigin;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final uri = options.uri;
    final belongsToApi =
        uri.scheme == apiOrigin.scheme &&
        uri.host == apiOrigin.host &&
        uri.port == apiOrigin.port;
    final hasAuthorization = options.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    if (!belongsToApi || hasAuthorization) {
      handler.next(options);
      return;
    }

    try {
      final token = (await _tokenStorage.readToken())?.trim();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        // Prevent native automatic redirects from forwarding the bearer token
        // to another origin. API redirect handling belongs to the application.
        options.followRedirects = false;
      }
      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: 'Could not read the authentication token.',
        ),
      );
    }
  }
}
