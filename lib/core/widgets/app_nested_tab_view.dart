import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_status_bar_scroll_to_top.dart';
import 'app_tab_swipe_back_region.dart';

final class AppNestedTabView extends StatelessWidget {
  const AppNestedTabView({
    required this.controller,
    required this.pinnedHeaderHeight,
    required this.headerSliverBuilder,
    required this.children,
    this.scrollController,
    this.nestedScrollViewKey,
    this.physics = const AlwaysScrollableScrollPhysics(
      parent: ClampingScrollPhysics(),
    ),
    this.floatHeaderSlivers = false,
    this.allowSwipeBackFromFirstTab = false,
    super.key,
  });

  final TabController controller;
  final double pinnedHeaderHeight;
  final List<Widget> Function(BuildContext, bool) headerSliverBuilder;
  final List<Widget> children;
  final ScrollController? scrollController;
  final GlobalKey<ExtendedNestedScrollViewState>? nestedScrollViewKey;
  final ScrollPhysics physics;
  final bool floatHeaderSlivers;

  /// Lets the route claim a back swipe when there is no previous tab.
  /// Other tabs and unfinished tab transitions keep horizontal tab paging.
  final bool allowSwipeBackFromFirstTab;

  @override
  Widget build(BuildContext context) {
    Widget body = TabBarView(controller: controller, children: children);
    if (allowSwipeBackFromFirstTab) {
      body = AppTabSwipeBackRegion(controller: controller, child: body);
    }
    return AppScrollToTopBoundary(
      // Ignore taps while multiple retained tabs can be visible, so the nested
      // scroll coordinator can always identify a single active tab.
      canScroll: () =>
          !controller.indexIsChanging &&
          controller.offset.abs() < precisionErrorTolerance,
      child: ExtendedNestedScrollView(
        key: nestedScrollViewKey,
        controller: scrollController,
        onlyOneScrollInBody: true,
        pinnedHeaderSliverHeightBuilder: () => pinnedHeaderHeight,
        physics: physics,
        floatHeaderSlivers: floatHeaderSlivers,
        headerSliverBuilder: headerSliverBuilder,
        body: body,
      ),
    );
  }
}

final class AppTabViewBody extends StatefulWidget {
  const AppTabViewBody({required this.child, this.visibilityKey, super.key});

  final Widget child;
  final Key? visibilityKey;

  @override
  State<AppTabViewBody> createState() => _AppTabViewBodyState();
}

final class _AppTabViewBodyState extends State<AppTabViewBody>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final visibilityKey = widget.visibilityKey;
    if (visibilityKey == null) return widget.child;

    return ExtendedVisibilityDetector(
      uniqueKey: visibilityKey,
      child: widget.child,
    );
  }
}
