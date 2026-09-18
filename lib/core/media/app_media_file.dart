enum AppMediaKind { image, video, file }

enum AppMediaSource {
  cameraImage,
  cameraVideo,
  galleryImage,
  galleryVideo,
  galleryMedia,
  files,
}

/// A local selection. Picker paths may point to temporary platform cache files;
/// the project owns permanent storage and uploading.
final class AppMediaFile {
  const AppMediaFile({
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.kind,
    this.width,
    this.height,
    this.duration,
  });

  final String path;
  final String name;
  final int sizeBytes;
  final AppMediaKind kind;
  final int? width;
  final int? height;
  final Duration? duration;

  String get extension {
    final separator = name.lastIndexOf('.');
    return separator < 0 ? '' : name.substring(separator + 1).toLowerCase();
  }
}
