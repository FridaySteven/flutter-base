import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/localization/locale_cubit.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/theme_cubit.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/responsive/max_width_container.dart';
import '../../../../core/widgets/app_toast.dart';
import '../widgets/settings_swipe_back_tile.dart';

@RoutePage()
final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.baseSettings)),
      body: SafeArea(
        child: MaxWidthContainer(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              Text(
                l10n.baseLanguage,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              BlocBuilder<LocaleCubit, LocaleState>(
                builder: (context, state) => DropdownButtonFormField<String>(
                  key: ValueKey(state.locale?.languageCode),
                  initialValue: state.locale?.languageCode,
                  decoration: InputDecoration(labelText: l10n.baseLanguage),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(
                      value: 'id',
                      child: Text('Bahasa Indonesia'),
                    ),
                    DropdownMenuItem(value: 'zh', child: Text('中文')),
                  ],
                  onChanged: (code) async {
                    if (code == null) return;
                    try {
                      await context.read<LocaleCubit>().setLocale(Locale(code));
                    } on Object {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          l10n.baseSaveFailed,
                          type: AppToastType.error,
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                l10n.baseAppearance,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, state) => DropdownButtonFormField<ThemeMode>(
                  key: ValueKey(state.themeMode),
                  initialValue: state.themeMode,
                  decoration: InputDecoration(labelText: l10n.baseAppearance),
                  items: [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text(l10n.baseThemeSystem),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text(l10n.baseThemeLight),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text(l10n.baseThemeDark),
                    ),
                  ],
                  onChanged: (mode) async {
                    if (mode == null) return;
                    try {
                      await context.read<ThemeCubit>().setThemeMode(mode);
                    } on Object {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          l10n.baseSaveFailed,
                          type: AppToastType.error,
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const SettingsSwipeBackTile(),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.system_update_outlined),
                title: Text(l10n.baseUpdates),
                subtitle: Text(
                  getIt<AppConfig>().enableAppUpdate
                      ? l10n.baseUpdatesEnabled
                      : l10n.baseUpdatesDisabled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
