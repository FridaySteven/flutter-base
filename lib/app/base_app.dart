import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

import '../core/config/app_config.dart';
import '../core/connectivity/internet_cubit.dart';
import '../core/connectivity/internet_status_banner.dart';
import '../core/widgets/app_status_bar_scroll_to_top.dart';
import '../features/app_gate/presentation/services/app_update_prompt_coordinator.dart';
import '../features/app_gate/presentation/widgets/app_update_prompt_launcher.dart';
import 'di/service_locator.dart';
import 'localization/generated/app_localizations.dart';
import 'localization/locale_cubit.dart';
import 'router/app_router.dart';
import 'router/swipe_back_cubit.dart';
import 'router/swipe_back_settings.dart';
import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';

final class BaseApp extends StatefulWidget {
  const BaseApp({super.key});

  @override
  State<BaseApp> createState() => _BaseAppState();
}

final class _BaseAppState extends State<BaseApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(getIt<InternetCubit>().checkNow());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = getIt<AppConfig>();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<LocaleCubit>()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<InternetCubit>()),
        BlocProvider.value(value: getIt<SwipeBackCubit>()),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, locale) => BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, theme) => ToastificationWrapper(
            child: MaterialApp.router(
              title: config.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: theme.themeMode,
              locale: locale.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: getIt<AppRouter>().config(),
              builder: (context, child) => InternetStatusBannerGate(
                enabled: config.enableInternetStatusBanner,
                child: AppUpdatePromptLauncher(
                  coordinator: getIt<AppUpdatePromptCoordinator>(),
                  navigatorKey: getIt<AppRouter>().navigatorKey,
                  child: BlocBuilder<SwipeBackCubit, SwipeBackStyle>(
                    builder: (context, style) => SwipeBackSettings(
                      style: style,
                      child: AppStatusBarScrollToTop(
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
