import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart' show AutoRoutePage;
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'swipe_back_gesture_region.dart';
import 'swipe_back_settings.dart';

export 'swipe_back_gesture_region.dart' show SwipeBackGestureRegion;

/// Cupertino page transitions with a finger-driven dismissal across the page.
///
/// Ordinary pages dismiss toward the leading edge's opposite side; fullscreen
/// dialogs dismiss downward. The previous page stays still during a swipe.
/// Platform back and button-driven transitions retain their normal animation.
/// Popup routes, such as bottom sheets, are unaffected.
class SwipeBackPageTransitionsBuilder extends PageTransitionsBuilder {
  const SwipeBackPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _SwipeBackTransition<T>(
      route: route,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      axis: route.fullscreenDialog ? Axis.vertical : Axis.horizontal,
      child: child,
    );
  }

  /// Used by custom routes that enter from the bottom.
  static Widget slideFromBottom(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final route = ModalRoute.of(context);
    if (route is! PageRoute) return child;
    return _SwipeBackTransition(
      route: route,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      axis: Axis.vertical,
      plainBottomTransition: true,
      child: child,
    );
  }
}

class _SwipeBackTransition<T> extends StatefulWidget {
  const _SwipeBackTransition({
    required this.route,
    required this.animation,
    required this.secondaryAnimation,
    required this.axis,
    required this.child,
    this.plainBottomTransition = false,
  });

  final PageRoute<T> route;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Axis axis;
  final Widget child;
  final bool plainBottomTransition;

  @override
  State<_SwipeBackTransition<T>> createState() =>
      _SwipeBackTransitionState<T>();
}

