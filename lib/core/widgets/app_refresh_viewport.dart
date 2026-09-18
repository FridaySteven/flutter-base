import 'dart:async';

import 'package:flutter/material.dart';

/// Builds a pull-only overlay with progress from zero to the release threshold.
typedef AppPullRefreshIndicatorBuilder =
    Widget Function(BuildContext context, double progress);

/// Reveals a refresh header by moving an existing scrollable down.
///
/// Use this for paged or nested layouts that must keep their own viewport size
/// and clamping scroll physics. The child must accept vertical drags, including
/// when empty (for example with [AlwaysScrollableScrollPhysics]). Only a user
/// drag that begins at the leading edge can refresh. The child's physics still
/// decide which gestures can scroll, so disabled scrolling stays disabled.
/// Releasing with at least [refreshTriggerPullDistance] of visible header starts
/// a refresh; shorter pulls close the header without invoking the callback.
///
/// [onRefresh] should return the complete refresh operation. Callers that also
/// track external work can supply a callback that joins that existing work.
final class AppRefreshViewport extends StatefulWidget {
  const AppRefreshViewport({
    required this.child,
    required this.onRefresh,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.refreshTriggerPullDistance = 100,
    this.refreshIndicatorExtent = 60,
    this.isRefreshing = false,
    this.showExternalRefreshIndicator = false,
    this.showRefreshIndicator = true,
    this.pullIndicatorBuilder,
    super.key,
  }) : assert(
         refreshTriggerPullDistance > 0 &&
             refreshTriggerPullDistance < double.infinity,
       ),
       assert(
         refreshIndicatorExtent > 0 &&
             refreshIndicatorExtent <= refreshTriggerPullDistance,
       );

  final Widget child;
  final Future<void> Function() onRefresh;
  final ScrollNotificationPredicate notificationPredicate;
  final double refreshTriggerPullDistance;
  final double refreshIndicatorExtent;
  final bool isRefreshing;
  final bool showExternalRefreshIndicator;

  /// Shows the refresh header during a pull or externally started refresh.
  ///
  /// When false, pulling still moves the content, but releasing returns it to
  /// its normal position while [onRefresh] runs.
  final bool showRefreshIndicator;

  /// Optional feedback painted over the viewport only while the user pulls.
  ///
  /// The builder receives progress clamped to 0–1, with 1 meaning release will
  /// refresh. It replaces the default indicator during the drag, independently
  /// of [showRefreshIndicator], so loading can be shown elsewhere after release.
  /// The overlay fills the viewport, ignores pointer events, and reserves no
  /// layout space. Use alignment and padding to place it around fixed headers.
  /// It fades and slides in/out, with outgoing semantics removed immediately.
  final AppPullRefreshIndicatorBuilder? pullIndicatorBuilder;

  @override
  State<AppRefreshViewport> createState() => _AppRefreshViewportState();
}

