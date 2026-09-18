import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/app_double_back_exit_scope.dart';
import 'app_shell_tab_scope.dart';

typedef AppTabShellBuilder =
    Widget Function(
      BuildContext context,
      TabsRouter tabsRouter,
      Widget child,
      ValueChanged<int> selectTab,
    );

/// Retains tab pages and routes repeat selections to each page's own actions.
///
/// Register [routes] as children of the page containing this shell. Supply the
/// app's navigation UI through [builder], using its `selectTab` callback so a
/// repeated selection pops the tab's detail stack or invokes its root action.
/// A tab registers callbacks with [AppShellTabScope.actionsOf] from
/// `didChangeDependencies` and detaches its owner from `dispose`.
///
/// ```dart
/// AppTabShell(
///   routes: const [DashboardRoute(), AccountRoute()],
///   builder: (context, tabs, child, selectTab) => Scaffold(
///     body: child,
///     bottomNavigationBar: NavigationBar(
///       selectedIndex: tabs.activeIndex,
///       onDestinationSelected: selectTab,
///       destinations: destinations,
///     ),
///   ),
/// )
/// ```
///
/// Back first pops a detail, then returns to [homeIndex]. At the app root,
/// Android requires two Back presses to exit. The home page may register an
/// optional first-Back action; it never delays the second Back press.
final class AppTabShell extends StatefulWidget {
  const AppTabShell({
    required this.routes,
    required this.builder,
    this.homeIndex = 0,
    super.key,
  }) : assert(routes.length > 0),
       assert(homeIndex >= 0 && homeIndex < routes.length);

  final List<PageRouteInfo> routes;
  final AppTabShellBuilder builder;
  final int homeIndex;

  @override
  State<AppTabShell> createState() => _AppTabShellState();
}

final class _AppTabShellState extends State<AppTabShell> {
  final AppShellTabActions _actions = AppShellTabActions();

  @override
  void dispose() {
    _actions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AutoTabsRouter(
    routes: widget.routes,
    homeIndex: widget.homeIndex,
    duration: Duration.zero,
    builder: (context, child) {
      final tabsRouter = context.tabsRouter;
      // Child-stack changes notify the root even when the active tab is stable.
      return ListenableBuilder(
        listenable: tabsRouter.root,
        builder: (context, _) {
          final activeBranch = tabsRouter.stackRouterOfIndex(
            tabsRouter.activeIndex,
          );
          final branchCanPop =
              activeBranch?.canPop(ignoreParentRoutes: true) ?? false;
          final shellCanPop = context.router.canPop(
            ignoreChildRoutes: true,
            ignoreParentRoutes: true,
          );

          return AppDoubleBackExitScope(
            canPop: branchCanPop || shellCanPop,
            shouldExit: () => tabsRouter.activeIndex == widget.homeIndex,
            // AutoRoute normally handles this through homeIndex first. Keep
            // the same fallback for a Back dispatched to the shell navigator.
            onBackInsteadOfExit: () =>
                tabsRouter.setActiveIndex(widget.homeIndex),
            onFirstExitRequested: () =>
                unawaited(_actions.firstBack(widget.homeIndex)),
            onExitRequested: () => _actions.exit(widget.homeIndex),
            resetOnInteraction: true,
            resetToken: tabsRouter.activeIndex,
            child: AppShellTabScope(
              activeIndex: tabsRouter.activeIndex,
              actions: _actions,
              child: Builder(
                builder: (context) => widget.builder(
                  context,
                  tabsRouter,
                  child,
                  (index) => _selectTab(tabsRouter, index),
                ),
              ),
            ),
          );
        },
      );
    },
  );

  void _selectTab(TabsRouter tabsRouter, int index) {
    RangeError.checkValidIndex(index, widget.routes, 'index');
    if (index != tabsRouter.activeIndex) {
      tabsRouter.setActiveIndex(index);
      return;
    }

    final branch = tabsRouter.stackRouterOfIndex(index);
    if (branch?.canPop(ignoreParentRoutes: true) ?? false) {
      branch!.popUntilRoot();
      return;
    }
    unawaited(_actions.reselect(index));
  }
}
