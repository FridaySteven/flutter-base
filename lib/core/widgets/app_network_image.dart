import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../connectivity/internet_cubit.dart';
import '../connectivity/internet_recovery_listener.dart';

/// Retries failed network images while keeping their fallback visible.
///
/// Uses Flutter's image cache and the app's verified internet recovery events.
final class AppNetworkImage extends StatefulWidget {
  const AppNetworkImage({
    required this.imageUrl,
    this.cacheWidth,
    this.cacheHeight,
    this.width,
    this.height,
    this.fit,
    this.semanticLabel,
    this.filterQuality = FilterQuality.medium,
    this.gaplessPlayback = false,
    this.enableTapRetry = false,
    this.errorBuilder,
    this.frameBuilder,
    this.loadingBuilder,
    super.key,
  });

  final String imageUrl;
  final int? cacheWidth;
  final int? cacheHeight;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final String? semanticLabel;
  final FilterQuality filterQuality;
  final bool gaplessPlayback;

  /// Whether tapping the failure fallback retries the image.
  ///
  /// Defaults to false so ancestors can handle taps. Automatic and
  /// connection-recovery retries remain enabled.
  final bool enableTapRetry;
  final ImageErrorWidgetBuilder? errorBuilder;
  final ImageFrameBuilder? frameBuilder;
  final ImageLoadingBuilder? loadingBuilder;

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

final class _AppNetworkImageState extends State<AppNetworkImage> {
  static const _retryDelays = [Duration(seconds: 1), Duration(seconds: 2)];

  Timer? _retryTimer;
  int _automaticRetries = 0;
  int _attempt = 0;
  int _generation = 0;
  bool _retrying = false;
  bool _hasFailed = false;
  bool _hasLoaded = false;
  bool _hasStreamError = false;
  bool _recoveredWhileLoading = false;
  (Object, StackTrace?)? _lastFailure;
  ui.Image? _retainedPixels;
  double _retainedScale = 1;
  int _retainedFrame = 0;
  bool _retainedSynchronous = false;
  bool _retainedInvertColors = false;

  ImageProvider<Object> get _provider => ResizeImage.resizeIfNeeded(
    widget.cacheWidth,
    widget.cacheHeight,
    NetworkImage(widget.imageUrl),
  );

  @override
  void didUpdateWidget(AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl ||
        widget.cacheWidth != oldWidget.cacheWidth ||
        widget.cacheHeight != oldWidget.cacheHeight) {
      _retryTimer?.cancel();
      _retryTimer = null;
      _automaticRetries = 0;
      _retrying = false;
      _hasFailed = false;
      _hasLoaded = false;
      _recoveredWhileLoading = false;
      if (_lastFailure != null || _hasStreamError) {
        // Image can retain its old exception while a new source loads.
        // This also applies when a late error kept the previous pixels visible.
        _attempt++;
      }
      _lastFailure = null;
      _hasStreamError = false;
      _releaseRetainedPixels();
      _generation++;
    }
  }

  @override
  void dispose() {
    _generation++;
    _retryTimer?.cancel();
    _releaseRetainedPixels();
    super.dispose();
  }

  void _loaded() {
    if (_retrying) {
      // A late success cancels a retry still waiting for cache eviction.
      _generation++;
      _retrying = false;
    }
    _hasFailed = false;
    _hasLoaded = true;
    _lastFailure = null;
    _recoveredWhileLoading = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _automaticRetries = 0;
  }

  Future<void> _retry({bool resetRetryBudget = false}) async {
    if (!mounted || _retrying || _hasLoaded || !_hasFailed) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    _retrying = true;
    _hasFailed = false;
    if (resetRetryBudget) {
      _automaticRetries = 0;
    } else {
      _automaticRetries++;
    }
    final generation = _generation;
    try {
      // Evict just this decoded-size entry, preserving unrelated images.
      await _provider.evict();
    } on Object {
      // Cache cleanup must not prevent a bounded fresh request.
    }
    if (!mounted || generation != _generation) return;
    setState(() {
      _retrying = false;
      // The same URL otherwise leaves Image listening to its failed stream.
      _attempt++;
    });
  }

