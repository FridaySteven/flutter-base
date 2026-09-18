import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AppPreferences {
  String? get themeModeName;
  String? get localeCode;
  String? get swipeBackStyleName;
  String? get dismissedAppUpdateVersion;

  Future<void> setThemeModeName(String value);
  Future<void> setLocaleCode(String value);
  Future<void> setSwipeBackStyleName(String value);
  Future<void> setDismissedAppUpdateVersion(String value);
  Future<void> clearDismissedAppUpdateVersion();
}

final class SharedPrefsAppPreferences implements AppPreferences {
  const SharedPrefsAppPreferences(this._preferences);

  static const _themeModeKey = 'theme_mode';
  static const _localeCodeKey = 'locale_code';
  static const _swipeBackStyleKey = 'swipe_back_style';
  static const _dismissedAppUpdateVersionKey = 'dismissed_app_update_version';

  final SharedPreferences _preferences;

  @override
  String? get themeModeName => _preferences.getString(_themeModeKey);

  @override
  String? get localeCode => _preferences.getString(_localeCodeKey);

  @override
  String? get swipeBackStyleName => _preferences.getString(_swipeBackStyleKey);

  @override
  String? get dismissedAppUpdateVersion =>
      _preferences.getString(_dismissedAppUpdateVersionKey);

  @override
  Future<void> setThemeModeName(String value) => _write(_themeModeKey, value);

  @override
  Future<void> setLocaleCode(String value) => _write(_localeCodeKey, value);

  @override
  Future<void> setSwipeBackStyleName(String value) =>
      _write(_swipeBackStyleKey, value);

  @override
  Future<void> setDismissedAppUpdateVersion(String value) =>
      _write(_dismissedAppUpdateVersionKey, value);

  @override
  Future<void> clearDismissedAppUpdateVersion() async {
    if (!await _preferences.remove(_dismissedAppUpdateVersionKey)) {
      throw StateError('Could not clear the dismissed app update version.');
    }
  }

  Future<void> _write(String key, String value) async {
    if (!await _preferences.setString(key, value)) {
      throw StateError('Could not save the app preference: $key.');
    }
  }
}

final class InMemoryAppPreferences implements AppPreferences {
  @override
  String? themeModeName;

  @override
  String? localeCode;

  @override
  String? swipeBackStyleName;

  @override
  String? dismissedAppUpdateVersion;

  @override
  Future<void> setThemeModeName(String value) async {
    themeModeName = value;
  }

  @override
  Future<void> setLocaleCode(String value) async {
    localeCode = value;
  }

  @override
  Future<void> setSwipeBackStyleName(String value) async {
    swipeBackStyleName = value;
  }

  @override
  Future<void> setDismissedAppUpdateVersion(String value) async {
    dismissedAppUpdateVersion = value;
  }

  @override
  Future<void> clearDismissedAppUpdateVersion() async {
    dismissedAppUpdateVersion = null;
  }
}
