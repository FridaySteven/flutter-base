import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../core/widgets/app_toast.dart';
import 'gallery_section.dart';

final class GalleryDialogExamples extends StatefulWidget {
  const GalleryDialogExamples({super.key});

  @override
  State<GalleryDialogExamples> createState() => _GalleryDialogExamplesState();
}

final class _GalleryDialogExamplesState extends State<GalleryDialogExamples> {
  bool _isPreviewOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GallerySection(
      title: l10n.galleryFeedbackDialogs,
      description: l10n.galleryFeedbackDialogsDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final variant in AppConfirmationDialogVariant.values)
            GalleryExample(
              label: switch (variant) {
                AppConfirmationDialogVariant.neutral =>
                  l10n.galleryDialogNeutral,
                AppConfirmationDialogVariant.success =>
                  l10n.galleryDialogSuccess,
                AppConfirmationDialogVariant.warning =>
                  l10n.galleryDialogWarning,
                AppConfirmationDialogVariant.destructive =>
                  l10n.galleryDialogDestructive,
              },
              child: AppButton.outline(
                label: l10n.galleryFeedbackOpenDialog,
                onPressed: _isPreviewOpen ? null : () => _openVariant(variant),
              ),
            ),
          GalleryExample(
            label: l10n.demoUnsavedChanges,
            child: AppButton.outline(
              label: l10n.galleryFeedbackOpenDialog,
              onPressed: _isPreviewOpen
                  ? null
                  : () => _openPreview(
                      () => showAppDiscardChangesDialog(context: context),
                      l10n.demoDiscardConfirmed,
                    ),
            ),
          ),
          GalleryExample(
            label: l10n.galleryDialogAcknowledgment,
            child: AppButton.outline(
              label: l10n.galleryFeedbackOpenDialog,
              onPressed: _isPreviewOpen
                  ? null
                  : () => _openPreview(
                      () => showAppConfirmationDialog(
                        context: context,
                        title: l10n.galleryFeedbackToastSuccessMessage,
                        message: l10n.galleryDialogSuccessMessage,
                        confirmLabel: l10n.galleryDialogGotIt,
                        variant: AppConfirmationDialogVariant.success,
                        icon: Icons.task_alt_rounded,
                        showCancel: false,
                      ),
                      l10n.galleryActionComplete,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openVariant(AppConfirmationDialogVariant variant) {
    final l10n = AppLocalizations.of(context);
    final (title, message, confirmLabel) = switch (variant) {
      AppConfirmationDialogVariant.neutral => (
        l10n.galleryDialogNeutralTitle,
        l10n.galleryDialogNeutralMessage,
        l10n.galleryDialogApply,
      ),
      AppConfirmationDialogVariant.success => (
        l10n.galleryFeedbackToastSuccessMessage,
        l10n.galleryDialogSuccessMessage,
        l10n.galleryDialogContinue,
      ),
      AppConfirmationDialogVariant.warning => (
        l10n.galleryDialogWarningTitle,
        l10n.galleryDialogWarningMessage,
        l10n.galleryDialogReplace,
      ),
      AppConfirmationDialogVariant.destructive => (
        l10n.demoDeleteTitle,
        l10n.demoDeleteMessage,
        l10n.demoDelete,
      ),
    };
    return _openPreview(
      () => showAppConfirmationDialog(
        context: context,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        variant: variant,
      ),
      variant == AppConfirmationDialogVariant.destructive
          ? l10n.demoDeleteConfirmed
          : l10n.galleryActionComplete,
    );
  }

  Future<void> _openPreview(
    Future<bool> Function() showPreview,
    String confirmedMessage,
  ) async {
    if (_isPreviewOpen) return;
    setState(() => _isPreviewOpen = true);
    try {
      final confirmed = await showPreview();
      if (mounted && confirmed) {
        AppToast.show(context, confirmedMessage);
      }
    } finally {
      if (mounted) setState(() => _isPreviewOpen = false);
    }
  }
}
