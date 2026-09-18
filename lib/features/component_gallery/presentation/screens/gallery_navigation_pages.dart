import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/router/app_shell_tab_scope.dart';
import '../../../../app/router/app_tab_shell.dart';
import '../../../../app/router/swipe_back_gesture_region.dart';
import '../../../../app/router/swipe_back_settings.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_switch.dart';
import '../widgets/gallery_section.dart';

@RoutePage()
final class GalleryTabShellPage extends StatefulWidget {
  const GalleryTabShellPage({this.previewTheme, super.key});

  final ThemeData? previewTheme;

  @override
  State<GalleryTabShellPage> createState() => _GalleryTabShellPageState();
}

final class _GalleryTabShellPageState extends State<GalleryTabShellPage> {
  bool _interactive = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = SwipeBackSettings(
      style: _interactive
          ? SwipeBackStyle.interactive
          : SwipeBackStyle.standard,
      child: AppTabShell(
        routes: const [GalleryFirstTabRoute(), GallerySecondTabRoute()],
        builder: (shellContext, tabs, child, selectTab) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.galleryNavigationTitle),
            leading: BackButton(onPressed: () => context.router.maybePop()),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.galleryNavigationInteractive),
                    subtitle: Text(l10n.galleryNavigationLocalSetting),
                    trailing: AppSwitch(
                      value: _interactive,
                      onChanged: (value) =>
                          setState(() => _interactive = value),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tabs.activeIndex,
            onDestinationSelected: selectTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.galleryNavigationFirstTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bookmark_outline),
                selectedIcon: const Icon(Icons.bookmark),
                label: l10n.galleryNavigationSecondTab,
              ),
            ],
          ),
        ),
      ),
    );
    return Theme(data: widget.previewTheme ?? Theme.of(context), child: demo);
  }
}

@RoutePage()
final class GalleryFirstTabPage extends AutoRouter {
  const GalleryFirstTabPage({super.key});
}

@RoutePage()
final class GallerySecondTabPage extends AutoRouter {
  const GallerySecondTabPage({super.key});
}

@RoutePage()
final class GalleryFirstTabRootPage extends StatelessWidget {
  const GalleryFirstTabRootPage({super.key});

  @override
  Widget build(BuildContext context) => const _GalleryTabRoot(index: 0);
}

@RoutePage()
final class GallerySecondTabRootPage extends StatelessWidget {
  const GallerySecondTabRootPage({super.key});

  @override
  Widget build(BuildContext context) => const _GalleryTabRoot(index: 1);
}

final class _GalleryTabRoot extends StatefulWidget {
  const _GalleryTabRoot({required this.index});

  final int index;

  @override
  State<_GalleryTabRoot> createState() => _GalleryTabRootState();
}

final class _GalleryTabRootState extends State<_GalleryTabRoot> {
  AppShellTabActions? _actions;
  int _count = 0;
  int _reselectionCount = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final actions = AppShellTabScope.actionsOf(context);
    if (identical(actions, _actions)) return;
    _actions?.detach(index: widget.index, owner: this);
    _actions = actions;
    actions?.attach(
      index: widget.index,
      owner: this,
      onReselected: () async {
        if (mounted) setState(() => _reselectionCount++);
      },
    );
  }

  @override
  void dispose() {
    _actions?.detach(index: widget.index, owner: this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        GallerySection(
          title: widget.index == 0
              ? l10n.galleryNavigationFirstTab
              : l10n.galleryNavigationSecondTab,
          description: l10n.galleryNavigationTabDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GalleryExample(
                label: l10n.galleryNavigationRetainedCount,
                child: Text(
                  '$_count',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              AppButton.outline(
                label: l10n.galleryNavigationIncrement,
                icon: Icons.add,
                onPressed: () => setState(() => _count++),
              ),
              const SizedBox(height: AppSpacing.lg),
              GalleryExample(
                label: l10n.galleryNavigationReselectionCount,
                child: Text(
                  '$_reselectionCount',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              AppButton.primary(
                label: l10n.galleryNavigationOpenDetail,
                icon: Icons.arrow_forward,
                onPressed: () =>
                    context.router.push(const GalleryNavigationDetailRoute()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

@RoutePage()
final class GalleryNavigationDetailPage extends StatefulWidget {
  const GalleryNavigationDetailPage({super.key});

  @override
  State<GalleryNavigationDetailPage> createState() =>
      _GalleryNavigationDetailPageState();
}

final class _GalleryNavigationDetailPageState
    extends State<GalleryNavigationDetailPage> {
  double _sliderValue = 0.5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.galleryNavigationDetail)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Text(l10n.galleryNavigationDetailDescription),
          const SizedBox(height: AppSpacing.xl),
          GallerySection(
            title: l10n.galleryNavigationRegionEnabled,
            child: SwipeBackGestureRegion(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Text(l10n.galleryNavigationSwipeHere),
              ),
            ),
          ),
          GallerySection(
            title: l10n.galleryNavigationRegionDisabled,
            description: l10n.galleryNavigationRegionDisabledDescription,
            child: SwipeBackGestureRegion(
              enabled: false,
              child: Slider(
                value: _sliderValue,
                onChanged: (value) => setState(() => _sliderValue = value),
              ),
            ),
          ),
          GallerySection(
            title: l10n.galleryNavigationRegionClaimed,
            description: l10n.galleryNavigationRegionClaimedDescription,
            child: SwipeBackGestureRegion(
              claimDismissGesture: true,
              child: GestureDetector(
                onScaleUpdate: (_) {},
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: const Icon(Icons.pan_tool_alt_outlined, size: 40),
                ),
              ),
            ),
          ),
          AppButton.outline(
            label: l10n.galleryNavigationReturn,
            onPressed: () => context.router.maybePop(),
          ),
        ],
      ),
    );
  }
}
