import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/app_locale_service.dart';

final class LocaleState extends Equatable {
  const LocaleState(this.locale);

  final Locale? locale;

  @override
  List<Object?> get props => [locale];
}

final class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._localeService) : super(LocaleState(_localeService.locale)) {
    _localeService.addListener(_onLocaleChanged);
  }

  final AppLocaleService _localeService;

  Future<void> setLocale(Locale locale) => _localeService.setLocale(locale);

  void _onLocaleChanged() => emit(LocaleState(_localeService.locale));

  @override
  Future<void> close() {
    _localeService.removeListener(_onLocaleChanged);
    return super.close();
  }
}
