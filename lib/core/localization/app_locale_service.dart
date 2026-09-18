import 'package:flutter/widgets.dart';

import '../storage/app_preferences.dart';

/// Keeps the selected widget locale and request language in sync.
final class AppLocaleService extends ChangeNotifier {
  AppLocaleService(
    this._preferences, {
    required Iterable<Locale> supportedLocales,
    String defaultLocale = 'en',
  }) : _supportedLocales = List<Locale>.unmodifiable(supportedLocales) {
    if (_supportedLocales.isEmpty) {
      throw ArgumentError.value(
        supportedLocales,
        'supportedLocales',
        'Must not be empty.',
      );
    }
    _locale =
        _supportedLocale(_preferences.localeCode) ??
        _supportedLocale(defaultLocale) ??
        _supportedLocales.first;
  }

  final AppPreferences _preferences;
  final List<Locale> _supportedLocales;
  late Locale _locale;
  Locale get locale => _locale;
  String get apiLanguageCode => _locale.toLanguageTag();

  Future<void> setLocale(Locale locale) async {
    final supported = _supportedLocale(locale.toLanguageTag());
    if (supported == null) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported app language.');
    }
    await _preferences.setLocaleCode(supported.toLanguageTag());
    if (_locale == supported) return;
    _locale = supported;
    notifyListeners();
  }

  Locale? _supportedLocale(String? code) {
    final normalized = code?.trim().replaceAll('_', '-').toLowerCase();
    for (final locale in _supportedLocales) {
      if (locale.toLanguageTag().toLowerCase() == normalized) return locale;
    }
    return null;
  }
}
