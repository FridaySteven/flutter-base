import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/responsive/responsive_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_primary_bottom_sheet.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../domain/services/app_version_update_service.dart';

@immutable
final class AppUpdateBottomSheetResult {
  const AppUpdateBottomSheetResult({required this.dontShowAgain});

  final bool dontShowAgain;
}

Future<AppUpdateBottomSheetResult> showAppUpdateBottomSheet({
  required BuildContext context,
  required AppVersionUpdate update,
  required AppUpdateType type,
  required Future<bool> Function() onOpenStore,
}) async {
  var dontShowAgain = false;
  final isOptional = type == AppUpdateType.optional;

  final result = await showAppPrimaryBottomSheet<AppUpdateBottomSheetResult>(
    context: context,
    maxHeightFactor: 0.7,
    color: Theme.of(context).colorScheme.surface,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.55),
    topRadius: AppRadius.xxl,
    useRootNavigator: true,
    barrierDismissible: isOptional,
    swipeDismissible: isOptional,
    builder: (_) => _AppUpdateBottomSheet(
      update: update,
      type: type,
      onOpenStore: onOpenStore,
      onDontShowAgainChanged: (value) => dontShowAgain = value,
    ),
  );

  return result ??
      AppUpdateBottomSheetResult(dontShowAgain: isOptional && dontShowAgain);
}

final class _AppUpdateBottomSheet extends StatefulWidget {
  const _AppUpdateBottomSheet({
    required this.update,
    required this.type,
    required this.onOpenStore,
    required this.onDontShowAgainChanged,
  });

  final AppVersionUpdate update;
  final AppUpdateType type;
  final Future<bool> Function() onOpenStore;
  final ValueChanged<bool> onDontShowAgainChanged;

  @override
  State<_AppUpdateBottomSheet> createState() => _AppUpdateBottomSheetState();
}

final class _AppUpdateBottomSheetState extends State<_AppUpdateBottomSheet> {
  bool _dontShowAgain = false;
  bool _isOpeningStore = false;

  bool get _isOptional => widget.type == AppUpdateType.optional;

  AppUpdateBottomSheetResult get _result =>
      AppUpdateBottomSheetResult(dontShowAgain: _isOptional && _dontShowAgain);

  void _setDontShowAgain(bool value) {
    setState(() => _dontShowAgain = value);
    widget.onDontShowAgainChanged(value);
  }

  void _close() {
    Navigator.of(context).pop(_result);
  }

  Future<void> _openStore() async {
    if (_isOpeningStore) return;

    setState(() => _isOpeningStore = true);
    var opened = false;
    try {
      opened = await widget.onOpenStore();
    } catch (_) {
      opened = false;
    }

    if (!mounted) return;
    if (!opened) {
      setState(() => _isOpeningStore = false);
      AppToast.showOverlay(
        context,
        AppLocalizations.of(context).forceUpdateOpenStoreFailed,
        type: AppToastType.error,
      );
      return;
    }

    if (_isOptional) {
      _close();
      return;
    }

    setState(() => _isOpeningStore = false);
  }

  Widget _buildUpdateButton(AppLocalizations l10n) {
    return AppButton.primary(
      label: l10n.forceUpdateAction,
      onPressed: _isOpeningStore ? null : _openStore,
      isLoading: _isOpeningStore,
      borderRadius: AppRadius.lg,
    );
  }

  Widget _buildLaterButton(AppLocalizations l10n) {
    return AppButton.outline(
      label: l10n.appUpdateMaybeLater,
      onPressed: _isOpeningStore ? null : _close,
      borderRadius: AppRadius.lg,
    );
  }

  Widget _buildOptionalActions(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = context.w(AppSpacing.sm);
        final availableButtonWidth = constraints.maxWidth - gap;
        final laterWidth = availableButtonWidth * 2 / 5;
        final updateWidth = availableButtonWidth * 3 / 5;
        final useHorizontalLayout =
            availableButtonWidth > 0 &&
            _labelFits(context, l10n.appUpdateMaybeLater, laterWidth) &&
            _labelFits(context, l10n.forceUpdateAction, updateWidth);

        if (!useHorizontalLayout) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLaterButton(l10n),
              SizedBox(height: context.w(AppSpacing.sm)),
              _buildUpdateButton(l10n),
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 2, child: _buildLaterButton(l10n)),
            SizedBox(width: gap),
            Expanded(flex: 3, child: _buildUpdateButton(l10n)),
          ],
        );
      },
    );
  }

  bool _labelFits(BuildContext context, String label, double maxWidth) {
    final style = Theme.of(context).textTheme.titleSmall?.copyWith(
      fontSize: context.sp(15.5),
      fontWeight: FontWeight.w700,
      letterSpacing: context.sp(-0.2),
    );
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width <= maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final title = _isOptional
        ? l10n.appUpdateOptionalTitle
        : l10n.forceUpdateTitle;
    final message = _isOptional
        ? l10n.appUpdateOptionalMessage
        : l10n.forceUpdateMessage;

    return PopScope(
      canPop: _isOptional,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: context.w(AppSpacing.lg)),
            Align(
              child: Icon(
                Icons.system_update,
                size: context.w(48),
                color: colors.primary,
              ),
            ),
            SizedBox(height: context.w(AppSpacing.xxxl)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontSize: context.sp(21),
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            SizedBox(height: context.w(AppSpacing.sm)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: context.sp(14),
                height: 1.45,
              ),
            ),
            SizedBox(height: context.w(AppSpacing.md)),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(context.w(AppRadius.md)),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(AppSpacing.lg),
                  vertical: context.w(AppSpacing.md),
                ),
                child: Text(
                  l10n.appUpdateVersionSummary(
                    widget.update.localVersion,
                    widget.update.storeVersion,
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
            ),
            if (_isOptional) ...[
              SizedBox(height: context.w(AppSpacing.xl)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCheckbox(
                    value: _dontShowAgain,
                    onChanged: _isOpeningStore ? null : _setDontShowAgain,
                  ),
                  SizedBox(width: context.w(AppSpacing.md)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _isOpeningStore
                          ? null
                          : () => _setDontShowAgain(!_dontShowAgain),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: context.w(AppSpacing.xxs),
                        ),
                        child: Text(
                          l10n.appUpdateDontShowAgain,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontSize: context.sp(13.5),
                                height: 1.35,
                              ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: context.w(AppSpacing.xl)),
            if (_isOptional)
              _buildOptionalActions(l10n)
            else
              _buildUpdateButton(l10n),
            SizedBox(height: context.w(AppSpacing.sm)),
          ],
        ),
      ),
    );
  }
}
