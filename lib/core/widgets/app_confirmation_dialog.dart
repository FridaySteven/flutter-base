import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_theme_extension.dart';
import 'app_button.dart';

const _dialogTransitionDuration = Duration(milliseconds: 180);
const _dialogButtonHeight = 50.0;

enum AppConfirmationDialogVariant { neutral, success, warning, destructive }

/// Shows the shared custom card. Cancel, Back and barrier dismissal return false.
/// [variant] takes precedence over the existing [isDestructive] shorthand.
Future<bool> showAppConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
  AppConfirmationDialogVariant? variant,
  IconData? icon,
  bool showCancel = true,
  bool barrierDismissible = true,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final locale = Localizations.localeOf(context);
  final media = MediaQuery.of(context);
  final material = MaterialLocalizations.of(context);
  final resolvedVariant =
      variant ??
      (isDestructive
          ? AppConfirmationDialogVariant.destructive
          : AppConfirmationDialogVariant.neutral);
  var completed = false;

  return await showGeneralDialog<bool>(
        context: context,
        useRootNavigator: true,
        requestFocus: true,
        barrierDismissible: barrierDismissible,
        barrierLabel: material.modalBarrierDismissLabel,
        barrierColor: AppColors.modalScrim,
        transitionDuration: media.disableAnimations
            ? Duration.zero
            : _dialogTransitionDuration,
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          void complete(bool result) {
            // The outgoing card can still receive taps during its exit transition.
            if (completed || ModalRoute.of(dialogContext)?.isCurrent != true) {
              return;
            }
            completed = true;
            navigator.pop(result);
          }

          return themes.wrap(
            Localizations.override(
              context: dialogContext,
              locale: locale,
              child: MediaQuery(
                data: MediaQuery.of(dialogContext).copyWith(
                  textScaler: media.textScaler,
                  disableAnimations: media.disableAnimations,
                ),
                child: Builder(
                  builder: (context) => AnimatedPadding(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : _dialogTransitionDuration,
                    padding: MediaQuery.viewInsetsOf(context),
                    curve: Curves.easeOutCubic,
                    child: SafeArea(
                      child: Center(
                        child: SingleChildScrollView(
                          hitTestBehavior: HitTestBehavior.deferToChild,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                            vertical: AppSpacing.lg,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: FocusScope(
                              child: AppConfirmationDialog(
                                title: title,
                                message: message,
                                confirmLabel: confirmLabel,
                                cancelLabel: showCancel
                                    ? cancelLabel ?? material.cancelButtonLabel
                                    : null,
                                onConfirm: () => complete(true),
                                onCancel: showCancel
                                    ? () => complete(false)
                                    : null,
                                variant: resolvedVariant,
                                icon: icon,
                              ),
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
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          if (media.disableAnimations) return child;
          final curved = animation.drive(
            CurveTween(curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: curved.drive(Tween<double>(begin: 0.96, end: 1)),
              child: child,
            ),
          );
        },
      ) ??
      false;
}

/// Custom dialog surface shared by confirmation, alerts and discard prompts.
/// Buttons use the same AppButton implementation as the rest of the app.
final class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.variant = AppConfirmationDialogVariant.neutral,
    this.icon,
    super.key,
  }) : assert((cancelLabel == null) == (onCancel == null));

  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final AppConfirmationDialogVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tone = switch (variant) {
      AppConfirmationDialogVariant.neutral => colors.primary,
      AppConfirmationDialogVariant.success => context.appColors.success,
      AppConfirmationDialogVariant.warning => context.appColors.warning,
      AppConfirmationDialogVariant.destructive => colors.error,
    };
    // Derive paired foreground/background tones for both light and dark themes.
    final tonalColors = ColorScheme.fromSeed(
      seedColor: tone,
      brightness: theme.brightness,
    );
    final (accent, onAccent) = switch (variant) {
      AppConfirmationDialogVariant.neutral => (
        colors.primary,
        colors.onPrimary,
      ),
      AppConfirmationDialogVariant.destructive => (
        colors.error,
        colors.onError,
      ),
      _ => (tonalColors.primary, tonalColors.onPrimary),
    };
    final resolvedIcon =
        icon ??
        switch (variant) {
          AppConfirmationDialogVariant.neutral => Icons.help_outline_rounded,
          AppConfirmationDialogVariant.success => Icons.check_rounded,
          AppConfirmationDialogVariant.warning => Icons.priority_high_rounded,
          AppConfirmationDialogVariant.destructive => Icons.close_rounded,
        };

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Material(
        color: colors.surfaceContainerHigh,
        elevation: 8,
        shadowColor: colors.shadow,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 56,
                    child: ExcludeSemantics(
                      child: Icon(resolvedIcon, color: accent, size: 30),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                namesRoute: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                variant: AppButtonVariant.primary,
                label: confirmLabel,
                onPressed: onConfirm,
                width: double.infinity,
                height: _dialogButtonHeight,
                borderRadius: AppRadius.lg,
                autofocus: onCancel == null,
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(accent),
                  foregroundColor: WidgetStatePropertyAll(onAccent),
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  variant: AppButtonVariant.outline,
                  label: cancelLabel!,
                  onPressed: onCancel,
                  width: double.infinity,
                  height: _dialogButtonHeight,
                  borderRadius: AppRadius.lg,
                  autofocus: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> showAppDiscardChangesDialog({required BuildContext context}) {
  final l10n = AppLocalizations.of(context);
  return showAppConfirmationDialog(
    context: context,
    title: l10n.appDiscardChangesTitle,
    message: l10n.appDiscardChangesMessage,
    confirmLabel: l10n.appDiscardChangesConfirm,
    cancelLabel: l10n.appDiscardChangesKeepEditing,
    isDestructive: true,
  );
}
