import 'app_media_file.dart';

enum AppMediaValidationCode {
  count,
  kind,
  extension,
  size,
  dimensions,
  aspectRatio,
  duration,
  unreadable,
}

final class AppMediaValidationException implements Exception {
  const AppMediaValidationException(this.code);
  final AppMediaValidationCode code;
}

/// Validation rules, not conversion or compression settings.
/// The server should independently enforce the same upload constraints.
final class AppMediaPreset {
  const AppMediaPreset({
    this.allowedKinds = const {
      AppMediaKind.image,
      AppMediaKind.video,
      AppMediaKind.file,
    },
    this.allowedExtensions = const {},
    this.sources = const {...AppMediaSource.values},
    this.maxCount = 1,
    this.maxBytes,
    this.minWidth,
    this.minHeight,
    this.maxWidth,
    this.maxHeight,
    this.aspectRatio,
    this.aspectRatioTolerance = 0.02,
    this.maxVideoDuration,
  }) : assert(maxCount > 0),
       assert(maxBytes == null || maxBytes > 0),
       assert(minWidth == null || minWidth > 0),
       assert(minHeight == null || minHeight > 0),
       assert(maxWidth == null || maxWidth > 0),
       assert(maxHeight == null || maxHeight > 0),
       assert(minWidth == null || maxWidth == null || minWidth <= maxWidth),
       assert(minHeight == null || maxHeight == null || minHeight <= maxHeight),
       assert(aspectRatio == null || aspectRatio > 0),
       assert(aspectRatioTolerance >= 0);

  const AppMediaPreset.avatar({int maxBytes = 5 * 1024 * 1024})
    : this(
        allowedKinds: const {AppMediaKind.image},
        allowedExtensions: const {'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'},
        sources: const {
          AppMediaSource.cameraImage,
          AppMediaSource.galleryImage,
          AppMediaSource.files,
        },
        maxBytes: maxBytes,
      );

  final Set<AppMediaKind> allowedKinds;

  /// Extensions are case insensitive, with or without a leading dot.
  final Set<String> allowedExtensions;
  final Set<AppMediaSource> sources;
  final int maxCount;
  final int? maxBytes;
  final int? minWidth;
  final int? minHeight;
  final int? maxWidth;
  final int? maxHeight;
  final double? aspectRatio;
  final double aspectRatioTolerance;
  final Duration? maxVideoDuration;

  bool get needsImageDimensions =>
      minWidth != null ||
      minHeight != null ||
      maxWidth != null ||
      maxHeight != null ||
      aspectRatio != null;

  Set<String> get normalizedExtensions => allowedExtensions
      .map((value) => value.toLowerCase().replaceFirst(RegExp(r'^\.'), ''))
      .toSet();

  bool allowsSource(AppMediaSource source) {
    if (!sources.contains(source)) return false;
    return switch (source) {
      AppMediaSource.cameraImage ||
      AppMediaSource.galleryImage => allowedKinds.contains(AppMediaKind.image),
      AppMediaSource.cameraVideo ||
      AppMediaSource.galleryVideo => allowedKinds.contains(AppMediaKind.video),
      AppMediaSource.galleryMedia =>
        allowedKinds.contains(AppMediaKind.image) &&
            allowedKinds.contains(AppMediaKind.video),
      AppMediaSource.files => true,
    };
  }

  AppMediaValidationCode? validate(List<AppMediaFile> files) {
    if (files.length > maxCount) return AppMediaValidationCode.count;
    for (final file in files) {
      final error = validateFile(file);
      if (error != null) return error;
    }
    return null;
  }

  AppMediaValidationCode? validateFile(AppMediaFile file) {
    if (!allowedKinds.contains(file.kind)) return AppMediaValidationCode.kind;
    if (allowedExtensions.isNotEmpty &&
        !normalizedExtensions.contains(file.extension)) {
      return AppMediaValidationCode.extension;
    }
    if (file.sizeBytes < 0) return AppMediaValidationCode.unreadable;
    if (maxBytes != null && file.sizeBytes > maxBytes!) {
      return AppMediaValidationCode.size;
    }
    if (file.kind == AppMediaKind.image && needsImageDimensions) {
      final width = file.width;
      final height = file.height;
      if (width == null || height == null || width <= 0 || height <= 0) {
        return AppMediaValidationCode.unreadable;
      }
      if ((minWidth != null && width < minWidth!) ||
          (minHeight != null && height < minHeight!) ||
          (maxWidth != null && width > maxWidth!) ||
          (maxHeight != null && height > maxHeight!)) {
        return AppMediaValidationCode.dimensions;
      }
      if (aspectRatio != null &&
          (width / height - aspectRatio!).abs() > aspectRatioTolerance) {
        return AppMediaValidationCode.aspectRatio;
      }
    }
    if (file.kind == AppMediaKind.video && maxVideoDuration != null) {
      if (file.duration == null) return AppMediaValidationCode.unreadable;
      if (file.duration! > maxVideoDuration!) {
        return AppMediaValidationCode.duration;
      }
    }
    return null;
  }
}
