import 'dart:async';

import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/router/app_shell_tab_scope.dart';
import '../utils/manual_refresh_cooldown.dart';

/// Scrolls a nested tab to the top on shell reselect, then refreshes at the top.
///
/// Pass the builder's key to `AppNestedTabView.nestedScrollViewKey` and its
/// manual-refresh callback to the refresh widget. The selected inner tab and
/// the scroll offsets of retained inactive tabs are preserved.
final class AppNestedTabReselection extends StatefulWidget {
  const AppNestedTabReselection({
    required this.shellTabIndex,
    required this.tabController,
    required this.isRefreshing,
    required this.onRefresh,
    required this.builder,
    this.enabled = true,
    super.key,
  }) : assert(shellTabIndex >= 0);

  final int shellTabIndex;
  final bool enabled;
  final TabController tabController;
  final bool isRefreshing;

  /// Returns whether the refresh succeeded, including failures in result values.
  final Future<bool> Function() onRefresh;
  final Widget Function(
    BuildContext context,
    GlobalKey<ExtendedNestedScrollViewState> nestedScrollViewKey,
    bool showExternalRefreshIndicator,
    Future<void> Function() onManualRefresh,
  )
  builder;

  @override
  State<AppNestedTabReselection> createState() =>
      _AppNestedTabReselectionState();
}

final class _AppNestedTabReselectionState
    extends State<AppNestedTabReselection> {
  final _nestedScrollViewKey = GlobalKey<ExtendedNestedScrollViewState>();
  final _manualRefreshCooldown = ManualRefreshCooldown<int>();
  AppShellTabActions? _actions;
  int? _registeredIndex;
  Future<void>? _manualRefreshFuture;
  bool _isReselecting = false;
  bool _showExternalRefreshIndicator = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _registerActions();
  }

  @override
  void didUpdateWidget(covariant AppNestedTabReselection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.shellTabIndex != widget.shellTabIndex) {
      _registerActions();
    }
  }

  void _registerActions() {
    final actions = widget.enabled ? AppShellTabScope.actionsOf(context) : null;
    if (identical(_actions, actions) &&
        _registeredIndex == widget.shellTabIndex) {
      return;
    }
    _detachActions();
    _actions = actions;
    _registeredIndex = widget.shellTabIndex;
    actions?.attach(
      index: widget.shellTabIndex,
      owner: this,
      onReselected: _onReselected,
    );
  }

  void _detachActions() {
    final index = _registeredIndex;
    if (index != null) _actions?.detach(index: index, owner: this);
  }

  Future<void> _onReselected() async {
    final tabs = widget.tabController;
    if (!mounted ||
        !widget.enabled ||
        _isReselecting ||
        widget.isRefreshing ||
        tabs.indexIsChanging ||
        tabs.offset.abs() >= precisionErrorTolerance) {
      return;
    }

    final nested = _nestedScrollViewKey.currentState;
    if (nested == null || !nested.outerController.hasClients) return;
    final outer = nested.outerController.position;
    final activeInnerPositions = nested.innerPositions.toList(growable: false);
    // Retained tabs share a controller. Act only when the coordinator can
    // identify one active body, so hidden tabs keep their saved offsets.
    if (activeInnerPositions.length != 1 ||
        !outer.hasContentDimensions ||
        !activeInnerPositions.single.hasContentDimensions) {
      return;
    }
    final inner = activeInnerPositions.single;
    final isAtTop =
        (outer.pixels - outer.minScrollExtent).abs() < 0.5 &&
        (inner.pixels - inner.minScrollExtent).abs() < 0.5;

    _isReselecting = true;
    try {
      if (!isAtTop) {
        // The outer position coordinates both the header and the active body,
        // including when the header is expanded but its body is still scrolled.
        await outer.animateTo(
          outer.minScrollExtent,
          duration: MediaQuery.disableAnimationsOf(context)
              ? const Duration(milliseconds: 1)
              : const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
        return;
      }

      await _refreshManually(showExternalIndicator: true);
    } finally {
      _isReselecting = false;
    }
  }

  Future<void> _refreshManually({bool showExternalIndicator = false}) {
    final pending = _manualRefreshFuture;
    if (pending != null) return pending;
    if (!mounted || widget.isRefreshing) return Future<void>.value();

    final tabIndex = widget.tabController.index;
    if (!_manualRefreshCooldown.tryStart(tabIndex)) return Future<void>.value();

    final completion = Completer<void>();
    _manualRefreshFuture = completion.future;
    if (showExternalIndicator) {
      setState(() => _showExternalRefreshIndicator = true);
    }
    unawaited(_runManualRefresh(tabIndex, completion));
    return completion.future;
  }

  Future<void> _runManualRefresh(
    int tabIndex,
    Completer<void> completion,
  ) async {
    try {
      if (!await widget.onRefresh()) _manualRefreshCooldown.reset(tabIndex);
      completion.complete();
    } catch (error, stackTrace) {
      _manualRefreshCooldown.reset(tabIndex);
      completion.completeError(error, stackTrace);
    } finally {
      _manualRefreshFuture = null;
      if (mounted && _showExternalRefreshIndicator) {
        setState(() => _showExternalRefreshIndicator = false);
      }
    }
  }

  @override
  void dispose() {
    _detachActions();
    _manualRefreshCooldown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _nestedScrollViewKey,
    _showExternalRefreshIndicator,
    _refreshManually,
  );
}
