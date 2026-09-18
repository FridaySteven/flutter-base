import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../responsive/responsive_context.dart';
import 'app_button.dart';

enum AppLazyListStatusType {
  emptyList,
  noInternet,
  error,
  loadingMore,
  endList,
}

final class AppLazyListStatus extends StatelessWidget {
  const AppLazyListStatus({
    required this.type,
    this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.isActionLoading = false,
    this.compact = false,
    super.key,
  });

  final AppLazyListStatusType type;
  final String? title;
  final String? message;
  final IconData? icon;

  /// An optional recovery action, styled consistently across status screens.
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isActionLoading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      AppLazyListStatusType.loadingMore => _LoadingMore(
        message: message,
        compact: compact,
      ),
      AppLazyListStatusType.endList => _EndList(
        message: message,
        compact: compact,
      ),
      AppLazyListStatusType.emptyList ||
      AppLazyListStatusType.noInternet ||
      AppLazyListStatusType.error => _CenteredStatus(
        icon:
            icon ??
            switch (type) {
              AppLazyListStatusType.noInternet => Icons.wifi_off_rounded,
              AppLazyListStatusType.error => Icons.error_outline_rounded,
              _ => Icons.inbox_outlined,
            },
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        isActionLoading: isActionLoading,
        compact: compact,
      ),
    };
  }
}

final class _CenteredStatus extends StatelessWidget {
  const _CenteredStatus({
    required this.icon,
    required this.compact,
    required this.isActionLoading,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final bool compact;
  final bool isActionLoading;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(AppSpacing.xxl),
          vertical: context.w(compact ? AppSpacing.md : AppSpacing.xxl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: context.w(42),
            ),
            if (title case final title?) ...[
              SizedBox(height: context.w(AppSpacing.md)),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (message case final message?) ...[
              SizedBox(
                height: context.w(
                  title == null ? AppSpacing.md : AppSpacing.sm,
                ),
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: context.sp(14),
                  height: 1.4,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: context.w(AppSpacing.lg)),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: AppButton.primary(
                  label: actionLabel!,
                  onPressed: onAction,
                  isLoading: isActionLoading,
                  width: 180,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _LoadingMore extends StatelessWidget {
  const _LoadingMore({required this.compact, this.message});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.w(compact ? AppSpacing.xxs : AppSpacing.lg),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: context.w(22),
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
              strokeWidth: 2.2,
            ),
          ),
          if (message case final message?) ...[
            SizedBox(width: context.w(AppSpacing.sm)),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _EndList extends StatelessWidget {
  const _EndList({required this.compact, this.message});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.w(compact ? AppSpacing.xxs : AppSpacing.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Divider(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(AppSpacing.md)),
            child: Text(
              message!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: context.sp(12),
              ),
            ),
          ),
          Expanded(
            child: Divider(color: Theme.of(context).colorScheme.outlineVariant),
          ),
        ],
      ),
    );
  }
}
