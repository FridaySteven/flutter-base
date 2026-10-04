import 'package:flutter/material.dart';

/// Reveals content and retains it until its exit completes.
/// Pass a null child to hide it; keep this widget mounted for the transition.
final class AppAnimatedReveal extends StatefulWidget {
  const AppAnimatedReveal({
    this.child,
    this.onShown,
    this.alignment = Alignment.bottomCenter,
    this.animateInitially = true,
    this.duration = const Duration(milliseconds: 160),
    this.reverseDuration = const Duration(milliseconds: 200),
    super.key,
  });

  final Widget? child;

  final Duration duration;
  final Duration reverseDuration;

  /// The edge content expands from; use top alignment below a trigger.
  final AlignmentGeometry alignment;

  /// Disable in lazy lists so already-visible content does not animate again
  /// when scrolling back to a recreated list item.
  final bool animateInitially;

  /// Called once after each reveal has painted a fully revealed frame.
  ///
  /// Give [child] a new key to report a content replacement while already
  /// visible. Rebuilding the same keyed or unkeyed content, or replacing this
  /// callback, does not report it again.
  final VoidCallback? onShown;

  @override
  State<AppAnimatedReveal> createState() => _AppAnimatedRevealState();
}

final class _AppAnimatedRevealState extends State<AppAnimatedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _height;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Widget? _retainedChild;
  bool _reduceMotion = false;
  bool _exposureScheduled = false;
  bool _exposureReported = false;

  bool get _visible => widget.child != null;

  @override
  void initState() {
    super.initState();
    _retainedChild = widget.child;
    _controller = AnimationController(
      vsync: this,
      value: _visible && !widget.animateInitially ? 1 : 0,
      duration: widget.duration,
      reverseDuration: widget.reverseDuration,
    );
    _height = _controller.drive(CurveTween(curve: Curves.easeInOutCubic));
    _opacity = _controller.drive(
      CurveTween(curve: const Interval(0.3, 1, curve: Curves.easeInOut)),
    );
    _slide = _height.drive(
      Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero),
    );
    _controller.addStatusListener(_onStatusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _animateVisibility();
  }

  @override
  void didUpdateWidget(covariant AppAnimatedReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller
      ..duration = widget.duration
      ..reverseDuration = widget.reverseDuration;
    if (!_visible || oldWidget.child?.key != widget.child?.key) {
      _exposureReported = false;
    }
    if (_visible) _retainedChild = widget.child;
    _animateVisibility();
  }

  void _animateVisibility() {
    if (_reduceMotion) {
      _controller.value = _visible ? 1 : 0;
    } else if (_visible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    if (!_visible && _controller.isDismissed) _retainedChild = null;
    _scheduleExposure();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) _scheduleExposure();
    if (status == AnimationStatus.dismissed && !_visible) {
      setState(() => _retainedChild = null);
    }
  }

  void _scheduleExposure() {
    if (_exposureScheduled || _exposureReported || widget.onShown == null) {
      return;
    }
    _exposureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _exposureScheduled = false;
      if (!mounted || !_visible || !_controller.isCompleted) return;
      final onShown = widget.onShown;
      if (_exposureReported || onShown == null) return;
      // Mark delivery first: the callback may synchronously rebuild its owner.
      _exposureReported = true;
      onShown();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !_visible,
      child: ExcludeSemantics(
        excluding: !_visible,
        child: SizeTransition(
          sizeFactor: _height,
          alignment: widget.alignment,
          fixedCrossAxisSizeFactor: 1,
          child: FadeTransition(
            opacity: _opacity,
            child: SlideTransition(
              position: _slide,
              child: _retainedChild ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