class _SwipeBackTransitionState<T> extends State<_SwipeBackTransition<T>>
    with SingleTickerProviderStateMixin {
  late final DragGestureRecognizer _recognizer;
  late final AnimationController _positionSettlement = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_positionSettlementChanged);
  final _dragPosition = ValueNotifier(Offset.zero);
  late CurvedAnimation _bottomPrimaryCurve;
  late CurvedAnimation _bottomSecondaryCurve;
  final _activePointers = <int>{};
  AnimationController? _controller;
  NavigatorState? _gestureNavigator;
  int? _pointer;
  Offset _pointerOrigin = Offset.zero;
  Offset _latestPointerPosition = Offset.zero;
  Offset _touchAnchor = Offset.zero;
  Offset _releasePosition = Offset.zero;
  Offset _settlePosition = Offset.zero;
  double _releaseEffect = 0;
  double _settleEffect = 0;
  double _settleTarget = 1;
  bool _claimDismissGesture = false;
  bool _claimEdgeDrag = false;
  bool _ownsGesture = false;
  bool _dragging = false;
  SwipeBackStyle _style = SwipeBackStyle.standard;
  SwipeBackStyle? _gestureStyle;
  double _extent = 1;
  double _distance = 0;

  bool get _vertical => widget.axis == Axis.vertical;
  double get _direction =>
      !_vertical && Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  void initState() {
    super.initState();
    _createBottomCurves();
    _recognizer = _vertical
        ? _SwipeBackVerticalDragGestureRecognizer(debugOwner: this)
        : _SwipeBackHorizontalDragGestureRecognizer(debugOwner: this);
    _recognizer
      ..dragStartBehavior = DragStartBehavior.down
      ..onlyAcceptDragOnThreshold = true
      ..onStart = _startDrag
      ..onUpdate = _updateDrag
      ..onEnd = _endDrag
      ..onCancel = _cancelDrag;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final style = SwipeBackSettings.of(context);
    if (_style == style) return;
    _style = style;
    // Restore an in-progress page before switching its visual style. The page
    // subtree stays mounted when the setting changes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cancelDrag();
      final pointer = _pointer;
      _pointer = null;
      if (pointer != null) _recognizer.rejectGesture(pointer);
    });
  }

  void _createBottomCurves() {
    _bottomPrimaryCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.linearToEaseOut,
      reverseCurve: Curves.linearToEaseOut.flipped,
    );
    _bottomSecondaryCurve = CurvedAnimation(
      parent: widget.secondaryAnimation,
      curve: Curves.linearToEaseOut,
      reverseCurve: Curves.easeInToLinear,
    );
  }

  @override
  void didUpdateWidget(covariant _SwipeBackTransition<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.secondaryAnimation != widget.secondaryAnimation) {
      _bottomPrimaryCurve.dispose();
      _bottomSecondaryCurve.dispose();
      _createBottomCurves();
    }
  }

  bool get _canLeave {
    final route = widget.route;
    return route.isCurrent &&
        !route.isFirst &&
        !route.willHandlePopInternally &&
        route.popDisposition == RoutePopDisposition.pop;
  }

  bool get _canStart {
    final route = widget.route;
    final platform = Theme.of(context).platform;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return false;
    }
    if (_vertical && _style == SwipeBackStyle.standard) return false;
    if (!_canLeave ||
        _ownsGesture ||
        route.navigator!.userGestureInProgress ||
        !widget.animation.isCompleted ||
        !widget.secondaryAnimation.isDismissed) {
      return false;
    }
    // Fullscreen dialogs intentionally disable Flutter's edge gesture, so their
    // downward gesture checks the same guards without that fullscreen veto.
    if (!_vertical) return route.popGestureEnabled;
    // Honor any remaining legacy back guards as well as PopScope above.
    // ignore: deprecated_member_use, invalid_use_of_protected_member
    if (route.hasScopedWillPopCallback) return false;
    final settings = route.settings;
    if (settings is AutoRoutePage) {
      final router = settings.routeData.router;
      return router.isTopMost ||
          !router.topMostRouter().canPop(
            ignoreParentRoutes: true,
            ignorePagelessRoutes: true,
          );
    }
    return true;
  }

  bool _allowedStartPosition(Offset position) {
    if (_style == SwipeBackStyle.interactive) return true;
    if (_vertical) return false;
    final padding = MediaQuery.paddingOf(context);
    final box = context.findRenderObject()! as RenderBox;
    final local = box.globalToLocal(position);
    return _direction == 1
        ? local.dx <= math.max(20, padding.left)
        : local.dx >= box.size.width - math.max(20, padding.right);
  }

  void _pointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    if (_activePointers.length > 1) {
      _cancelDrag();
      final pointer = _pointer;
      _pointer = null;
      if (pointer != null) _recognizer.rejectGesture(pointer);
      return;
    }
    if (!_canStart ||
        !_allowedStartPosition(event.position) ||
        (event.kind != PointerDeviceKind.touch &&
            event.kind != PointerDeviceKind.stylus)) {
      return;
    }
    final hit = _style == SwipeBackStyle.standard
        ? const SwipeBackHitTest(enabled: true)
        : inspectSwipeBackHitTest(context, event, widget.axis);
    if (!hit.enabled) return;
    _pointer = event.pointer;
    _pointerOrigin = event.position;
    _latestPointerPosition = event.position;
    _claimDismissGesture = hit.claimDismissGesture;
    _claimEdgeDrag = _style == SwipeBackStyle.standard;
    _recognizer.gestureSettings = MediaQuery.gestureSettingsOf(context);
    _recognizer.addPointer(event);
  }

  void _pointerMove(PointerMoveEvent event) {
    if (_pointer != event.pointer) return;
    _latestPointerPosition = event.position;
    if (_dragging && _gestureStyle == SwipeBackStyle.interactive) {
      _updatePosition(event.position);
      return;
    }
    if (_dragging || _ownsGesture) return;
    final delta = event.position - _pointerOrigin;
    final primary = (_vertical ? delta.dy : delta.dx) * _direction;
    final cross = _vertical ? delta.dx.abs() : delta.dy.abs();
    final slop = computeHitSlop(event.kind, _recognizer.gestureSettings);
    if (primary < -slop || (cross > slop && cross > primary.abs())) {
      // Reject before the recognizer processes this move, including when it
      // was the only arena member and provisionally won on pointer down.
      _recognizer.rejectGesture(event.pointer);
      _pointer = null;
      return;
    }
    if ((_claimDismissGesture || _claimEdgeDrag) &&
        primary > slop &&
        primary > cross * 1.2) {
      if (!_canStart) {
        _recognizer.rejectGesture(event.pointer);
        _pointer = null;
        return;
      }
      // Listener dispatch precedes recognizer move dispatch. At a scrollable's
      // starting boundary or opted-in media, claim the intended dismissal
      // before the child's recognizer; other gestures retain their priority.
      (_recognizer as _SwipeBackDragClaim).claim(event.pointer);
    }
  }

  void _pointerUp(PointerUpEvent event) {
    _activePointers.remove(event.pointer);
    if (_pointer == event.pointer) _pointer = null;
  }

  void _pointerCancel(PointerCancelEvent event) {
    _activePointers.remove(event.pointer);
    if (_pointer != event.pointer) return;
    _pointer = null;
    _cancelDrag();
  }

  void _startDrag(DragStartDetails details) {
    if (!_canStart || !_allowedStartPosition(_pointerOrigin)) return;
    final route = widget.route;
    // This is the route-owned controller used by Flutter's Cupertino gesture
    // too. Keeping one controller reveals the real previous route and avoids a
    // second exit animation when the drag commits. Confine protected access to
    // this transition adapter; screens never manipulate route animation state.
    // ignore: invalid_use_of_protected_member
    _controller = route.controller!;
    _extent = _vertical ? context.size!.height : context.size!.width;
    _distance = 0;
    _touchAnchor = (context.findRenderObject()! as RenderBox).globalToLocal(
      _pointerOrigin,
    );
    _dragPosition.value = Offset.zero;
    _dragging = true;
    _ownsGesture = true;
    _gestureStyle = _style;
    _gestureNavigator = route.navigator!;
    _controller!.addStatusListener(_animationStatusChanged);
    _controller!.addListener(_routeAnimationChanged);
    _gestureNavigator!.didStartUserGesture();
    setState(() {});
  }

  void _updateDrag(DragUpdateDetails details) {
    if (!_dragging || !_ownsGesture || !widget.route.isCurrent) return;
    if (_gestureStyle == SwipeBackStyle.interactive) {
      // The recognizer's initial synthetic update filters out cross-axis
      // movement. Raw pointer coordinates also preserve that first diagonal.
      _updatePosition(_latestPointerPosition);
      return;
    }
    _distance = (_distance + details.primaryDelta! * _direction).clamp(
      0.0,
      _extent,
    );
    _controller!.value = 1 - _distance / _extent;
  }

  void _updatePosition(Offset globalPosition) {
    if (!_dragging || !_ownsGesture || !widget.route.isCurrent) return;
    final displacement = globalPosition - _pointerOrigin;
    _dragPosition.value = displacement;
    _distance = ((_vertical ? displacement.dy : displacement.dx) * _direction)
        .clamp(0.0, _extent);
    // Navigation progress remains on the route's dismissal axis. The visual
    // offset also includes the other axis and movement back past the origin.
    // Keep the route in transition even when the axis displacement returns to
    // zero: completing it would mark its overlay opaque and hide the previous
    // page while the free visual offset still exposes it. Offset compensation
    // below keeps this tiny progress from moving the page away from the finger.
    _controller!.value = math.min(1 - _distance / _extent, 1 - 0.0001);
  }

  double _effectFor(Offset position) =>
      math.min(position.distance / _extent * 3, 1.0);

  Offset _routeOffset(double progress) => _vertical
      ? Offset(0, _extent * progress)
      : Offset(_direction * _extent * progress, 0);

  void _endDrag(DragEndDetails details) {
    if (!_dragging) return;
    final velocity = (details.primaryVelocity ?? 0) * _direction / _extent;
    final threshold = _gestureStyle == SwipeBackStyle.standard ? 0.5 : 0.30;
    final commit = velocity.abs() >= 1
        ? velocity > 0
        : _distance / _extent >= threshold;
    unawaited(_finishDrag(commit: commit));
  }

  void _cancelDrag() {
    if (_dragging) unawaited(_finishDrag(commit: false));
  }

  Future<void> _finishDrag({required bool commit}) async {
    if (!_ownsGesture || !_dragging) return;
    if (_gestureStyle == SwipeBackStyle.interactive) {
      _releasePosition = _dragPosition.value;
      _settlePosition = _releasePosition;
      _releaseEffect = _effectFor(_releasePosition);
      _settleEffect = _releaseEffect;
      _positionSettlement.value = 0;
    }
    _dragging = false;
    if (!widget.route.isCurrent) {
      _settle(widget.route.isActive ? 1 : 0);
      return;
    }
    if (!commit || !_canLeave || _style != _gestureStyle) {
      _settle(1);
      return;
    }
    // maybePop rechecks PopScope and page-based/nested navigation at release.
    await _gestureNavigator!.maybePop<T>();
    if (!mounted || !_ownsGesture) return;
    _settle(widget.route.isActive ? 1 : 0);
  }

  void _settle(double target) {
    final controller = _controller!;
    final interactive = _gestureStyle == SwipeBackStyle.interactive;
    _settleTarget = target;
    _settlePosition = _routeOffset(1 - target);
    _settleEffect = target == 1 ? 0 : 1;
    if (controller.value == target &&
        (!interactive ||
            (_releasePosition == _settlePosition &&
                _releaseEffect == _settleEffect))) {
      _stopGesture();
      return;
    }
    final remaining = math.max(
      (controller.value - target).abs(),
      interactive
          ? math.min((_releasePosition - _settlePosition).distance / _extent, 1)
          : 0.0,
    );
    final duration = Duration(milliseconds: (100 + 160 * remaining).round());
    if (interactive) {
      _positionSettlement
        ..duration = duration
        ..forward(from: 0);
    }
    if (controller.value == target) return;
    if (target == 0) {
      controller.animateBack(
        0,
        duration: duration,
        curve: Curves.fastEaseInToSlowEaseOut,
      );
    } else {
      controller.animateTo(
        1,
        duration: duration,
        curve: Curves.fastEaseInToSlowEaseOut,
      );
    }
  }

  void _animationStatusChanged(AnimationStatus status) {
    if ((!_dragging || !widget.route.isActive) &&
        (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed)) {
      _stopWhenSettled();
    }
  }

  void _routeAnimationChanged() {
    if (_dragging && !widget.route.isCurrent) {
      // External navigation can finish a page while the finger is still down.
      // Continue from its current two-dimensional position instead of freezing
      // the visual offset while the route's own animation exits underneath it.
      unawaited(_finishDrag(commit: false));
    }
  }

  void _positionSettlementChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) _stopWhenSettled();
  }

  void _stopWhenSettled() {
    if (!_ownsGesture || _dragging) return;
    if (_gestureStyle == SwipeBackStyle.interactive &&
        !_positionSettlement.isCompleted) {
      return;
    }
    if (_controller!.value == _settleTarget) _stopGesture();
  }

  void _stopGesture() {
    if (!_ownsGesture) return;
    _controller?.removeStatusListener(_animationStatusChanged);
    _controller?.removeListener(_routeAnimationChanged);
    _controller = null;
    _dragging = false;
    _ownsGesture = false;
    _gestureStyle = null;
    _positionSettlement.stop();
    final navigator = _gestureNavigator;
    _gestureNavigator = null;
    if (navigator?.mounted ?? false) navigator!.didStopUserGesture();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _dragging = false;
    _recognizer.dispose();
    _bottomPrimaryCurve.dispose();
    _bottomSecondaryCurve.dispose();
    _controller?.removeStatusListener(_animationStatusChanged);
    _controller?.removeListener(_routeAnimationChanged);
    _positionSettlement.dispose();
    _dragPosition.dispose();
    final navigator = _gestureNavigator;
    if (_ownsGesture && navigator != null) {
      // Disposing a route can happen while Navigator is rebuilding its overlay.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
    _ownsGesture = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decoratedChild = AnimatedBuilder(
      animation: Listenable.merge([
        widget.animation,
        _dragPosition,
        _positionSettlement,
      ]),
      child: widget.child,
      builder: (context, child) {
        final interactive =
            _ownsGesture && _gestureStyle == SwipeBackStyle.interactive;
        final settlement = Curves.fastEaseInToSlowEaseOut.transform(
          _positionSettlement.value,
        );
        final position = _dragging
            ? _dragPosition.value
            : Offset.lerp(_releasePosition, _settlePosition, settlement)!;
        final effect = !interactive
            ? 0.0
            : (_dragging
                  ? _effectFor(position)
                  : _releaseEffect +
                        (_settleEffect - _releaseEffect) * settlement);
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        final radius = BorderRadius.circular(reduceMotion ? 0 : 24 * effect);
        return Transform.translate(
          offset: interactive
              ? position - _routeOffset(1 - widget.animation.value)
              : Offset.zero,
          child: Transform.scale(
            scale: reduceMotion ? 1 : 1 - 0.04 * effect,
            alignment: Alignment.topLeft,
            origin: _touchAnchor,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: effect == 0 || reduceMotion
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2 * effect),
                          blurRadius: 20,
                        ),
                      ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                clipBehavior: effect == 0 || reduceMotion
                    ? Clip.none
                    : Clip.antiAlias,
                child: child,
              ),
            ),
          ),
        );
      },
    );
    final linear = widget.route.popGestureInProgress;
    final Widget transition;
    if (_vertical) {
      // Flutter's fullscreen Cupertino transition curves its primary animation
      // even with linearTransition=true. Use the same normal curves here, but
      // a genuinely linear translation during the finger-driven transition.
      // Keep this widget structure stable so page state is not remounted.
      final primary = widget.plainBottomTransition || linear
          ? widget.animation
          : _bottomPrimaryCurve;
      final secondary = widget.plainBottomTransition || linear
          ? kAlwaysDismissedAnimation
          : _bottomSecondaryCurve;
      transition = SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-1 / 3, 0),
        ).animate(secondary),
        textDirection: Directionality.of(context),
        transformHitTests: false,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(primary),
          child: decoratedChild,
        ),
      );
    } else {
      transition = CupertinoPageTransition(
        primaryRouteAnimation: widget.animation,
        // The navigator keeps the gesture active through release settlement,
        // so the revealed page stays fixed until dismissal or cancellation ends.
        secondaryRouteAnimation: linear
            ? kAlwaysDismissedAnimation
            : widget.secondaryAnimation,
        linearTransition: linear,
        child: decoratedChild,
      );
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _pointerDown,
      onPointerMove: _pointerMove,
      onPointerUp: _pointerUp,
      onPointerCancel: _pointerCancel,
      child: transition,
    );
  }
}

mixin _SwipeBackDragClaim on OneSequenceGestureRecognizer {
  void claim(int pointer) =>
      resolvePointer(pointer, GestureDisposition.accepted);
}

class _SwipeBackVerticalDragGestureRecognizer
    extends VerticalDragGestureRecognizer
    with _SwipeBackDragClaim {
  _SwipeBackVerticalDragGestureRecognizer({super.debugOwner});
}

class _SwipeBackHorizontalDragGestureRecognizer
    extends HorizontalDragGestureRecognizer
    with _SwipeBackDragClaim {
  _SwipeBackHorizontalDragGestureRecognizer({super.debugOwner});
}
