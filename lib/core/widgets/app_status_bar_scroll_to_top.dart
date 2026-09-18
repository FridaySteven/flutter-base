import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

/// Handles iOS status-bar taps for the foreground page or modal's content.
///
/// Install once for the app's lifetime in MaterialApp.builder, including navigator
/// overlays. This owns flutter/status_bar instead of Flutter's default observer
/// broadcast: otherwise Scaffold can also scroll a hidden primary list. Removing
/// this host clears the channel; it does not restore Flutter's default handler.
///
/// Looking up mounted scrollables only when tapped covers local/implicit controllers
/// without replacing the controllers used for pagination, tabs, or sheets.
final class AppStatusBarScrollToTop extends StatefulWidget {
  const AppStatusBarScrollToTop({required this.child, super.key});

  final Widget child;

  @override
  State<AppStatusBarScrollToTop> createState() =>
      _AppStatusBarScrollToTopState();
}

/// Temporarily prevents a subtree from responding, for example during a tab
/// transition where a nested scroll coordinator cannot identify one active tab.
final class AppScrollToTopBoundary extends InheritedWidget {
  const AppScrollToTopBoundary({
    required this.canScroll,
    required super.child,
    super.key,
  });

  final bool Function() canScroll;

  @override
  bool updateShouldNotify(AppScrollToTopBoundary oldWidget) => false;
}

