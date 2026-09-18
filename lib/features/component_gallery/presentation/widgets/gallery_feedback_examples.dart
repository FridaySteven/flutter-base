import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/connectivity/internet_cubit.dart';
import '../../../../core/connectivity/internet_status.dart';
import '../../../../core/connectivity/internet_status_banner.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_primary_bottom_sheet.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../app_gate/domain/services/app_version_update_service.dart';
import '../../../app_gate/presentation/widgets/app_update_bottom_sheet.dart';
import 'gallery_dialog_examples.dart';
import 'gallery_section.dart';

final class GalleryFeedbackExamples extends StatelessWidget {
  const GalleryFeedbackExamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: l10n.galleryFeedbackToasts,
          description: l10n.galleryFeedbackToastsDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final type in AppToastType.values)
                for (final description in [false, true])
                  for (final closeButton in [false, true])
                    _ToastExample(
                      type: type,
                      withDescription: description,
                      withCloseButton: closeButton,
                    ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.galleryFeedbackSheets,
          description: l10n.galleryFeedbackSheetsDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final variant in _SheetVariant.values)
                GalleryExample(
                  label: variant.label(l10n),
                  child: AppButton.outline(
                    label: l10n.galleryFeedbackOpenSheet,
                    onPressed: () => _openSheet(context, variant),
                  ),
                ),
            ],
          ),
        ),
        const GalleryDialogExamples(),
        GallerySection(
          title: l10n.galleryFeedbackUpdates,
          description: l10n.galleryFeedbackUpdatesDescription,
          child: const _UpdateExamples(),
        ),
        GallerySection(
          title: l10n.galleryFeedbackConnectivity,
          description: l10n.galleryFeedbackConnectivityDescription,
          child: const _ConnectivityExample(),
        ),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context, _SheetVariant variant) async {
    final l10n = AppLocalizations.of(context);
    final explicitClose = variant == _SheetVariant.explicitClose;
    final customStyle = variant == _SheetVariant.customStyle;
    await showAppPrimaryBottomSheet<void>(
      context: context,
      maxHeightFactor: variant == _SheetVariant.scrolling ? 0.75 : 0.55,
      topRadius: variant == _SheetVariant.defaultStyle ? 0 : AppRadius.xxl,
      color: customStyle
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : null,
      padding: customStyle ? const EdgeInsets.all(AppSpacing.xxxl) : null,
      barrierDismissible: !explicitClose,
      swipeDismissible: !explicitClose,
      builder: (sheetContext) => PopScope(
        canPop: !explicitClose,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                variant.label(l10n),
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                explicitClose
                    ? l10n.galleryFeedbackSheetExplicitDescription
                    : l10n.galleryFeedbackSheetDismissDescription,
              ),
              if (variant == _SheetVariant.scrolling)
                for (var index = 1; index <= 16; index++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: Text('${l10n.galleryFeedbackSheetItem} $index'),
                  ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: l10n.galleryFeedbackClosePreview,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _UpdateExamples extends StatefulWidget {
  const _UpdateExamples();

  @override
  State<_UpdateExamples> createState() => _UpdateExamplesState();
}

final class _UpdateExamplesState extends State<_UpdateExamples> {
  bool _failFirstAttempt = false;
  bool _isPreviewOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.galleryFeedbackUpdateSimulateError)),
            const SizedBox(width: AppSpacing.md),
            Semantics(
              label: l10n.galleryFeedbackUpdateSimulateError,
              child: AppSwitch(
                value: _failFirstAttempt,
                onChanged: _isPreviewOpen
                    ? null
                    : (value) => setState(() => _failFirstAttempt = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _failFirstAttempt
              ? l10n.galleryFeedbackUpdateErrorHint
              : l10n.galleryFeedbackUpdateSuccessHint,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final type in AppUpdateType.values)
          GalleryExample(
            label: type == AppUpdateType.optional
                ? l10n.galleryFeedbackUpdateOptional
                : l10n.galleryFeedbackUpdateForced,
            child: AppButton.outline(
              label: l10n.galleryFeedbackOpenSheet,
              onPressed: _isPreviewOpen ? null : () => _openUpdate(type),
            ),
          ),
      ],
    );
  }

  Future<void> _openUpdate(AppUpdateType type) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    var failNextAttempt = _failFirstAttempt;
    var sheetOpen = true;
    setState(() => _isPreviewOpen = true);
    try {
      await showAppUpdateBottomSheet(
        context: context,
        update: const AppVersionUpdate(
          localVersion: '1.0.0',
          storeVersion: '1.1.0',
          appStoreLink: '',
        ),
        type: type,
        onOpenStore: () async {
          // Keep the real loading/disabled states visible without store access.
          await Future<void>.delayed(const Duration(milliseconds: 900));
          if (!sheetOpen) return false;
          if (failNextAttempt) {
            failNextAttempt = false;
            return false;
          }
          // Every failure is one-shot, including forced mode. Its next Update
          // action always closes the preview, providing an explicit exit.
          // Optional updates already close themselves after success.
          if (type == AppUpdateType.force && rootNavigator.mounted) {
            rootNavigator.pop(
              const AppUpdateBottomSheetResult(dontShowAgain: false),
            );
          }
          return true;
        },
      );
    } finally {
      sheetOpen = false;
      if (mounted) setState(() => _isPreviewOpen = false);
    }
  }
}

