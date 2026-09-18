import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_theme_extension.dart';

enum AppStatusTone { neutral, success, warning, error }

/// Text carries the status meaning, so color is never the only indication.
final class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    required this.label,
    this.tone = AppStatusTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final AppStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (tone) {
      AppStatusTone.neutral => colors.outline,
      AppStatusTone.success => context.appColors.success,
      AppStatusTone.warning => context.appColors.warning,
      AppStatusTone.error => colors.error,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: colors.onSurface),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

final class AppCountBadge extends StatelessWidget {
  const AppCountBadge({
    required this.count,
    required this.child,
    this.maxCount = 99,
    super.key,
  }) : assert(count >= 0),
       assert(maxCount > 0);

  final int count;
  final int maxCount;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final label = count > maxCount
        ? '${material.formatDecimal(maxCount)}+'
        : material.formatDecimal(count);
    return Semantics(
      label: count == 0
          ? null
          : AppLocalizations.of(context).appCountBadge(count),
      child: Badge(
        isLabelVisible: count > 0,
        label: ExcludeSemantics(child: Text(label)),
        child: child,
      ),
    );
  }
}
