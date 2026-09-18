import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/connectivity/internet_cubit.dart';
import '../../../../core/connectivity/internet_status.dart';
import '../../../../core/responsive/max_width_container.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_double_back_exit_scope.dart';
import '../../../../core/widgets/app_refresh_scroll_view.dart';

@RoutePage()
final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = getIt<AppConfig>();
    return AppDoubleBackExitScope(
      resetOnInteraction: true,
      child: Scaffold(
        appBar: AppBar(title: Text(config.appName)),
        body: SafeArea(
          child: MaxWidthContainer(
            maxWidth: 720,
            child: BlocBuilder<InternetCubit, InternetState>(
              builder: (context, state) => AppRefreshScrollView(
                onRefresh: context.read<InternetCubit>().checkNow,
                isRefreshing: state.isChecking,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    sliver: SliverList.list(
                      children: [
                        Text(
                          l10n.baseWelcome,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(l10n.baseWelcomeMessage),
                        const SizedBox(height: AppSpacing.xxl),
                        AppButton.primary(
                          label: l10n.galleryTitle,
                          icon: Icons.widgets_outlined,
                          onPressed: () => context.router.push(
                            const ComponentGalleryRoute(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: BlocBuilder<InternetCubit, InternetState>(
                              builder: (context, state) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.baseConnectionTitle,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(switch (state.status) {
                                    InternetConnectionStatus.checking =>
                                      l10n.internetCheckingMessage,
                                    InternetConnectionStatus.online =>
                                      l10n.baseConnectionOnline,
                                    InternetConnectionStatus.offline =>
                                      l10n.internetOfflineMessage,
                                    InternetConnectionStatus
                                        .serverUnavailable =>
                                      l10n.errorServerMessage,
                                    InternetConnectionStatus.connectionFailed =>
                                      l10n.errorUnexpectedNetworkMessage,
                                  }),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppButton.outline(
                                    label: l10n.baseCheckConnection,
                                    isLoading: state.isChecking,
                                    onPressed: () => context
                                        .read<InternetCubit>()
                                        .checkNow(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton.primary(
                          label: l10n.baseSettings,
                          icon: Icons.settings_outlined,
                          onPressed: () =>
                              context.router.push(const SettingsRoute()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