final class _AppRefreshViewportState extends State<AppRefreshViewport>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _pullResistance = 0.65;
  late final AnimationController _extent;
  bool _trackingDrag = false;
  bool _refreshingFromPull = false;

  bool get _reduceMotion =>
      MediaQuery.disableAnimationsOf(context) ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;

  bool get _isRefreshing => _refreshingFromPull || widget.isRefreshing;
  bool get _showExternal =>
      widget.showRefreshIndicator &&
      widget.isRefreshing &&
      widget.showExternalRefreshIndicator;
  bool get _showBusy =>
      widget.showRefreshIndicator && (_refreshingFromPull || _showExternal);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _extent = AnimationController.unbounded(
      vsync: this,
      value: _showExternal ? widget.refreshIndicatorExtent : 0,
    );
  }

  @override
  void didChangeAccessibilityFeatures() {
    setState(() {});
    if (!_trackingDrag) _settleHeader();
  }

  @override
  void didUpdateWidget(covariant AppRefreshViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasShowingExternal =
        oldWidget.showRefreshIndicator &&
        oldWidget.isRefreshing &&
        oldWidget.showExternalRefreshIndicator;
    if (wasShowingExternal != _showExternal ||
        oldWidget.showRefreshIndicator != widget.showRefreshIndicator ||
        (!oldWidget.isRefreshing && widget.isRefreshing)) {
      _trackingDrag = false;
      _settleHeader();
    } else if (_showBusy &&
        oldWidget.refreshIndicatorExtent != widget.refreshIndicatorExtent) {
      _settleHeader();
    }
  }

  void _settleHeader() {
    _extent.animateTo(
      _showBusy ? widget.refreshIndicatorExtent : 0,
      duration: _reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (!widget.notificationPredicate(notification) ||
        notification.metrics.axisDirection != AxisDirection.down) {
      return false;
    }

    if (notification is ScrollStartNotification) {
      _trackingDrag =
          notification.dragDetails != null &&
          notification.metrics.extentBefore == 0 &&
          !_isRefreshing &&
          _extent.value < 1;
      if (_trackingDrag) _extent.stop();
    } else if (_trackingDrag) {
      if (notification is OverscrollNotification &&
          notification.dragDetails != null) {
        if (notification.metrics.extentBefore > 0) {
          _cancelDrag();
        } else {
          _extent.value =
              (_extent.value - notification.overscroll * _pullResistance).clamp(
                0,
                widget.refreshTriggerPullDistance * 1.5,
              );
        }
      } else if (notification is ScrollUpdateNotification) {
        if (notification.dragDetails == null) {
          _finishDrag();
        } else if (notification.metrics.extentBefore > 0) {
          _cancelDrag();
        }
      } else if (notification is ScrollEndNotification) {
        _finishDrag();
      }
    }
    // Other scroll observers still need these notifications.
    return false;
  }

  void _cancelDrag() {
    _trackingDrag = false;
    _settleHeader();
  }

  void _finishDrag() {
    if (!_trackingDrag) return;
    _trackingDrag = false;
    if (!_isRefreshing && _extent.value >= widget.refreshTriggerPullDistance) {
      setState(() => _refreshingFromPull = true);
      _settleHeader();
      unawaited(_runRefresh());
    } else {
      _settleHeader();
    }
  }

  Future<void> _runRefresh() async {
    try {
      await widget.onRefresh();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'app refresh control',
          context: ErrorDescription('while refreshing scrollable content'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _refreshingFromPull = false);
        _settleHeader();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _extent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _extent,
            child: widget.child,
            builder: (context, child) {
              final extent = _extent.value;
              final pullIndicatorBuilder = widget.pullIndicatorBuilder;
              final showPullOverlay =
                  pullIndicatorBuilder != null &&
                  _trackingDrag &&
                  !_isRefreshing &&
                  extent > 0;
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.showRefreshIndicator &&
                      !showPullOverlay &&
                      extent > 0)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: extent,
                      child: ClipRect(
                        child: OverflowBox(
                          minHeight: widget.refreshIndicatorExtent,
                          maxHeight: widget.refreshIndicatorExtent,
                          alignment: Alignment.bottomCenter,
                          child: Center(
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(
                                value: _showBusy
                                    ? null
                                    : (extent /
                                              widget.refreshTriggerPullDistance)
                                          .clamp(0.0, 1.0),
                                strokeWidth: 2.5,
                                semanticsLabel: MaterialLocalizations.of(
                                  context,
                                ).refreshIndicatorSemanticLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Translation changes painting and hit testing, not layout:
                  // every PageView page keeps the full viewport dimensions.
                  Transform.translate(offset: Offset(0, extent), child: child),
                  if (pullIndicatorBuilder != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          excluding: !showPullOverlay,
                          child: AnimatedSwitcher(
                            key: ValueKey(_reduceMotion),
                            duration: _reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            reverseDuration: _reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 160),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            layoutBuilder: (currentChild, previousChildren) =>
                                Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                ),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, -0.015),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: showPullOverlay
                                ? KeyedSubtree(
                                    key: const ValueKey('pull-indicator'),
                                    child: pullIndicatorBuilder(
                                      context,
                                      (extent /
                                              widget.refreshTriggerPullDistance)
                                          .clamp(0.0, 1.0),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
