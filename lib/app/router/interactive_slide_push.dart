import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Drives one page-based push while the pointer remains on its source page.
///
/// Create this from the gesture callback, before pushing the typed route. The
/// route attaches later, so updates and a release can arrive before its build.
final class InteractiveSlidePushSession {
  InteractiveSlidePushSession(this._navigator) : _onCommit = null {
    _navigator.didStartUserGesture();
  }

  /// Defers navigation until release, without pushing a provisional page.
  ///
  /// Progress is recorded for the gesture's commit threshold, but does not
  /// produce a live transition preview. Cancelling leaves navigation unchanged.
  /// The navigator gesture ends before the callback runs, so it can await a
  /// pushed route's result without blocking input on that route. [done] still
  /// waits for the callback to complete.
  InteractiveSlidePushSession.onCommit(
    this._navigator, {
    required Future<void> Function() this._onCommit,
  }) {
    _navigator.didStartUserGesture();
  }

  final NavigatorState _navigator;
  final Future<void> Function()? _onCommit;
  final Completer<void> _done = Completer<void>();
  InteractiveSlidePushRoute<dynamic>? _route;
  double _progress = 0;
  bool _released = false;
  bool _commit = false;
  bool _finished = false;
  bool _gestureStopped = false;

  double get progress => _route?._progress ?? _progress;
  bool get isAttached => _route != null;
  bool get isFinished => _finished;
  Future<void> get done => _done.future;

  void update(double progress) {
    if (_released || _finished || !progress.isFinite) return;
    // A completed opaque route disables the source page's ticker before release.
    _progress = progress.clamp(0.0, 1.0 - 0.000001);
    _route?._follow(_progress);
  }

  Future<void> finish({required bool commit}) {
    if (_released || _finished) return done;
    _released = true;
    _commit = commit;
    final route = _route;
    if (_onCommit != null && commit) {
      _afterBuild(() => unawaited(_runCommit()));
    } else if (route != null) {
      _afterBuild(route._settle);
    } else if (!commit) {
      // A guard may still be resolving. Keep the cancelled state so a late
      // route attaches at zero and removes itself without becoming visible.
      _progress = 0;
      _complete();
    }
    return done;
  }

  Future<void> cancel() => finish(commit: false);

  Future<void> _runCommit() async {
    if (_finished) return;
    _stopGesture();
    try {
      await _onCommit!();
      _progress = 1;
      _complete();
    } catch (error, stackTrace) {
      _complete(error: error, stackTrace: stackTrace);
    }
  }

  /// Ends a push rejected by the router or its guards.
  void reject() {
    if (_finished) return;
    if (_route != null) {
      if (!_released) unawaited(cancel());
      return;
    }
    _released = true;
    _commit = false;
    _progress = 0;
    _complete();
  }

  void _attach(InteractiveSlidePushRoute<dynamic> route) {
    assert(_route == null, 'A push session can only drive one route.');
    _route = route;
    route._follow(_finished && !_commit ? 0 : _progress);
    if (_released) _afterBuild(route._settle);
  }

  void _routePopped() {
    _released = true;
    _commit = false;
  }

  void _detach(InteractiveSlidePushRoute<dynamic> route) {
    if (!identical(_route, route)) return;
    _progress = route._progress;
    _route = null;
    _complete();
  }

  void _complete({Object? error, StackTrace? stackTrace}) {
    if (_finished) return;
    _finished = true;
    _afterBuild(() {
      _stopGesture();
      if (error == null) {
        _done.complete();
      } else {
        _done.completeError(error, stackTrace);
      }
    });
  }

  void _stopGesture() {
    if (_gestureStopped) return;
    _gestureStopped = true;
    if (_navigator.mounted) _navigator.didStopUserGesture();
  }
}

/// A normal Material route whose initial animation can follow a push session.
///
/// Keeping the AutoRoute page as settings preserves typed routing, route scopes,
/// pop results, and declarative stack updates. Without a session it behaves like
/// AutoRoute's Material route, including the app's existing pop transitions.
final class InteractiveSlidePushRoute<T> extends MaterialPageRoute<T> {
  InteractiveSlidePushRoute({
    required AutoRoutePage<T> page,
    required Widget child,
    this.session,
  }) : _page = page,
       super(
         builder: (_) => child,
         settings: page,
         maintainState: page.maintainState,
         fullscreenDialog: page.fullscreenDialog,
         allowSnapshotting: page.allowSnapshotting,
       );

  final AutoRoutePage<T> _page;
  final InteractiveSlidePushSession? session;
  bool _disposed = false;
  bool _popped = false;
  bool _removing = false;
  bool _settling = false;

  double get _progress => controller?.value ?? 0;

  @override
  bool get opaque => _page.opaque;

  @override
  bool get popGestureEnabled {
    if (!super.popGestureEnabled) return false;
    final router = _page.routeData.router;
    return router.isTopMost ||
        !router.topMostRouter().canPop(
          ignoreParentRoutes: true,
          ignorePagelessRoutes: true,
        );
  }

  @override
  void install() {
    super.install();
    _page.routeData.setAnimation(animation);
    controller!.addStatusListener(_handleStatus);
  }

  @override
  TickerFuture didPush() {
    final pushed = super.didPush();
    if (session != null) {
      // Complete Navigator's pushing lifecycle without letting its automatic
      // forward animation compete with pointer updates.
      controller!.stop(canceled: false);
      session!._attach(this);
    }
    return pushed;
  }

  void _follow(double progress) {
    if (_disposed || _popped) return;
    controller!.value = progress;
  }

  void _settle() {
    if (_disposed || _popped || _settling) return;
    final session = this.session!;
    _settling = true;
    final target = session._commit ? 1.0 : 0.0;
    final duration = Duration(
      milliseconds: ((target - _progress).abs() * 300).round().clamp(60, 300),
    );
    if (session._commit) {
      unawaited(
        controller!.animateTo(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    } else if (_progress == 0) {
      _removeCancelledRoute();
    } else {
      unawaited(
        controller!.animateBack(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _handleStatus(AnimationStatus status) {
    final session = this.session;
    if (session == null || !session._released) return;
    if (status == AnimationStatus.completed && session._commit) {
      session._complete();
    } else if (status == AnimationStatus.dismissed) {
      if (_popped) {
        session._complete();
      } else if (!session._commit && _settling) {
        _afterBuild(_removeCancelledRoute);
      }
    }
  }

  void _removeCancelledRoute() {
    if (_disposed || _popped || _removing) return;
    _removing = true;
    final owner = navigator;
    // Never pop the current route: a dialog or a new page may now cover this
    // provisional page. removeRoute removes this exact page and its result.
    if (owner != null && owner.mounted && isActive) owner.removeRoute(this);
    // Flutter's imperative removal does not invoke AutoRoutePage.onPopInvoked.
    // Remove the matching declaration too, after detaching the native route so
    // a pageless dialog above it is not discarded by Navigator's page diff.
    final router = _page.routeData.router;
    if (router is StackRouter) router.removeRoute(_page.routeData);
    session?._complete();
  }

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) {
      _popped = true;
      session?._routePopped();
    }
    return popped;
  }

  @override
  void dispose() {
    _disposed = true;
    controller!.removeStatusListener(_handleStatus);
    session?._detach(this);
    super.dispose();
  }
}

void _afterBuild(VoidCallback callback) {
  if (SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    SchedulerBinding.instance.addPostFrameCallback((_) => callback());
  } else {
    callback();
  }
}