final class _AppStatusBarScrollToTopState
    extends State<AppStatusBarScrollToTop> {
  static _AppStatusBarScrollToTopState? _channelOwner;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _channelOwner = this;
    SystemChannels.statusBar.setMethodCallHandler(_handleStatusBarAction);
  }

  @override
  void dispose() {
    if (identical(_channelOwner, this)) {
      _channelOwner = null;
      SystemChannels.statusBar.setMethodCallHandler(null);
    }
    super.dispose();
  }

  Future<void> _handleStatusBarAction(MethodCall call) async {
    if (call.method != 'handleScrollToTop') {
      throw MissingPluginException(
        'Unsupported status-bar action: ${call.method}',
      );
    }
    _scrollToTop();
  }

  void _scrollToTop() {
    if (!mounted || Theme.of(context).platform != TargetPlatform.iOS) return;
    final request = ++_request;

    final targets = <ScrollableState, _ScrollTarget>{};
    void visit(Element element) {
      final widget = element.widget;
      if (widget is EditableText ||
          (widget is PageView && widget.scrollDirection == Axis.vertical) ||
          (widget is Offstage && widget.offstage) ||
          (widget is AppScrollToTopBoundary && !widget.canScroll())) {
        return;
      }
      if (widget is TabBarView) {
        final controller =
            widget.controller ?? DefaultTabController.maybeOf(element);
        if (controller != null &&
            (controller.indexIsChanging ||
                controller.offset.abs() > precisionErrorTolerance)) {
          return;
        }
      }
      if (element is StatefulElement && element.state is ScrollableState) {
        final scrollable = element.state as ScrollableState;
        final position = scrollable.position;
        if (axisDirectionToAxis(scrollable.axisDirection) == Axis.vertical &&
            scrollable.widget.controller is! PageController &&
            position.physics.allowUserScrolling &&
            position.hasContentDimensions &&
            position.minScrollExtent.isFinite &&
            position.maxScrollExtent.isFinite &&
            (ModalRoute.of(element)?.isCurrent ?? true)) {
          final renderObject = element.findRenderObject();
          if (renderObject is RenderBox &&
              renderObject.attached &&
              renderObject.hasSize &&
              _isVisible(renderObject)) {
            targets[scrollable] = _ScrollTarget(scrollable);
          }
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    if (targets.isEmpty) return;

    // Later overlay/Stack children paint above earlier ones. Hit testing rejects
    // offstage tabs and covered content, even when they share the same route.
    var target = targets.values.last;
    var needsScroll = _isAwayFromTop(target.scrollable);
    target.scrollable.context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final outer = targets[element.state];
        if (outer != null) {
          target = outer;
          needsScroll |= _isAwayFromTop(outer.scrollable);
        }
      }
      return true;
    });

    // A nested view's outer position coordinates its header and active body.
    // Animating all positions of its shared controller would also move hidden
    // tabs. Always animate just the selected position.
    final scrollable = target.scrollable;
    final position = scrollable.position;
    if (!needsScroll) return;

    // Smooth sheets keep coupled sheet momentum outside the content's scroll
    // activity. Cancel it before moving content, so the sheet stays open.
    if (scrollable.widget.controller is SheetScrollController &&
        position is ScrollPositionWithSingleContext) {
      position.goIdle();
    }
    unawaited(_animateToTop(scrollable, position, request));
  }

  bool _isAwayFromTop(ScrollableState scrollable) {
    final position = scrollable.position;
    final destination = scrollable.axisDirection == AxisDirection.up
        ? position.maxScrollExtent
        : position.minScrollExtent;
    return (position.pixels - destination).abs() >= 0.5;
  }

  Future<void> _animateToTop(
    ScrollableState scrollable,
    ScrollPosition position,
    int request,
  ) async {
    final reversed = scrollable.axisDirection == AxisDirection.up;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // A reversed lazy chat estimates the far end until older rows are laid out.
    // Correct that estimate without requesting data or chasing it indefinitely.
    for (var attempt = 0; attempt < 12; attempt++) {
      if (!mounted ||
          request != _request ||
          !scrollable.mounted ||
          !identical(scrollable.position, position)) {
        return;
      }
      final destination = reversed
          ? position.maxScrollExtent
          : position.minScrollExtent;
      if (!destination.isFinite ||
          (attempt > 0 && (position.pixels - destination).abs() < 0.5)) {
        return;
      }
      await position.animateTo(
        destination,
        duration: reduceMotion
            ? const Duration(milliseconds: 1)
            : Duration(milliseconds: attempt == 0 ? 400 : 120),
        curve: Curves.easeOutCubic,
      );
      if (!reversed) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted ||
          request != _request ||
          !scrollable.mounted ||
          !identical(scrollable.position, position)) {
        return;
      }
      // A new message may interrupt the animation and return to the bottom.
      // Continue only at our destination or beyond an end that shrank as the
      // final rows were laid out. The next pass corrects either size estimate.
      final reachedDestination = (position.pixels - destination).abs() <= 1;
      final reachedRevisedEnd =
          destination > position.maxScrollExtent &&
          position.pixels >= position.maxScrollExtent - 1;
      if (!reachedDestination && !reachedRevisedEnd) return;
    }
  }

  bool _isVisible(RenderBox box) {
    final view = View.of(context);
    final screen = Offset.zero & (view.physicalSize / view.devicePixelRatio);
    final bounds = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    ).intersect(screen);
    if (bounds.isEmpty || !bounds.isFinite) return false;
    // Sample within the viewport rather than only at the screen's center:
    // compact sheets and suggestion overlays may occupy a small corner.
    for (final x in const [0.5, 0.1, 0.9]) {
      for (final y in const [0.5, 0.1, 0.9]) {
        if (_hitContains(
          box,
          Offset(
            bounds.left + bounds.width * x,
            bounds.top + bounds.height * y,
          ),
        )) {
          return true;
        }
      }
    }
    return false;
  }

  bool _hitContains(RenderObject object, Offset point) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      point,
      View.of(context).viewId,
    );
    return result.path.any((entry) {
      final target = entry.target;
      if (target is! RenderObject) return false;
      RenderObject? ancestor = target;
      while (ancestor != null) {
        if (identical(ancestor, object)) return true;
        ancestor = ancestor.parent;
      }
      return false;
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _request++,
    onPointerSignal: (_) => _request++,
    onPointerPanZoomStart: (_) => _request++,
    child: widget.child,
  );
}

final class _ScrollTarget {
  const _ScrollTarget(this.scrollable);

  final ScrollableState scrollable;
}
