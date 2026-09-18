import 'package:flutter/widgets.dart';

/// Connects shell navigation to the mounted screen that owns each tab's state.
final class AppShellTabActions {
  final Map<int, _AppShellTabActionTarget> _targets = {};

  void attach({
    required int index,
    required Object owner,
    required Future<void> Function() onReselected,
    Future<void> Function()? onFirstBack,
    VoidCallback? onExit,
  }) {
    assert(index >= 0);
    _targets[index] = _AppShellTabActionTarget(
      owner: owner,
      onReselected: onReselected,
      onFirstBack: onFirstBack,
      onExit: onExit,
    );
  }

  /// A replaced screen cannot accidentally detach its successor's callbacks.
  void detach({required int index, required Object owner}) {
    if (identical(_targets[index]?.owner, owner)) _targets.remove(index);
  }

  Future<void> reselect(int index) => _run(_targets[index]?.onReselected);

  Future<void> firstBack(int index) => _run(_targets[index]?.onFirstBack);

  void exit(int index) => _targets[index]?.onExit?.call();

  void dispose() => _targets.clear();

  Future<void> _run(Future<void> Function()? action) async {
    if (action == null) return;
    try {
      await action();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'App tab navigation',
          context: ErrorDescription('while handling a tab action'),
        ),
      );
    }
  }
}

final class _AppShellTabActionTarget {
  const _AppShellTabActionTarget({
    required this.owner,
    required this.onReselected,
    this.onFirstBack,
    this.onExit,
  });

  final Object owner;
  final Future<void> Function() onReselected;
  final Future<void> Function()? onFirstBack;
  final VoidCallback? onExit;
}

final class AppShellTabScope extends InheritedWidget {
  const AppShellTabScope({
    required this.activeIndex,
    required this.actions,
    required super.child,
    super.key,
  });

  final int activeIndex;
  final AppShellTabActions actions;

  static AppShellTabActions? actionsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellTabScope>()?.actions;

  /// Standalone pages remain active when no shell is present.
  static bool isActive(BuildContext context, int index) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppShellTabScope>();
    return scope == null || scope.activeIndex == index;
  }

  @override
  bool updateShouldNotify(AppShellTabScope oldWidget) =>
      activeIndex != oldWidget.activeIndex ||
      !identical(actions, oldWidget.actions);
}
