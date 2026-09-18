import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../media/app_image_source.dart';
import '../media/app_media_file.dart';
import '../media/app_media_picker.dart';
import '../media/app_media_picker_factory.dart';
import '../media/app_media_preset.dart';
import 'app_image.dart';
import 'app_image_viewer.dart';
import 'app_primary_bottom_sheet.dart';

/// A real [FormField] with staged local files. Cancelled or invalid selections
/// leave the current value intact; upload/storage remain a project concern.
final class AppMediaField extends StatefulWidget {
  const AppMediaField({
    required this.label,
    this.preset = const AppMediaPreset(),
    this.picker,
    this.initialValue = const [],
    this.onChanged,
    this.onSaved,
    this.validator,
    this.enabled = true,
    this.helperText,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    super.key,
  });

  final String label;
  final AppMediaPreset preset;
  final AppMediaPicker? picker;
  final List<AppMediaFile> initialValue;
  final ValueChanged<List<AppMediaFile>>? onChanged;
  final FormFieldSetter<List<AppMediaFile>>? onSaved;
  final FormFieldValidator<List<AppMediaFile>>? validator;
  final bool enabled;
  final String? helperText;
  final AutovalidateMode autovalidateMode;

  @override
  State<AppMediaField> createState() => AppMediaFieldState();
}

final class AppMediaFieldState extends State<AppMediaField> {
  final _fieldKey = GlobalKey<FormFieldState<List<AppMediaFile>>>();
  late AppMediaPicker _picker = widget.picker ?? createAppMediaPicker();
  bool _busy = false;
  String? _operationMessage;
  bool _operationFailed = false;
  int _operationGeneration = 0;

  List<AppMediaFile> get value =>
      List.unmodifiable(_fieldKey.currentState?.value ?? widget.initialValue);

