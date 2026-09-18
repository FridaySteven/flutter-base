import 'package:dio/dio.dart';

import '../localization/app_locale_service.dart';

/// The standard language header is configurable for backends that use another.
final class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(
    this._localeService, {
    this.headerName = 'Accept-Language',
  });

  final AppLocaleService _localeService;
  final String headerName;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hasExplicitLanguage = options.headers.keys.any(
      (key) => key.toLowerCase() == headerName.toLowerCase(),
    );
    if (!hasExplicitLanguage) {
      options.headers[headerName] = _localeService.apiLanguageCode;
    }
    handler.next(options);
  }
}
