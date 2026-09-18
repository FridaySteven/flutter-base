import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/router/swipe_back_gesture_region.dart';
import '../media/app_image_source.dart';
import 'app_image.dart';

Future<void> showAppImageViewer({
  required BuildContext context,
  required List<AppImageSource> sources,
  int initialIndex = 0,
}) async {
  if (sources.isEmpty) return;
  assert(initialIndex >= 0 && initialIndex < sources.length);
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final locale = Localizations.localeOf(context);
  final media = MediaQuery.of(context);
  await navigator.push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (routeContext) => themes.wrap(
        Localizations.override(
          context: routeContext,
          locale: locale,
          child: MediaQuery(
            data: MediaQuery.of(routeContext).copyWith(
              textScaler: media.textScaler,
              disableAnimations: media.disableAnimations,
            ),
            child: AppImageViewer(
              sources: List.unmodifiable(sources),
              initialIndex: initialIndex,
            ),
          ),
        ),
      ),
    ),
  );
}

final class AppImageViewer extends StatefulWidget {
  const AppImageViewer({
    required this.sources,
    this.initialIndex = 0,
    super.key,
  }) : assert(sources.length > 0),
       assert(initialIndex >= 0 && initialIndex < sources.length);

  final List<AppImageSource> sources;
  final int initialIndex;

  @override
  State<AppImageViewer> createState() => _AppImageViewerState();
}

final class _AppImageViewerState extends State<AppImageViewer> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  bool _zoomed = false;

  void _changePage(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(index);
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
        ),
        title: Text(l10n.mediaImagePosition(_index + 1, widget.sources.length)),
      ),
      body: SwipeBackGestureRegion(
        enabled: false,
        child: SafeArea(
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.sources.length,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                onPageChanged: (index) => setState(() {
                  _index = index;
                  _zoomed = false;
                }),
                itemBuilder: (_, index) => _ZoomableImage(
                  key: ValueKey(index),
                  source: widget.sources[index],
                  active: index == _index,
                  onZoomChanged: (zoomed) {
                    if (mounted && index == _index && zoomed != _zoomed) {
                      setState(() => _zoomed = zoomed);
                    }
                  },
                ),
              ),
              if (widget.sources.length > 1)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton.filledTonal(
                        onPressed: _index == 0
                            ? null
                            : () => _changePage(_index - 1),
                        tooltip: l10n.mediaPreviousImage,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton.filledTonal(
                        onPressed: _index == widget.sources.length - 1
                            ? null
                            : () => _changePage(_index + 1),
                        tooltip: l10n.mediaNextImage,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({
    required this.source,
    required this.active,
    required this.onZoomChanged,
    super.key,
  });
  final AppImageSource source;
  final bool active;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

final class _ZoomableImageState extends State<_ZoomableImage> {
  final TransformationController _transformation = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transformation.addListener(_onTransform);
  }

  void _onTransform() {
    final zoomed = _transformation.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
    widget.onZoomChanged(zoomed);
  }

  @override
  void didUpdateWidget(covariant _ZoomableImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active && oldWidget.active) {
      _transformation.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _transformation.removeListener(_onTransform);
    _transformation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GestureDetector(
      onDoubleTap: () => _transformation.value = Matrix4.identity(),
      child: InteractiveViewer(
        transformationController: _transformation,
        panEnabled: _zoomed,
        minScale: 1,
        maxScale: 5,
        child: SizedBox.expand(
          child: AppImage(
            source: widget.source,
            fit: BoxFit.contain,
            cacheWidth:
                (constraints.maxWidth *
                        MediaQuery.devicePixelRatioOf(context) *
                        2)
                    .ceil(),
          ),
        ),
      ),
    ),
  );
}
