import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart' as files;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../app_media_file.dart';
import '../app_media_picker.dart';
import '../app_media_preset.dart';

final class PlatformAppMediaPicker implements AppMediaPicker {
  final ImagePicker _imagePicker = ImagePicker();
  bool _busy = false;
  Future<void>? _initialization;
  List<XFile> _recoveredFiles = const [];
  AppMediaKind? _recoveredKind;
  AppMediaPickerException? _recoveryError;

  @override
  bool get isAvailable => Platform.isAndroid || Platform.isIOS;

  @override
  bool get supportsRecovery => Platform.isAndroid;

  @override
  Set<AppMediaSource> get supportedSources {
    if (!isAvailable) return const {};
    return {
      if (_imagePicker.supportsImageSource(ImageSource.camera)) ...{
        AppMediaSource.cameraImage,
        AppMediaSource.cameraVideo,
      },
      AppMediaSource.galleryImage,
      AppMediaSource.galleryVideo,
      AppMediaSource.galleryMedia,
      AppMediaSource.files,
    };
  }

  @override
  Future<void> initialize() =>
      (_initialization ??= _retrieveLostFiles()).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          _recoveryError ??= const AppMediaPickerException(
            AppMediaPickerFailure.unreadable,
          );
        },
      );

  Future<void> _retrieveLostFiles() async {
    if (!supportsRecovery) return;
    try {
      final response = await _imagePicker.retrieveLostData();
      _recoveryError = null;
      _recoveredFiles = response.files ?? const [];
      _recoveredKind = switch (response.type) {
        RetrieveType.image => AppMediaKind.image,
        RetrieveType.video => AppMediaKind.video,
        RetrieveType.media || null => null,
      };
      if (response.exception case final error?) {
        _recoveryError = _mapError(error);
      }
    } catch (error) {
      _recoveryError = _mapError(error);
    }
  }

  @override
  void clearRecoveredFiles() {
    _recoveredFiles = const [];
    _recoveredKind = null;
    _recoveryError = null;
  }

  @override
  Future<List<AppMediaFile>> recoverLostFiles({
    required AppMediaPreset preset,
  }) async {
    if (_busy) throw const AppMediaPickerException(AppMediaPickerFailure.busy);
    _busy = true;
    try {
      await initialize();
      if (_recoveryError case final error?) throw error;
      return await _readSelections(_recoveredFiles, preset, _recoveredKind);
    } catch (error) {
      if (error is AppMediaValidationException) rethrow;
      throw _mapError(error);
    } finally {
      _busy = false;
    }
  }

  @override
  Future<List<AppMediaFile>> pick({
    required AppMediaSource source,
    required AppMediaPreset preset,
  }) async {
    if (!supportedSources.contains(source) || !preset.allowsSource(source)) {
      throw const AppMediaPickerException(AppMediaPickerFailure.unavailable);
    }
    if (_busy) throw const AppMediaPickerException(AppMediaPickerFailure.busy);
    _busy = true;
    try {
      await initialize();
      final selections = await _pick(source, preset);
      final kind = switch (source) {
        AppMediaSource.cameraImage ||
        AppMediaSource.galleryImage => AppMediaKind.image,
        AppMediaSource.cameraVideo ||
        AppMediaSource.galleryVideo => AppMediaKind.video,
        AppMediaSource.galleryMedia || AppMediaSource.files => null,
      };
      return await _readSelections(selections, preset, kind);
    } catch (error) {
      if (error is AppMediaValidationException) rethrow;
      throw _mapError(error);
    } finally {
      _busy = false;
    }
  }

  Future<List<XFile>> _pick(
    AppMediaSource source,
    AppMediaPreset preset,
  ) async {
    final multiple = preset.maxCount > 1;
    switch (source) {
      case AppMediaSource.cameraImage:
        final file = await _imagePicker.pickImage(
          source: ImageSource.camera,
          requestFullMetadata: false,
        );
        return [?file];
      case AppMediaSource.cameraVideo:
        final file = await _imagePicker.pickVideo(
          source: ImageSource.camera,
          maxDuration: preset.maxVideoDuration,
        );
        return [?file];
      case AppMediaSource.galleryImage:
        if (multiple) {
          return _imagePicker.pickMultiImage(
            limit: preset.maxCount,
            requestFullMetadata: false,
          );
        }
        final file = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          requestFullMetadata: false,
        );
        return [?file];
      case AppMediaSource.galleryVideo:
        if (multiple) {
          return _imagePicker.pickMultiVideo(limit: preset.maxCount);
        }
        final file = await _imagePicker.pickVideo(source: ImageSource.gallery);
        return [?file];
      case AppMediaSource.galleryMedia:
        if (multiple) {
          return _imagePicker.pickMultipleMedia(
            limit: preset.maxCount,
            requestFullMetadata: false,
          );
        }
        final file = await _imagePicker.pickMedia(requestFullMetadata: false);
        return [?file];
      case AppMediaSource.files:
        // iOS requires UTIs. Final extension/kind checks are always enforced
        // after selection, including platforms that ignore a dialog filter.
        final groups = <files.XTypeGroup>[
          if (preset.allowedExtensions.isNotEmpty)
            files.XTypeGroup(
              extensions: preset.normalizedExtensions.toList(),
              uniformTypeIdentifiers: const ['public.item'],
            ),
        ];
        if (multiple) return files.openFiles(acceptedTypeGroups: groups);
        final file = await files.openFile(acceptedTypeGroups: groups);
        return [?file];
    }
  }

  Future<List<AppMediaFile>> _readSelections(
    List<XFile> selections,
    AppMediaPreset preset,
    AppMediaKind? knownKind,
  ) async {
    // Count is checked before reading metadata, so an ignored picker limit
    // cannot trigger expensive processing of an arbitrarily large selection.
    if (selections.length > preset.maxCount) {
      throw const AppMediaValidationException(AppMediaValidationCode.count);
    }
    final result = <AppMediaFile>[];
    for (final file in selections) {
      final detectedKind = _kind(file);
      final kind = detectedKind == AppMediaKind.file
          ? knownKind ?? detectedKind
          : detectedKind;
      final size = await file.length();
      int? width;
      int? height;
      Duration? duration;
      // Size/type rules precede decoding and keep rejected selections cheap.
      final allowedSize = preset.maxBytes == null || size <= preset.maxBytes!;
      if (allowedSize && preset.allowedKinds.contains(kind)) {
        if (kind == AppMediaKind.image && preset.needsImageDimensions) {
          final buffer = await ui.ImmutableBuffer.fromFilePath(file.path);
          try {
            final descriptor = await ui.ImageDescriptor.encoded(buffer);
            try {
              width = descriptor.width;
              height = descriptor.height;
            } finally {
              descriptor.dispose();
            }
          } finally {
            buffer.dispose();
          }
        } else if (kind == AppMediaKind.video &&
            preset.maxVideoDuration != null) {
          final controller = VideoPlayerController.file(
            File(file.path),
            videoPlayerOptions: VideoPlayerOptions(
              mixWithOthers: true,
              preventsDisplaySleepDuringVideoPlayback: false,
            ),
          );
          try {
            await controller.initialize().timeout(const Duration(seconds: 20));
            duration = controller.value.duration;
            width = controller.value.size.width.round();
            height = controller.value.size.height.round();
          } finally {
            // Let eventual disposal continue even if a native create call is
            // stuck, without holding every future chooser behind the lock.
            await controller.dispose().timeout(
              const Duration(seconds: 3),
              onTimeout: () {},
            );
          }
        }
      }
      result.add(
        AppMediaFile(
          path: file.path,
          name: file.name,
          sizeBytes: size,
          kind: kind,
          width: width,
          height: height,
          duration: duration,
        ),
      );
    }
    final error = preset.validate(result);
    if (error != null) throw AppMediaValidationException(error);
    return result;
  }

  AppMediaKind _kind(XFile file) {
    final mime = file.mimeType ?? '';
    final extension = file.name.split('.').last.toLowerCase();
    if (mime.startsWith('image/') ||
        const {
          'jpg',
          'jpeg',
          'png',
          'gif',
          'webp',
          'heic',
          'heif',
          'bmp',
          'avif',
        }.contains(extension)) {
      return AppMediaKind.image;
    }
    if (mime.startsWith('video/') ||
        const {
          'mp4',
          'mov',
          'm4v',
          'webm',
          'mkv',
          'avi',
          '3gp',
        }.contains(extension)) {
      return AppMediaKind.video;
    }
    return AppMediaKind.file;
  }

  AppMediaPickerException _mapError(Object error) {
    if (error is AppMediaPickerException) return error;
    if (error is MissingPluginException || error is UnsupportedError) {
      return const AppMediaPickerException(AppMediaPickerFailure.unavailable);
    }
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      if (code.contains('denied') || code.contains('restricted')) {
        return const AppMediaPickerException(
          AppMediaPickerFailure.permissionDenied,
        );
      }
      if (code.contains('already_active')) {
        return const AppMediaPickerException(AppMediaPickerFailure.busy);
      }
    }
    return const AppMediaPickerException(AppMediaPickerFailure.unreadable);
  }
}
