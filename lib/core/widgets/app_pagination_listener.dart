import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';

/// Calls [onLoadMore] once for each user interaction toward the trailing edge.
///
/// A leading-edge pull owns the whole interaction so its rebound cannot be
/// mistaken for pagination. Positive trailing overscroll is accepted, which
/// keeps pagination reachable when the content is shorter than the viewport.
final class AppPaginationListener extends StatefulWidget {
  const AppPaginationListener({
    required this.onLoadMore,
    required this.canLoadMore,
    required this.extentAfterThreshold,
    required this.child,
    this.axis = Axis.vertical,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.pointerSignalIdleTimeout = const Duration(milliseconds: 250),
    super.key,
  }) : assert(
         extentAfterThreshold >= 0 && extentAfterThreshold < double.infinity,
         'extentAfterThreshold must be finite and non-negative.',
       ),
       assert(
         pointerSignalIdleTimeout > Duration.zero,
         'pointerSignalIdleTimeout must be positive.',
       );

  final VoidCallback onLoadMore;
  final bool canLoadMore;
  final double extentAfterThreshold;
  final Axis axis;
  final ScrollNotificationPredicate notificationPredicate;
  final Duration pointerSignalIdleTimeout;
  final Widget child;

  @override
  State<AppPaginationListener> createState() => _AppPaginationListenerState();
}

final class _AppPaginationListenerState extends State<AppPaginationListener> {
  bool _userInteractionActive = false;
  bool _isScrollingTowardEnd = false;
  bool _hasLeadingEdgeOverscroll = false;
  bool _handledPaginationIntent = false;
  bool _scrollInteractionAwaitingIdle = false;
  bool _programmaticScrollTookOver = false;
  ScrollMetrics? _latestMetrics;
  Timer? _pointerSignalIdleTimer;
  bool _pointerSignalInteractionActive = false;
  bool _pointerSignalPaginationHandled = false;
  int? _pointerSignalDevice;
  Set<LogicalKeyboardKey> _pointerAxisModifiers = const {};

