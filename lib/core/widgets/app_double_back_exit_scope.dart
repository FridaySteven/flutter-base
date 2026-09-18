import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../platform/app_exit_handler.dart';
import 'app_toast.dart';

/// Requires two Android Back requests within [exitWindow] at the app root.
///
/// Use [shouldExit] and [onBackInsteadOfExit] to return a tab shell to its home
/// tab first. iOS and other platforms retain their normal route behavior.
final class AppDoubleBackExitScope extends StatefulWidget {
  const AppDoubleBackExitScope({
    required this.child,
    this.canPop,
    this.shouldExit,
    this.onBackInsteadOfExit,
    this.onFirstExitRequested,
    this.onExitRequested,
    this.resetOnInteraction = false,
    this.resetToken,
    this.exitHandler = const MethodChannelAppExitHandler(),
    this.exitWindow = const Duration(seconds: 2),
    super.key,
  });

  final Widget child;
  final bool? canPop;
  final bool Function()? shouldExit;
  final VoidCallback? onBackInsteadOfExit;

  /// Starts optional work without delaying the second Back press.
  final VoidCallback? onFirstExitRequested;
  final VoidCallback? onExitRequested;
  final bool resetOnInteraction;
  final Object? resetToken;
  final AppExitHandler exitHandler;
  final Duration exitWindow;

  @override
  State<AppDoubleBackExitScope> createState() => _AppDoubleBackExitScopeState();
}

final class _AppDoubleBackExitScopeState extends State<AppDoubleBackExitScope>
    with WidgetsBindingObserver {
  DateTime? _lastExitRequestedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A route or modal may also open without a pointer interaction.
    if (ModalRoute.isCurrentOf(context) == false) {
      _lastExitRequestedAt = null;
    }
  }

  @override
  void didUpdateWidget(AppDoubleBackExitScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetToken != oldWidget.resetToken ||
        widget.canPop != oldWidget.canPop) {
      _lastExitRequestedAt = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _lastExitRequestedAt = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _resetAfterInteraction() {
    if (widget.resetOnInteraction) _lastExitRequestedAt = null;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || Theme.of(context).platform != TargetPlatform.android) {
      return widget.child;
    }
    return PopScope<Object?>(
      canPop: widget.canPop ?? Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _lastExitRequestedAt = null;
          return;
        }
        _handleBlockedPop(context);
      },
      child: Listener(
        // Android can cancel an edge touch when it becomes a system Back
        // gesture. Only completed app interactions reset the exit window.
        onPointerUp: (_) => _resetAfterInteraction(),
        onPointerSignal: (_) => _resetAfterInteraction(),
        onPointerPanZoomEnd: (_) => _resetAfterInteraction(),
        child: widget.child,
      ),
    );
  }

  void _handleBlockedPop(BuildContext context) {
    if (widget.shouldExit?.call() == false) {
      _lastExitRequestedAt = null;
      widget.onBackInsteadOfExit?.call();
      return;
    }

    final now = DateTime.now();
    final lastExitRequestedAt = _lastExitRequestedAt;
    if (lastExitRequestedAt != null &&
        now.difference(lastExitRequestedAt) < widget.exitWindow) {
      _lastExitRequestedAt = null;
      try {
        widget.onExitRequested?.call();
      } finally {
        unawaited(_moveTaskToBack());
      }
      return;
    }

    _lastExitRequestedAt = now;
    AppToast.show(context, AppLocalizations.of(context).appExitPromptMessage);
    widget.onFirstExitRequested?.call();
  }

  Future<void> _moveTaskToBack() async {
    try {
      await widget.exitHandler.moveTaskToBack();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'App navigation',
          context: ErrorDescription(
            'while moving the Android task to the back',
          ),
        ),
      );
    }
  }
}
