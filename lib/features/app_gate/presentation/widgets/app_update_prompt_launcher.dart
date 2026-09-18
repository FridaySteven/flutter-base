import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/app_update_prompt_coordinator.dart';

/// Checks at startup and on resume. Supply the root [navigatorKey] when wrapping
/// the router to cover every route. Without a key, wrap a screen below Navigator
/// and checks run while that route is visible.
final class AppUpdatePromptLauncher extends StatefulWidget {
  const AppUpdatePromptLauncher({
    required this.coordinator,
    required this.child,
    this.navigatorKey,
    this.location = AppUpdatePromptLocation.home,
    this.enabled = true,
    this.onPromptSettled,
    super.key,
  });

  final AppUpdatePromptCoordinator coordinator;
  final GlobalKey<NavigatorState>? navigatorKey;
  final AppUpdatePromptLocation location;
  final bool enabled;
  final Widget child;
  final Future<void> Function()? onPromptSettled;

  @override
  State<AppUpdatePromptLauncher> createState() =>
      _AppUpdatePromptLauncherState();
}

final class _AppUpdatePromptLauncherState extends State<AppUpdatePromptLauncher>
    with WidgetsBindingObserver {
  bool _checkScheduled = false;
  int _lifecycleEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(AppUpdatePromptLauncher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.navigatorKey != widget.navigatorKey ||
        !identical(oldWidget.coordinator, widget.coordinator)) {
      _scheduleCheck();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleCheck();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleEpoch += 1;
    if (state == AppLifecycleState.resumed) {
      widget.coordinator.beginForegroundCycle();
      _scheduleCheck();
    }
  }

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (_isEligible()) unawaited(_runPromptFlow());
    });
  }

  Future<void> _runPromptFlow() async {
    final promptContext = _promptContext;
    if (promptContext == null || !promptContext.mounted) return;
    final lifecycleEpoch = _lifecycleEpoch;
    final promptSettled = await widget.coordinator.checkAndShow(
      context: promptContext,
      location: widget.location,
      isStillEligible: _isEligible,
    );
    if (!mounted || !promptSettled || lifecycleEpoch != _lifecycleEpoch) return;
    if (!_isEligible()) return;
    await widget.onPromptSettled?.call();
  }

  bool _isEligible() {
    if (!mounted || !widget.enabled) return false;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return false;
    }
    final promptContext = _promptContext;
    if (promptContext == null || !promptContext.mounted) return false;
    return widget.navigatorKey != null ||
        (ModalRoute.of(promptContext)?.isCurrent ?? true);
  }

  BuildContext? get _promptContext =>
      widget.navigatorKey?.currentState?.overlay?.context ??
      (widget.navigatorKey == null ? context : null);

  @override
  Widget build(BuildContext context) => widget.child;
}