  @override
  void didUpdateWidget(covariant AppMediaField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picker != widget.picker) {
      _picker = widget.picker ?? createAppMediaPicker();
      _operationGeneration++;
    }
    if (!widget.enabled && oldWidget.enabled) {
      _operationGeneration++;
    }
  }

  List<AppMediaSource> get _sources =>
      _picker.supportedSources.where(widget.preset.allowsSource).toList();

  Future<void> choose() async {
    if (_busy || !widget.enabled || !_picker.isAvailable || _sources.isEmpty) {
      return;
    }
    final generation = ++_operationGeneration;
    setState(() {
      _busy = true;
      _operationMessage = null;
    });
    try {
      final available = _sources;
      final locale = Localizations.localeOf(context);
      final media = MediaQuery.of(context);
      final source = available.length == 1
          ? available.single
          : await showAppPrimaryBottomSheet<AppMediaSource>(
              context: context,
              maxHeightFactor: .75,
              topRadius: AppRadius.xl,
              builder: (sheetContext) => Localizations.override(
                context: sheetContext,
                locale: locale,
                child: MediaQuery(
                  data: MediaQuery.of(sheetContext).copyWith(
                    textScaler: media.textScaler,
                    disableAnimations: media.disableAnimations,
                  ),
                  child: Builder(
                    builder: (localizedContext) {
                      final l10n = AppLocalizations.of(localizedContext);
                      return ListView(
                        shrinkWrap: true,
                        children: [
                          Text(
                            l10n.mediaChooseSource,
                            style: Theme.of(
                              localizedContext,
                            ).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final source in available)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(_sourceIcon(source)),
                              title: Text(_sourceLabel(l10n, source)),
                              onTap: () =>
                                  Navigator.of(sheetContext).pop(source),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
      if (source == null || !mounted || generation != _operationGeneration) {
        return;
      }
      final selected = await _picker.pick(
        source: source,
        preset: widget.preset,
      );
      if (!mounted || generation != _operationGeneration || selected.isEmpty) {
        return;
      }
      _accept(selected);
    } catch (error) {
      if (mounted && generation == _operationGeneration) _showFailure(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> recoverLostSelection() async {
    if (_busy || !widget.enabled || !_picker.supportsRecovery) return;
    final generation = ++_operationGeneration;
    setState(() {
      _busy = true;
      _operationMessage = null;
    });
    try {
      final recovered = await _picker.recoverLostFiles(preset: widget.preset);
      if (!mounted || generation != _operationGeneration) return;
      if (recovered.isEmpty) {
        setState(() {
          _operationFailed = false;
          _operationMessage = AppLocalizations.of(
            context,
          ).mediaNothingToRecover;
        });
      } else if (_accept(recovered)) {
        _picker.clearRecoveredFiles();
      }
    } catch (error) {
      if (mounted && generation == _operationGeneration) _showFailure(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _accept(List<AppMediaFile> selected) {
    final code = widget.preset.validate(selected);
    if (code != null) {
      setState(() {
        _operationFailed = true;
        _operationMessage = _validationMessage(
          AppLocalizations.of(context),
          code,
        );
      });
      return false;
    }
    _change(List.unmodifiable(selected));
    return true;
  }

  void _change(List<AppMediaFile> selected) {
    setState(() => _operationMessage = null);
    _fieldKey.currentState?.didChange(selected);
    widget.onChanged?.call(selected);
  }

  void _showFailure(Object error) {
    final l10n = AppLocalizations.of(context);
    if (error is AppMediaValidationException) {
      setState(() {
        _operationFailed = true;
        _operationMessage = _validationMessage(l10n, error.code);
      });
      return;
    }
    final failure = error is AppMediaPickerException
        ? error.failure
        : AppMediaPickerFailure.unreadable;
    setState(() {
      _operationFailed = true;
      _operationMessage = switch (failure) {
        AppMediaPickerFailure.unavailable => l10n.mediaPickerUnavailable,
        AppMediaPickerFailure.permissionDenied => l10n.mediaPermissionDenied,
        AppMediaPickerFailure.busy => l10n.mediaPickerBusy,
        AppMediaPickerFailure.unreadable => l10n.mediaReadFailed,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return FormField<List<AppMediaFile>>(
      key: _fieldKey,
      initialValue: List.unmodifiable(widget.initialValue),
      enabled: widget.enabled,
      onSaved: widget.onSaved,
      onReset: () {
        _operationGeneration++;
        setState(() {
          _operationMessage = null;
        });
        widget.onChanged?.call(List.unmodifiable(widget.initialValue));
      },
      autovalidateMode: widget.autovalidateMode,
      validator: (files) {
        final code = widget.preset.validate(files ?? const []);
        return code == null
            ? widget.validator?.call(files)
            : _validationMessage(l10n, code);
      },
      builder: (field) {
        final files = field.value ?? const <AppMediaFile>[];
        return InputDecorator(
          decoration: InputDecoration(
            labelText: widget.label,
            enabled: widget.enabled,
            helper: widget.helperText == null ? null : Text(widget.helperText!),
            error: field.errorText == null ? null : Text(field.errorText!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, file) in files.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      if (file.kind == AppMediaKind.image)
                        Semantics(
                          button: true,
                          label: l10n.mediaPreviewImage,
                          child: InkWell(
                            onTap: () {
                              final images = files
                                  .where(
                                    (item) => item.kind == AppMediaKind.image,
                                  )
                                  .toList();
                              showAppImageViewer(
                                context: context,
                                sources: images
                                    .map(
                                      (item) => AppImageSource.file(item.path),
                                    )
                                    .toList(),
                                initialIndex: images.indexOf(file),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: AppImage(
                                source: AppImageSource.file(file.path),
                                width: 56,
                                height: 56,
                                semanticLabel: file.name,
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: Icon(
                            file.kind == AppMediaKind.video
                                ? Icons.video_file_outlined
                                : Icons.insert_drive_file_outlined,
                          ),
                        ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _fileSummary(file),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: widget.enabled && !_busy
                            ? () => _change([...files]..removeAt(index))
                            : null,
                        tooltip: l10n.mediaRemoveFile,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed:
                        widget.enabled &&
                            !_busy &&
                            _picker.isAvailable &&
                            _sources.isNotEmpty
                        ? choose
                        : null,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.attach_file),
                    label: Text(
                      files.isEmpty
                          ? l10n.mediaChooseFiles
                          : l10n.mediaReplaceSelection,
                    ),
                  ),
                  if (_picker.supportsRecovery)
                    TextButton.icon(
                      onPressed: widget.enabled && !_busy
                          ? recoverLostSelection
                          : null,
                      icon: const Icon(Icons.restore),
                      label: Text(l10n.mediaRecoverSelection),
                    ),
                ],
              ),
              if (!_picker.isAvailable || _sources.isEmpty)
                Text(
                  l10n.mediaPickerUnavailable,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (_operationMessage case final message?)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _operationFailed
                            ? colors.error
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _fileSummary(AppMediaFile file) {
    final size = _formatSize(file.sizeBytes);
    final dimensions = file.width != null && file.height != null
        ? ' · ${file.width} × ${file.height}'
        : '';
    final duration = file.duration == null
        ? ''
        : ' · ${file.duration!.inMinutes}:${(file.duration!.inSeconds % 60).toString().padLeft(2, '0')}';
    return '$size$dimensions$duration';
  }

  String _formatSize(int bytes) {
    final number = NumberFormat(
      '0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    if (bytes < 1024) return '${number.format(bytes)} B';
    if (bytes < 1024 * 1024) return '${number.format(bytes / 1024)} KiB';
    return '${number.format(bytes / (1024 * 1024))} MiB';
  }

  String _validationMessage(
    AppLocalizations l10n,
    AppMediaValidationCode code,
  ) => switch (code) {
    AppMediaValidationCode.count => l10n.mediaTooManyFiles(
      widget.preset.maxCount,
    ),
    AppMediaValidationCode.kind ||
    AppMediaValidationCode.extension => l10n.mediaInvalidType,
    AppMediaValidationCode.size => l10n.mediaFileTooLarge(
      _formatSize(widget.preset.maxBytes ?? 0),
    ),
    AppMediaValidationCode.dimensions => l10n.mediaInvalidDimensions,
    AppMediaValidationCode.aspectRatio => l10n.mediaInvalidAspectRatio(
      widget.preset.aspectRatio!.toStringAsFixed(2),
    ),
    AppMediaValidationCode.duration => l10n.mediaVideoTooLong(
      widget.preset.maxVideoDuration!.inSeconds,
    ),
    AppMediaValidationCode.unreadable => l10n.mediaReadFailed,
  };

  String _sourceLabel(AppLocalizations l10n, AppMediaSource source) =>
      switch (source) {
        AppMediaSource.cameraImage => l10n.mediaTakePhoto,
        AppMediaSource.cameraVideo => l10n.mediaRecordVideo,
        AppMediaSource.galleryImage => l10n.mediaGalleryImages,
        AppMediaSource.galleryVideo => l10n.mediaGalleryVideos,
        AppMediaSource.galleryMedia => l10n.mediaGalleryMixed,
        AppMediaSource.files => l10n.mediaBrowseFiles,
      };

  IconData _sourceIcon(AppMediaSource source) => switch (source) {
    AppMediaSource.cameraImage => Icons.camera_alt_outlined,
    AppMediaSource.cameraVideo => Icons.videocam_outlined,
    AppMediaSource.galleryImage => Icons.photo_library_outlined,
    AppMediaSource.galleryVideo => Icons.video_library_outlined,
    AppMediaSource.galleryMedia => Icons.perm_media_outlined,
    AppMediaSource.files => Icons.folder_open_outlined,
  };
}
