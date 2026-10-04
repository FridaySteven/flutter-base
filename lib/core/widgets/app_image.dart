import 'dart:io';

import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../media/app_image_source.dart';
import 'app_network_image.dart';

/// Shared images with bounded thumbnails and recoverable network failures.
final class AppImage extends StatelessWidget {
  const AppImage({
    this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.fallback,
    this.cacheWidth,
    this.enableTapRetry = false,
    super.key,
  });

  final AppImageSource? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;
  final Widget? fallback;
  final int? cacheWidth;

  /// Whether a failed network image handles taps to retry.
  ///
  /// Defaults to false so ancestors can handle taps. Automatic and
  /// connection-recovery retries remain enabled. Local images are unaffected.
  final bool enableTapRetry;

  @override
  Widget build(BuildContext context) {
    final image = source;
    final placeholder =
        fallback ??
        ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              semanticLabel: AppLocalizations.of(context).mediaImageUnavailable,
            ),
          ),
        );
    if (image == null) {
      return SizedBox(width: width, height: height, child: placeholder);
    }
    final ImageProvider<Object> provider = switch (image) {
      AppNetworkImageSource(:final url) => NetworkImage(url),
      AppFileImageSource(:final path) => FileImage(File(path)),
      AppMemoryImageSource(:final bytes) => MemoryImage(bytes),
    };
    final logicalWidth = width;
    final decodeWidth =
        cacheWidth ??
        (logicalWidth != null && logicalWidth.isFinite && logicalWidth > 0
            ? (logicalWidth * MediaQuery.devicePixelRatioOf(context)).ceil()
            : null);
    Widget errorBuilder(
      BuildContext context,
      Object error,
      StackTrace? stack,
    ) => SizedBox(width: width, height: height, child: placeholder);
    Widget frameBuilder(
      BuildContext context,
      Widget child,
      int? frame,
      bool synchronous,
    ) {
      if (synchronous || frame != null) return child;
      return SizedBox(
        width: width,
        height: height,
        child: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (image case AppNetworkImageSource(:final url)) {
      return AppNetworkImage(
        imageUrl: url,
        cacheWidth: decodeWidth,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        enableTapRetry: enableTapRetry,
        errorBuilder: errorBuilder,
        frameBuilder: frameBuilder,
      );
    }
    return Image(
      image: ResizeImage.resizeIfNeeded(decodeWidth, null, provider),
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: errorBuilder,
      frameBuilder: frameBuilder,
    );
  }
}
