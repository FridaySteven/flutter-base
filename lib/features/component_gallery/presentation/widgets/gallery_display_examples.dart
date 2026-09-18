import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_label_value.dart';
import '../../../../core/widgets/app_list_row.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_toast.dart';
import 'gallery_section.dart';

final class GalleryDisplayExamples extends StatelessWidget {
  const GalleryDisplayExamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: l10n.demoDisplayComponents,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: l10n.demoAccount,
                subtitle: l10n.demoAccountHint,
              ),
              AppListRow(
                title: l10n.demoNotifications,
                subtitle: l10n.demoNotificationHint,
                leading: const AppCountBadge(
                  count: 120,
                  child: Icon(Icons.notifications_outlined),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => AppToast.show(context, l10n.galleryActionComplete),
              ),
              AppListRow(
                title: l10n.galleryDisabled,
                leading: const Icon(Icons.lock_outline),
                enabled: false,
                onTap: () {},
              ),
              const Divider(),
              AppLabelValue(label: l10n.demoEmail, value: 'alex@example.com'),
              AppLabelValue(label: l10n.demoCountry, value: l10n.demoMalaysia),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppStatusChip(label: l10n.demoDraft),
                  AppStatusChip(
                    label: l10n.demoActive,
                    tone: AppStatusTone.success,
                    icon: Icons.check,
                  ),
                  AppStatusChip(
                    label: l10n.demoPending,
                    tone: AppStatusTone.warning,
                    icon: Icons.schedule,
                  ),
                  AppStatusChip(
                    label: l10n.demoFailed,
                    tone: AppStatusTone.error,
                    icon: Icons.error_outline,
                  ),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.demoInitialLoading,
          description: l10n.demoInitialLoadingHint,
          child: const Column(
            children: [
              AppSkeleton.profile(),
              SizedBox(height: AppSpacing.xxl),
              AppSkeleton.list(),
              SizedBox(height: AppSpacing.xxl),
              AppSkeleton.card(),
            ],
          ),
        ),
      ],
    );
  }
}
