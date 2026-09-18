import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/app_preferences.dart';

final class ThemeState extends Equatable {
  const ThemeState(this.themeMode);

  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._preferences)
    : super(ThemeState(_parseThemeMode(_preferences.themeModeName)));

  final AppPreferences _preferences;

  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _preferences.setThemeModeName(themeMode.name);
    emit(ThemeState(themeMode));
  }

  static ThemeMode _parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
