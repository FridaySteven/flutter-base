import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/connectivity/internet_connection_service.dart';
import '../../core/connectivity/internet_cubit.dart';
import '../../core/localization/app_locale_service.dart';
import '../../core/network/app_network_log_interceptor.dart';
import '../../core/network/dio_factory.dart';
import '../../core/network/internet_guard_interceptor.dart';
import '../../core/network/language_interceptor.dart';
import '../../core/network/reachability_api_probe.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/storage/secure_token_storage.dart';
import '../../features/app_gate/data/services/new_version_plus_app_version_update_service.dart';
import '../../features/app_gate/domain/services/app_version_update_service.dart';
import '../../features/app_gate/presentation/services/app_update_prompt_coordinator.dart';
import '../localization/generated/app_localizations.dart';
import '../localization/locale_cubit.dart';
import '../router/app_router.dart';
import '../router/swipe_back_cubit.dart';
import '../theme/theme_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies(AppConfig config) async {
  final preferences = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<Logger>(() => Logger())
    ..registerSingleton<AppPreferences>(SharedPrefsAppPreferences(preferences))
    ..registerLazySingleton<SecureTokenStorage>(
      () => const FlutterSecureTokenStorage(FlutterSecureStorage()),
    )
    ..registerLazySingleton<AppLocaleService>(
      () => AppLocaleService(
        getIt(),
        supportedLocales: AppLocalizations.supportedLocales,
        defaultLocale: config.defaultLocale,
      ),
      dispose: (service) => service.dispose(),
    )
    ..registerLazySingleton<LocaleCubit>(
      () => LocaleCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<SwipeBackCubit>(
      () => SwipeBackCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<ReachabilityApiProbe>(
      () => ReachabilityApiProbe(config: config),
      dispose: (probe) => probe.close(),
    )
    ..registerLazySingleton<InternetConnectionService>(
      () => InternetConnectionService(
        connectivityProvider: ConnectivityPlusInternetProvider(),
        apiProbe: getIt<ReachabilityApiProbe>().check,
      ),
      dispose: (service) => service.dispose(),
    )
    ..registerLazySingleton<InternetCubit>(
      () => InternetCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<Dio>(
      () => DioFactory(
        config: config,
        internetGuardInterceptor: InternetGuardInterceptor(
          offlineChecker: getIt<InternetConnectionService>().isOfflineNow,
          apiStatusReporter:
              getIt<InternetConnectionService>().recordApiResponse,
        ),
        languageInterceptor: LanguageInterceptor(getIt()),
        networkLogInterceptor: AppNetworkLogInterceptor(
          logger: getIt(),
          enabled: config.enableNetworkLogging,
        ),
      ).create(),
      dispose: (dio) => dio.close(force: true),
    )
    ..registerLazySingleton<AppVersionUpdateService>(
      () => NewVersionPlusAppVersionUpdateService(
        config: config,
        logger: getIt(),
      ),
    )
    ..registerLazySingleton<AppUpdatePromptCoordinator>(
      () => AppUpdatePromptCoordinator(
        config: config,
        preferences: getIt(),
        updateService: getIt(),
        logger: getIt(),
      ),
    )
    ..registerLazySingleton<AppRouter>(
      () => AppRouter(),
      dispose: (router) => router.dispose(),
    );
}
