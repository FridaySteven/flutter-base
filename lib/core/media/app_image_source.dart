import 'dart:typed_data';

/// Describes an image without coupling shared UI to a picker package.
sealed class AppImageSource {
  const AppImageSource();

  const factory AppImageSource.network(String url) = AppNetworkImageSource;
  const factory AppImageSource.file(String path) = AppFileImageSource;
  const factory AppImageSource.memory(Uint8List bytes) = AppMemoryImageSource;
}

final class AppNetworkImageSource extends AppImageSource {
  const AppNetworkImageSource(this.url);
  final String url;
}

final class AppFileImageSource extends AppImageSource {
  const AppFileImageSource(this.path);
  final String path;
}

final class AppMemoryImageSource extends AppImageSource {
  const AppMemoryImageSource(this.bytes);
  final Uint8List bytes;
}