  Widget _buildError(BuildContext context, Object error, StackTrace? stack) {
    _hasStreamError = true;
    if (_retainedPixels != null) {
      // Keep the last decoded frame if its stream reports a later error.
      return _decorateFrame(
        context,
        _retainedImage(),
        _retainedFrame,
        _retainedSynchronous,
      );
    }
    _hasFailed = true;
    _hasLoaded = false;
    _lastFailure = (error, stack);
    if (_recoveredWhileLoading) {
      // A request started offline may report its failure after recovery.
      _recoveredWhileLoading = false;
      _automaticRetries = 0;
    }
    if (_retryTimer == null &&
        !_retrying &&
        _automaticRetries < _retryDelays.length) {
      _retryTimer = Timer(_retryDelays[_automaticRetries], () {
        unawaited(_retry());
      });
    }
    return _buildFallback(context, error, stack);
  }

  Widget _buildFallback(BuildContext context, Object error, StackTrace? stack) {
    final fallback =
        widget.errorBuilder?.call(context, error, stack) ??
        const Icon(Icons.broken_image_outlined);
    if (!widget.enableTapRetry) return fallback;
    return Semantics(
      button: true,
      label:
          Localizations.of<AppLocalizations>(
            context,
            AppLocalizations,
          )?.mediaRetryImage ??
          'Retry image',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(_retry(resetRetryBudget: true)),
        child: fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = Image(
      image: _provider,
      excludeFromSemantics: true,
      key: ValueKey(_attempt),
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      filterQuality: widget.filterQuality,
      gaplessPlayback: widget.gaplessPlayback,
      loadingBuilder: widget.loadingBuilder == null ? null : _buildLoading,
      errorBuilder: _buildError,
      frameBuilder: _buildFrame,
    );
    // Reuse the shared connection monitor instead of probing for each image.
    if (context.read<InternetCubit?>() == null) return image;
    return InternetRecoveryListener(
      onRecovered: () {
        if (_hasFailed) {
          unawaited(_retry(resetRetryBudget: true));
        } else if (!_hasLoaded) {
          // Let an in-flight request finish; retry only if it still fails.
          _recoveredWhileLoading = true;
        }
      },
      child: image,
    );
  }

  Widget _buildFrame(
    BuildContext context,
    Widget child,
    int? frame,
    bool synchronous,
  ) {
    if (_lastFailure case final failure? when frame == null) {
      // A retry keeps the fallback visible until an image has decoded.
      return _buildFallback(context, failure.$1, failure.$2);
    }
    if (frame != null && child is RawImage && child.image != null) {
      final pixels = child.image!;
      if (frame != _retainedFrame ||
          _retainedPixels == null ||
          !_retainedPixels!.isCloneOf(pixels)) {
        // Only a decoded frame clears a stream error, not its retained pixels
        // or a loading event that rebuilds the previous frame.
        _hasStreamError = false;
      }
      _loaded();
      if (_retainedPixels == null || !_retainedPixels!.isCloneOf(pixels)) {
        _releaseRetainedPixels();
        // Retain a handle; Image may dispose its handle before a later error.
        _retainedPixels = pixels.clone();
      }
      _retainedScale = child.scale;
      _retainedFrame = frame;
      _retainedSynchronous = synchronous;
      _retainedInvertColors = child.invertColors;
      child = _retainedImage();
    }
    return _decorateFrame(context, child, frame, synchronous);
  }

  Widget _buildLoading(
    BuildContext context,
    Widget child,
    ImageChunkEvent? progress,
  ) {
    if (_lastFailure != null) return child;
    return widget.loadingBuilder!(context, child, progress);
  }

  RawImage _retainedImage() => RawImage(
    image: _retainedPixels,
    width: widget.width,
    height: widget.height,
    scale: _retainedScale,
    fit: widget.fit,
    filterQuality: widget.filterQuality,
    invertColors: _retainedInvertColors,
  );

  Widget _decorateFrame(
    BuildContext context,
    Widget child,
    int? frame,
    bool synchronous,
  ) {
    child = Semantics(image: true, label: widget.semanticLabel, child: child);
    return widget.frameBuilder?.call(context, child, frame, synchronous) ??
        child;
  }

  void _releaseRetainedPixels() {
    final pixels = _retainedPixels;
    _retainedPixels = null;
    if (pixels != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => pixels.dispose());
    }
  }
}