enum _SheetVariant {
  defaultStyle,
  rounded,
  scrolling,
  customStyle,
  explicitClose;

  String label(AppLocalizations l10n) => switch (this) {
    defaultStyle => l10n.galleryFeedbackSheetDefault,
    rounded => l10n.galleryFeedbackSheetRounded,
    scrolling => l10n.galleryFeedbackSheetScrolling,
    customStyle => l10n.galleryFeedbackSheetCustom,
    explicitClose => l10n.galleryFeedbackSheetExplicit,
  };
}

final class _ToastExample extends StatefulWidget {
  const _ToastExample({
    required this.type,
    required this.withDescription,
    required this.withCloseButton,
  });

  final AppToastType type;
  final bool withDescription;
  final bool withCloseButton;

  @override
  State<_ToastExample> createState() => _ToastExampleState();
}

final class _ToastExampleState extends State<_ToastExample> {
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typeLabel = widget.type == AppToastType.success
        ? l10n.galleryFeedbackToastSuccess
        : l10n.galleryFeedbackToastError;
    final message = widget.type == AppToastType.success
        ? l10n.galleryFeedbackToastSuccessMessage
        : l10n.galleryFeedbackToastErrorMessage;
    final description = widget.withDescription
        ? l10n.galleryFeedbackToastDetail
        : null;
    final options = [
      typeLabel,
      if (widget.withDescription) l10n.galleryFeedbackToastDescription,
      if (widget.withCloseButton) l10n.galleryFeedbackToastClose,
      if (!widget.withDescription && !widget.withCloseButton)
        l10n.galleryFeedbackToastPlain,
    ];

    return GalleryExample(
      label: 'AppToastContent · ${options.join(' · ')}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_visible)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppToastContent(
                message: message,
                type: widget.type,
                description: description,
                showCloseButton: widget.withCloseButton,
                onClose: () => setState(() => _visible = false),
              ),
            )
          else
            AppButton.outline(
              label: l10n.galleryFeedbackRestoreToast,
              onPressed: () => setState(() => _visible = true),
            ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton.outline(
                label: l10n.galleryFeedbackShowToast,
                onPressed: () => AppToast.show(
                  context,
                  message,
                  type: widget.type,
                  description: description,
                  showCloseButton: widget.withCloseButton,
                ),
              ),
              AppButton.outline(
                label: l10n.galleryFeedbackShowOverlay,
                onPressed: () => AppToast.showOverlay(
                  context,
                  message,
                  type: widget.type,
                  description: description,
                  showCloseButton: widget.withCloseButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _ConnectivityExample extends StatefulWidget {
  const _ConnectivityExample();

  @override
  State<_ConnectivityExample> createState() => _ConnectivityExampleState();
}

final class _ConnectivityExampleState extends State<_ConnectivityExample> {
  final _previewCubit = _PreviewInternetCubit();
  InternetConnectionStatus _status = InternetConnectionStatus.offline;
  bool _enabled = true;

  @override
  void dispose() {
    _previewCubit.close();
    super.dispose();
  }

  String _label(AppLocalizations l10n, InternetConnectionStatus status) =>
      switch (status) {
        InternetConnectionStatus.checking => l10n.galleryFeedbackChecking,
        InternetConnectionStatus.online => l10n.galleryFeedbackOnline,
        InternetConnectionStatus.offline => l10n.galleryFeedbackOffline,
        InternetConnectionStatus.serverUnavailable =>
          l10n.galleryFeedbackServerUnavailable,
        InternetConnectionStatus.connectionFailed =>
          l10n.galleryFeedbackConnectionFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final status in InternetConnectionStatus.values)
              AppButton(
                variant: status == _status
                    ? AppButtonVariant.primary
                    : AppButtonVariant.outline,
                label: _label(l10n, status),
                onPressed: () {
                  setState(() => _status = status);
                  _previewCubit.select(status);
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: Text(l10n.galleryFeedbackBannerEnabled)),
            const SizedBox(width: AppSpacing.md),
            Semantics(
              label: l10n.galleryFeedbackBannerEnabled,
              child: AppSwitch(
                value: _enabled,
                onChanged: (value) => setState(() => _enabled = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GalleryExample(
          label: 'InternetStatusBannerGate · InternetStatusBanner',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: ColoredBox(
              color: colors.surfaceContainer,
              child: SizedBox(
                height: MediaQuery.textScalerOf(context).scale(180),
                child: BlocProvider<InternetCubit>.value(
                  value: _previewCubit,
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: InternetStatusBannerGate(
                      enabled: _enabled,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            l10n.galleryFeedbackSampleContent,
                            textAlign: TextAlign.center,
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
        Text(
          l10n.galleryFeedbackConnectivityHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Owns only gallery state: no service, platform connectivity or API probes.
final class _PreviewInternetCubit extends InternetCubit {
  _PreviewInternetCubit() : super.noop() {
    select(InternetConnectionStatus.offline);
  }

  bool _wasUnavailable = false;

  void select(InternetConnectionStatus status) {
    final recovered =
        _wasUnavailable && status == InternetConnectionStatus.online;
    if (status.isUnavailable) {
      _wasUnavailable = true;
    } else if (recovered) {
      _wasUnavailable = false;
    }
    emit(
      state.copyWith(
        status: status,
        recoveryTick: state.recoveryTick + (recovered ? 1 : 0),
      ),
    );
  }
}
