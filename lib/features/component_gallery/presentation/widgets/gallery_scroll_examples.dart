import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/router/app_shell_tab_scope.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_lazy_list_status.dart';
import '../../../../core/widgets/app_nested_tab_reselection.dart';
import '../../../../core/widgets/app_nested_tab_view.dart';
import '../../../../core/widgets/app_pagination_listener.dart';
import '../../../../core/widgets/app_pull_refresh_indicator.dart';
import '../../../../core/widgets/app_refresh_scroll_view.dart';
import '../../../../core/widgets/app_refresh_tab_label.dart';
import '../../../../core/widgets/app_refresh_viewport.dart';
import '../../../../core/widgets/app_status_bar_scroll_to_top.dart';
import 'gallery_section.dart';

/// Catalog previews use real widgets; scrolling demos own a separate viewport.
final class GalleryScrollExamples extends StatefulWidget {
  const GalleryScrollExamples({super.key});

  @override
  State<GalleryScrollExamples> createState() => _GalleryScrollExamplesState();
}

final class _GalleryScrollExamplesState extends State<GalleryScrollExamples> {
  bool _compact = false;
  bool _retrying = false;
  bool _refreshingLabel = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _retrying = false);
  }

  void _open(Widget page) {
    final themedPage = InheritedTheme.captureAll(context, page);
    unawaited(
      Navigator.of(
        context,
      ).push<void>(MaterialPageRoute<void>(builder: (_) => themedPage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: l10n.galleryScrollStatuses,
          description: l10n.galleryScrollStatusesDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.galleryScrollCompact),
                value: _compact,
                onChanged: (value) => setState(() => _compact = value),
              ),
              for (final type in AppLazyListStatusType.values)
                GalleryExample(
                  label: 'AppLazyListStatusType.${type.name}',
                  child: AppLazyListStatus(
                    type: type,
                    compact: _compact,
                    title: switch (type) {
                      AppLazyListStatusType.emptyList =>
                        l10n.galleryScrollEmpty,
                      AppLazyListStatusType.noInternet =>
                        l10n.galleryScrollOffline,
                      AppLazyListStatusType.error => l10n.galleryScrollError,
                      _ => null,
                    },
                    message: switch (type) {
                      AppLazyListStatusType.loadingMore =>
                        l10n.galleryScrollLoading,
                      AppLazyListStatusType.endList => l10n.galleryScrollEnd,
                      _ => l10n.galleryScrollStatusMessage,
                    },
                    actionLabel: l10n.galleryScrollRetry,
                    onAction: _retry,
                    isActionLoading: _retrying,
                  ),
                ),
              GalleryExample(
                label: l10n.galleryScrollCustomStatus,
                child: AppLazyListStatus(
                  type: AppLazyListStatusType.emptyList,
                  title: l10n.galleryScrollSavedEmpty,
                  icon: Icons.bookmark_border_rounded,
                  compact: _compact,
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.galleryScrollRefreshStates,
          description: l10n.galleryScrollRefreshStatesDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GalleryExample(
                label: l10n.galleryScrollIdle,
                child: const AppPullRefreshIndicator(progress: 0),
              ),
              GalleryExample(
                label: l10n.galleryScrollDragging,
                child: const AppPullRefreshIndicator(progress: 0.55),
              ),
              GalleryExample(
                label: l10n.galleryScrollArmed,
                child: const AppPullRefreshIndicator(progress: 1),
              ),
              GalleryExample(
                label: l10n.galleryScrollRefreshing,
                child: SizedBox(
                  height: 80,
                  child: AppRefreshViewport(
                    onRefresh: () async {},
                    isRefreshing: true,
                    showExternalRefreshIndicator: true,
                    child: ListView(
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                  ),
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.galleryScrollAnimateTab),
                value: _refreshingLabel,
                onChanged: (value) => setState(() => _refreshingLabel = value),
              ),
              GalleryExample(
                label: 'AppRefreshTabLabel',
                child: Wrap(
                  spacing: AppSpacing.xxl,
                  runSpacing: AppSpacing.lg,
                  children: [
                    AppRefreshTabLabel(
                      label: l10n.galleryScrollTabLatest,
                      isRefreshing: _refreshingLabel,
                    ),
                    AppRefreshTabLabel(
                      label: l10n.galleryScrollTabSaved,
                      isRefreshing: _refreshingLabel,
                      indicatorColor: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.galleryScrollDemos,
          description: l10n.galleryScrollDemosDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final mode in _ScrollDemoMode.values) ...[
                AppButton.outline(
                  label: mode.label,
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => _open(_ScrollDemoPage(mode: mode)),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppButton.outline(
                label: l10n.galleryScrollNestedDemo,
                icon: Icons.tab_rounded,
                onPressed: () => _open(const _NestedScrollDemoPage()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _ScrollDemoMode {
  slivers('AppRefreshScrollView'),
  builder('AppRefreshScrollView.builder'),
  viewport('AppRefreshViewport'),
  horizontal('AppPaginationListener · Axis.horizontal');

  const _ScrollDemoMode(this.label);
  final String label;
}

final class _ScrollDemoPage extends StatefulWidget {
  const _ScrollDemoPage({required this.mode});

  final _ScrollDemoMode mode;

  @override
  State<_ScrollDemoPage> createState() => _ScrollDemoPageState();
}

final class _ScrollDemoPageState extends State<_ScrollDemoPage> {
  static const _pageSize = 12;
  static const _maximumItems = 36;
  bool _refreshing = false;
  bool _loadingMore = false;
  bool _showIndicator = true;
  bool _showExternalIndicator = true;
  bool _showPullOverlay = true;
  bool _allowScrollToTop = true;
  int _count = _pageSize;
  int _refreshCount = 0;
  int _revision = 0;

  Future<void> _refresh() async {
    if (_refreshing) return;
    final revision = ++_revision;
    setState(() {
      _refreshing = true;
      _loadingMore = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted || revision != _revision) return;
    setState(() {
      _refreshing = false;
      _count = _pageSize;
      _refreshCount++;
    });
  }

  Future<void> _loadMore() async {
    if (_refreshing || _loadingMore || _count >= _maximumItems) return;
    final revision = _revision;
    setState(() => _loadingMore = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted || revision != _revision) return;
    setState(() {
      _count = (_count + _pageSize).clamp(0, _maximumItems);
      _loadingMore = false;
    });
  }

  List<Widget> _slivers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.galleryScrollDemoInstructions),
              const SizedBox(height: AppSpacing.md),
              Text('${l10n.galleryScrollRefreshCount}: $_refreshCount'),
              const SizedBox(height: AppSpacing.md),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l10n.galleryScrollOptions),
                children: [
                  SwitchListTile.adaptive(
                    title: Text(l10n.galleryScrollShowIndicator),
                    value: _showIndicator,
                    onChanged: (value) =>
                        setState(() => _showIndicator = value),
                  ),
                  SwitchListTile.adaptive(
                    title: Text(l10n.galleryScrollShowExternal),
                    value: _showExternalIndicator,
                    onChanged: (value) =>
                        setState(() => _showExternalIndicator = value),
                  ),
                  if (widget.mode != _ScrollDemoMode.slivers)
                    SwitchListTile.adaptive(
                      title: Text(l10n.galleryScrollShowPullOverlay),
                      value: _showPullOverlay,
                      onChanged: (value) =>
                          setState(() => _showPullOverlay = value),
                    ),
                  SwitchListTile.adaptive(
                    title: Text(l10n.galleryScrollStatusBar),
                    subtitle: Text(l10n.galleryScrollStatusBarHint),
                    value: _allowScrollToTop,
                    onChanged: (value) =>
                        setState(() => _allowScrollToTop = value),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      SliverList.builder(
        itemCount: _count,
        itemBuilder: (context, index) => ListTile(
          leading: CircleAvatar(child: Text('${index + 1}')),
          title: Text('${l10n.galleryScrollItem} ${index + 1}'),
          subtitle: Text(l10n.galleryScrollLocalData),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _loadingMore
              ? AppLazyListStatus(
                  type: AppLazyListStatusType.loadingMore,
                  message: l10n.galleryScrollLoading,
                )
              : _count >= _maximumItems
              ? AppLazyListStatus(
                  type: AppLazyListStatusType.endList,
                  message: l10n.galleryScrollEnd,
                )
              : AppButton.outline(
                  label: l10n.galleryScrollLoadMore,
                  onPressed: _refreshing ? null : _loadMore,
                ),
        ),
      ),
    ];
  }

  Widget _clampingScroll(BuildContext context) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: ClampingScrollPhysics(),
    ),
    slivers: _slivers(context),
  );

  Widget _horizontalScroll(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          flex: 2,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.galleryScrollHorizontalInstructions),
                  const SizedBox(height: AppSpacing.sm),
                  Text('${l10n.galleryScrollRefreshCount}: $_refreshCount'),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: LayoutBuilder(
            builder: (context, constraints) => AppPaginationListener(
              axis: Axis.horizontal,
              onLoadMore: () => unawaited(_loadMore()),
              canLoadMore:
                  !_refreshing && !_loadingMore && _count < _maximumItems,
              extentAfterThreshold: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                itemCount: _count + 1,
                itemBuilder: (context, index) => SizedBox(
                  width: (constraints.maxWidth * 0.8).clamp(180, 320),
                  child: Card.outlined(
                    margin: const EdgeInsets.all(AppSpacing.sm),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: index == _count
                          ? _loadingMore
                                ? const AppLazyListStatus(
                                    type: AppLazyListStatusType.loadingMore,
                                  )
                                : _count >= _maximumItems
                                ? Text(l10n.galleryScrollEnd)
                                : AppButton.outline(
                                    label: l10n.galleryScrollLoadMore,
                                    onPressed: _refreshing ? null : _loadMore,
                                  )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displaySmall,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text('${l10n.galleryScrollItem} ${index + 1}'),
                                const SizedBox(height: AppSpacing.sm),
                                Text(l10n.galleryScrollLocalData),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget pullIndicator(BuildContext context, double progress) =>
        AppPullRefreshIndicator(progress: progress);
    final content = switch (widget.mode) {
      _ScrollDemoMode.slivers => AppRefreshScrollView(
        onRefresh: _refresh,
        isRefreshing: _refreshing,
        showRefreshIndicator: _showIndicator,
        showExternalRefreshIndicator: _showExternalIndicator,
        slivers: _slivers(context),
      ),
      _ScrollDemoMode.builder => AppRefreshScrollView.builder(
        onRefresh: _refresh,
        isRefreshing: _refreshing,
        showRefreshIndicator: _showIndicator,
        showExternalRefreshIndicator: _showExternalIndicator,
        pullIndicatorBuilder: _showPullOverlay ? pullIndicator : null,
        builder: _clampingScroll,
      ),
      _ScrollDemoMode.viewport => AppRefreshViewport(
        onRefresh: _refresh,
        isRefreshing: _refreshing,
        showRefreshIndicator: _showIndicator,
        showExternalRefreshIndicator: _showExternalIndicator,
        pullIndicatorBuilder: _showPullOverlay ? pullIndicator : null,
        child: _clampingScroll(context),
      ),
      _ScrollDemoMode.horizontal => _horizontalScroll(context),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.label),
        actions: [
          IconButton(
            tooltip: l10n.galleryScrollRefreshNow,
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: AppScrollToTopBoundary(
          canScroll: () => _allowScrollToTop,
          child: widget.mode == _ScrollDemoMode.horizontal
              ? content
              : AppPaginationListener(
                  onLoadMore: () => unawaited(_loadMore()),
                  canLoadMore:
                      !_refreshing && !_loadingMore && _count < _maximumItems,
                  extentAfterThreshold: 180,
                  child: content,
                ),
        ),
      ),
    );
  }
}

final class _NestedScrollDemoPage extends StatefulWidget {
  const _NestedScrollDemoPage();

  @override
  State<_NestedScrollDemoPage> createState() => _NestedScrollDemoPageState();
}

final class _NestedScrollDemoPageState extends State<_NestedScrollDemoPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _actions = AppShellTabActions();
  final _refreshCounts = [0, 0];
  int? _refreshingTab;
  bool _allowSwipeBack = true;
  bool _floatHeader = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _actions.dispose();
    super.dispose();
  }

  Future<bool> _refresh() async {
    if (_refreshingTab != null) return false;
    final index = _tabs.index;
    setState(() => _refreshingTab = index);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return false;
    setState(() {
      _refreshCounts[index]++;
      _refreshingTab = null;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.galleryScrollTabLatest, l10n.galleryScrollTabSaved];
    final tabHeight = MediaQuery.textScalerOf(context).scale(16) + 32;
    return AppShellTabScope(
      activeIndex: 0,
      actions: _actions,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.galleryScrollNestedDemo)),
        body: SafeArea(
          child: AppNestedTabReselection(
            shellTabIndex: 0,
            tabController: _tabs,
            isRefreshing: _refreshingTab != null,
            onRefresh: _refresh,
            builder: (context, nestedKey, showExternal, onManualRefresh) =>
                AppRefreshScrollView.builder(
                  onRefresh: onManualRefresh,
                  isRefreshing: _refreshingTab != null,
                  showExternalRefreshIndicator: showExternal,
                  notificationPredicate: (notification) =>
                      notification.depth == 0 &&
                      notification.metrics.axis == Axis.vertical,
                  pullIndicatorBuilder: (context, progress) =>
                      AppPullRefreshIndicator(progress: progress),
                  builder: (context) => AppNestedTabView(
                    controller: _tabs,
                    nestedScrollViewKey: nestedKey,
                    pinnedHeaderHeight: tabHeight,
                    floatHeaderSlivers: _floatHeader,
                    allowSwipeBackFromFirstTab: _allowSwipeBack,
                    headerSliverBuilder: (context, innerBoxIsScrolled) => [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.galleryScrollNestedInstructions),
                              const SizedBox(height: AppSpacing.sm),
                              Text(l10n.galleryScrollStatusBarHint),
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.galleryScrollSwipeBack),
                                value: _allowSwipeBack,
                                onChanged: (value) =>
                                    setState(() => _allowSwipeBack = value),
                              ),
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.galleryScrollFloatHeader),
                                value: _floatHeader,
                                onChanged: (value) =>
                                    setState(() => _floatHeader = value),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        floating: _floatHeader,
                        delegate: _GalleryTabHeader(
                          height: tabHeight,
                          color: Theme.of(context).colorScheme.surface,
                          child: TabBar(
                            controller: _tabs,
                            tabs: [
                              for (
                                var index = 0;
                                index < labels.length;
                                index++
                              )
                                Tab(
                                  height: tabHeight,
                                  child: AppRefreshTabLabel(
                                    label: labels[index],
                                    isRefreshing: _refreshingTab == index,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    children: [
                      for (var tab = 0; tab < labels.length; tab++)
                        AppTabViewBody(
                          visibilityKey: ValueKey('gallery-scroll-tab-$tab'),
                          child: ListView.builder(
                            key: PageStorageKey('gallery-scroll-list-$tab'),
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: ClampingScrollPhysics(),
                            ),
                            itemCount: 31,
                            itemBuilder: (context, index) => index == 0
                                ? Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.lg,
                                    ),
                                    child: Text(
                                      '${l10n.galleryScrollRefreshCount}: '
                                      '${_refreshCounts[tab]}',
                                    ),
                                  )
                                : ListTile(
                                    leading: CircleAvatar(
                                      child: Text('$index'),
                                    ),
                                    title: Text('${labels[tab]} · $index'),
                                    subtitle: Text(l10n.galleryScrollLocalData),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.md),
          child: AppButton.primary(
            label: l10n.galleryScrollReselect,
            icon: Icons.vertical_align_top_rounded,
            isLoading: _refreshingTab != null,
            onPressed: () => _actions.reselect(0),
          ),
        ),
      ),
    );
  }
}

final class _GalleryTabHeader extends SliverPersistentHeaderDelegate {
  const _GalleryTabHeader({
    required this.height,
    required this.color,
    required this.child,
  });

  final double height;
  final Color color;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(color: color, child: child);

  @override
  bool shouldRebuild(_GalleryTabHeader oldDelegate) =>
      height != oldDelegate.height ||
      color != oldDelegate.color ||
      child != oldDelegate.child;
}