  @override
  void didUpdateWidget(covariant AppPaginationListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.axis != widget.axis) {
      _latestMetrics = null;
      _endPointerSignalInteraction(resetScrollInteraction: true);
    } else if (oldWidget.pointerSignalIdleTimeout !=
            widget.pointerSignalIdleTimeout &&
        _pointerSignalInteractionActive) {
      _restartPointerSignalIdleTimer();
    }
  }

  @override
  void dispose() {
    _pointerSignalIdleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetricsChanged,
        child: Listener(
          onPointerDown: (_) => _prepareForDirectPointerGesture(),
          onPointerPanZoomStart: (_) =>
              _endPointerSignalInteraction(resetScrollInteraction: true),
          onPointerSignal: _onPointerSignal,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onNotification,
            child: widget.child,
          ),
        ),
      );

  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.metrics.axis == widget.axis &&
        widget.notificationPredicate(notification.asScrollUpdate())) {
      _latestMetrics = notification.metrics;
      _pointerAxisModifiers = ScrollConfiguration.of(
        notification.context,
      ).pointerAxisModifiers;
    }
    return false;
  }

  bool _onNotification(ScrollNotification notification) {
    if (!widget.notificationPredicate(notification) ||
        notification.metrics.axis != widget.axis) {
      return false;
    }

    _latestMetrics = notification.metrics;
    final notificationContext = notification.context;
    if (notificationContext != null) {
      _pointerAxisModifiers = ScrollConfiguration.of(
        notificationContext,
      ).pointerAxisModifiers;
    }

    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.idle) {
        _scrollInteractionAwaitingIdle = false;
        // Flutter emits idle after every wheel packet. The raw-pointer timeout
        // keeps all packets in one physical wheel/trackpad interaction.
        // A nested-scroll position can also broadcast idle while a coordinated
        // inner position is still ballistic. Keep the reverse intent until the
        // notification's own scrollable has actually stopped, so the remaining
        // inner updates can still reach the pagination threshold.
        final sourcePosition = notificationContext == null
            ? null
            : Scrollable.maybeOf(
                notificationContext,
                axis: widget.axis,
              )?.position;
        if (!_pointerSignalInteractionActive &&
            sourcePosition?.isScrollingNotifier.value != true) {
          _resetInteraction();
        }
      } else {
        if (!_userInteractionActive || _programmaticScrollTookOver) {
          _beginInteraction();
        }
        _scrollInteractionAwaitingIdle = true;
        _isScrollingTowardEnd =
            notification.direction == ScrollDirection.reverse;
      }
    } else if (notification is ScrollStartNotification) {
      if (notification.dragDetails != null) {
        _endPointerSignalInteraction(resetScrollInteraction: true);
        _beginInteraction();
      } else if (_userInteractionActive &&
          _pointerSignalInteractionActive &&
          !_scrollInteractionAwaitingIdle) {
        // A genuine wheel packet reports non-idle direction before its
        // null-drag start. A start while the retained group is idle is jumpTo.
        _programmaticScrollTookOver = true;
      }
    } else if (notification is ScrollUpdateNotification) {
      if (!_userInteractionActive ||
          _isProgrammaticContinuation(notification)) {
        return false;
      }
      final metrics = notification.metrics;
      if (metrics.pixels < metrics.minScrollExtent) {
        _hasLeadingEdgeOverscroll = true;
        _isScrollingTowardEnd = false;
      } else if (!_hasLeadingEdgeOverscroll &&
          _isScrollingTowardEnd &&
          metrics.extentAfter <= widget.extentAfterThreshold) {
        _handlePaginationIntent();
      }
    } else if (notification is OverscrollNotification) {
      if (!_userInteractionActive ||
          _isProgrammaticContinuation(notification)) {
        return false;
      }
      final metrics = notification.metrics;
      if (notification.overscroll < 0) {
        _hasLeadingEdgeOverscroll = true;
        _isScrollingTowardEnd = false;
      } else if (!_hasLeadingEdgeOverscroll &&
          _isScrollingTowardEnd &&
          metrics.extentAfter == 0 &&
          notification.overscroll > 0) {
        _handlePaginationIntent();
      }
    } else if (notification is ScrollEndNotification &&
        !_pointerSignalInteractionActive) {
      final metrics = notification.metrics;
      if (_userInteractionActive &&
          _isScrollingTowardEnd &&
          !_hasLeadingEdgeOverscroll &&
          !_programmaticScrollTookOver &&
          metrics.pixels >= metrics.minScrollExtent &&
          metrics.extentAfter <= widget.extentAfterThreshold) {
        _handlePaginationIntent();
      }
      if (!_scrollInteractionAwaitingIdle) _resetInteraction();
    }

    return false;
  }

  bool _isProgrammaticContinuation(ScrollNotification notification) {
    if (_programmaticScrollTookOver) return true;
    final notificationContext = notification.context;
    if (notificationContext == null) return false;
    final position = Scrollable.maybeOf(
      notificationContext,
      axis: widget.axis,
    )?.position;
    if (position == null) return false;

    // ScrollNotification does not expose whether a null-drag update is user
    // ballistic or animateTo. Preserve the former and reject a driven takeover.
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    if (position.activity is DrivenScrollActivity) {
      _programmaticScrollTookOver = true;
      return true;
    }
    return false;
  }

  void _onPointerSignal(PointerSignalEvent signal) {
    if (signal is PointerScrollInertiaCancelEvent) {
      _endPointerSignalInteraction(resetScrollInteraction: true);
      return;
    }
    if (signal is! PointerScrollEvent) return;

    final metrics = _latestMetrics;
    if (metrics == null || metrics.axis != widget.axis) return;

    final delta = _logicalPointerDelta(signal, metrics);
    if (delta == 0) return;

    _continuePointerSignalInteraction(signal.device);

    if (delta <= 0 ||
        _pointerSignalPaginationHandled ||
        metrics.extentAfter != 0) {
      return;
    }

    if (_handledPaginationIntent || _hasLeadingEdgeOverscroll) {
      _pointerSignalPaginationHandled = true;
      return;
    }

    if (!widget.canLoadMore) {
      // Do not let a rebuild unlock another cursor inside the same packet
      // group after a request or refresh finishes.
      _pointerSignalPaginationHandled = true;
      return;
    }

    // A descendant Scrollable registers first when it can move. This fallback
    // wins only at an unconsumed trailing edge, including underfilled lists.
    GestureBinding.instance.pointerSignalResolver.register(
      signal,
      _handleResolvedTrailingPointerSignal,
    );
  }

  double _logicalPointerDelta(PointerScrollEvent event, ScrollMetrics metrics) {
    final flipAxes =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.logicalKeysPressed.any(
          _pointerAxisModifiers.contains,
        );
    final eventAxis = flipAxes ? flipAxis(widget.axis) : widget.axis;
    final physicalDelta = switch (eventAxis) {
      Axis.horizontal => event.scrollDelta.dx,
      Axis.vertical => event.scrollDelta.dy,
    };
    return axisDirectionIsReversed(metrics.axisDirection)
        ? -physicalDelta
        : physicalDelta;
  }

  void _handleResolvedTrailingPointerSignal(PointerSignalEvent signal) {
    // Resolution selected this helper over every ancestor Scrollable, so this
    // exact-edge packet must not fall through to an unrelated platform action.
    signal.respond(allowPlatformDefault: false);
    if (!_userInteractionActive || _programmaticScrollTookOver) {
      _beginInteraction();
    }
    _handlePaginationIntent();
  }

  void _continuePointerSignalInteraction(int device) {
    if (_pointerSignalInteractionActive && _pointerSignalDevice != device) {
      _endPointerSignalInteraction(resetScrollInteraction: true);
    }
    if (!_pointerSignalInteractionActive) {
      _pointerSignalInteractionActive = true;
      _pointerSignalPaginationHandled = false;
      _pointerSignalDevice = device;
    }

    _restartPointerSignalIdleTimer();
  }

  void _restartPointerSignalIdleTimer() {
    _pointerSignalIdleTimer?.cancel();
    _pointerSignalIdleTimer = Timer(
      widget.pointerSignalIdleTimeout,
      _endPointerSignalInteraction,
    );
  }

  void _prepareForDirectPointerGesture() {
    if (_pointerSignalInteractionActive) {
      _endPointerSignalInteraction(resetScrollInteraction: true);
    }
  }

  void _endPointerSignalInteraction({bool resetScrollInteraction = false}) {
    _pointerSignalIdleTimer?.cancel();
    _pointerSignalIdleTimer = null;
    final hadPointerSignalInteraction = _pointerSignalInteractionActive;
    _pointerSignalInteractionActive = false;
    _pointerSignalPaginationHandled = false;
    _pointerSignalDevice = null;
    if (resetScrollInteraction ||
        (hadPointerSignalInteraction && !_scrollInteractionAwaitingIdle)) {
      _resetInteraction();
    }
  }

  void _handlePaginationIntent() {
    if (_handledPaginationIntent) return;
    _handledPaginationIntent = true;
    if (_pointerSignalInteractionActive) {
      if (_pointerSignalPaginationHandled) return;
      _pointerSignalPaginationHandled = true;
    }
    if (widget.canLoadMore) widget.onLoadMore();
  }

  void _beginInteraction() {
    _userInteractionActive = true;
    _isScrollingTowardEnd = false;
    _hasLeadingEdgeOverscroll = false;
    _handledPaginationIntent = false;
    _scrollInteractionAwaitingIdle = false;
    _programmaticScrollTookOver = false;
  }

  void _resetInteraction() {
    _userInteractionActive = false;
    _isScrollingTowardEnd = false;
    _hasLeadingEdgeOverscroll = false;
    _handledPaginationIntent = false;
    _scrollInteractionAwaitingIdle = false;
    _programmaticScrollTookOver = false;
  }
}
