import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_refresh_viewport.dart';

/// An iOS-style pull-to-refresh scroll view with a Material spinner everywhere.
///
/// Pass slivers, rather than an independently scrolling ListView or PageView.
/// Use [AppRefreshScrollView.builder] to retain an existing nested or paged
/// scrollable and its clamping physics while revealing the same refresh header.
///
/// [isRefreshing] describes work already started by the caller. It prevents a
/// pull from starting the same request again. External work stays silent unless
/// [showExternalRefreshIndicator] is enabled; neither parameter starts a request.
///
/// The standard constructor's external indicator occupies space above the
/// content and can be off screen when scrolled down. The builder constructor
/// reveals it by moving the existing viewport. Neither scrolls to the top.
/// A pull starts [onRefresh] at the threshold with the standard constructor, or
/// on release after reaching the threshold with the builder constructor. Its
/// Future must cover the refresh operation. If external work is running, a pull shows
/// feedback and waits for [isRefreshing] to become false instead of starting work.
/// Callback failures are reported to Flutter and release the header; the caller
/// remains responsible for showing its data/error state.
///
/// ```dart
/// AppRefreshScrollView(
///   onRefresh: bloc.refresh,
///   isRefreshing: state.isRefreshing,
///   showExternalRefreshIndicator: true, // Optional; defaults to false.
///   slivers: [SliverList.builder(itemBuilder: buildItem, itemCount: items.length)],
/// )
/// ```
final class AppRefreshScrollView extends StatefulWidget {
  const AppRefreshScrollView({
    required this.onRefresh,
    required this.slivers,
    this.controller,
    this.primary,
    this.isRefreshing = false,
    this.showExternalRefreshIndicator = false,
    this.showRefreshIndicator = true,
    this.refreshTriggerPullDistance = 100,
    this.refreshIndicatorExtent = 60,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    super.key,
  }) : builder = null,
       pullIndicatorBuilder = null,
       notificationPredicate = defaultScrollNotificationPredicate,
       assert(
         refreshTriggerPullDistance > 0 &&
             refreshTriggerPullDistance < double.infinity,
       ),
       assert(
         refreshIndicatorExtent > 0 &&
             refreshIndicatorExtent <= refreshTriggerPullDistance,
       );

  /// Preserves an existing scrollable's layout, controllers, and page snapping.
  ///
  /// The child must report leading overscroll using clamping physics. For nested
  /// layouts, [notificationPredicate] selects eligible vertical notifications.
  const AppRefreshScrollView.builder({
    required this.onRefresh,
    required WidgetBuilder this.builder,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.isRefreshing = false,
    this.showExternalRefreshIndicator = false,
    this.showRefreshIndicator = true,
    this.pullIndicatorBuilder,
    this.refreshTriggerPullDistance = 100,
    this.refreshIndicatorExtent = 60,
    super.key,
  }) : slivers = const [],
       controller = null,
       primary = null,
       keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
       assert(
         refreshTriggerPullDistance > 0 &&
             refreshTriggerPullDistance < double.infinity,
       ),
       assert(
         refreshIndicatorExtent > 0 &&
             refreshIndicatorExtent <= refreshTriggerPullDistance,
       );

  final Future<void> Function() onRefresh;
  final List<Widget> slivers;
  final WidgetBuilder? builder;
  final ScrollNotificationPredicate notificationPredicate;

  /// Optional pull-only overlay for the builder constructor's viewport.
  ///
  /// Can show gesture feedback while [showRefreshIndicator] is false and the
  /// caller displays loading elsewhere. See [AppRefreshViewport.pullIndicatorBuilder].
  final AppPullRefreshIndicatorBuilder? pullIndicatorBuilder;
  final ScrollController? controller;
  final bool? primary;

  /// Whether the caller is already refreshing. This does not invoke [onRefresh].
  final bool isRefreshing;

  /// Opts externally started work into the same indicator as a user pull.
  final bool showExternalRefreshIndicator;

  /// Shows the spinner and holds its space until refreshing completes.
  ///
  /// When false, the pull motion remains and the content returns to its normal
  /// position after release, even while refreshing. This also hides external
  /// refresh indicators enabled by [showExternalRefreshIndicator]. A custom
  /// [pullIndicatorBuilder] can still provide feedback during the gesture.
  final bool showRefreshIndicator;
  final double refreshTriggerPullDistance;
  final double refreshIndicatorExtent;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  /// Also allows a pull when the content is shorter than the viewport.
  static const physics = BouncingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  @override
  State<AppRefreshScrollView> createState() => _AppRefreshScrollViewState();
}

final class _AppRefreshScrollViewState extends State<AppRefreshScrollView> {
  Completer<void>? _externalRefresh;
  Future<void>? _pullRefresh;

  bool get _showExternalIndicator =>
      widget.showRefreshIndicator &&
      widget.isRefreshing &&
      widget.showExternalRefreshIndicator &&
      _pullRefresh == null;

  @override
  void initState() {
    super.initState();
    if (widget.isRefreshing) _externalRefresh = Completer<void>();
  }

  @override
  void didUpdateWidget(covariant AppRefreshScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !oldWidget.isRefreshing) {
      _externalRefresh = Completer<void>();
    } else if (!widget.isRefreshing && oldWidget.isRefreshing) {
      _finishExternalRefresh();
    }
  }

  void _finishExternalRefresh() {
    _externalRefresh?.complete();
    _externalRefresh = null;
  }

  @override
  void dispose() {
    _finishExternalRefresh();
    super.dispose();
  }

  Future<void> _handlePullRefresh() {
    if (!mounted) return Future<void>.value();
    if (_pullRefresh case final pending?) return pending;

    final completion = Completer<void>();
    setState(() {
      _pullRefresh = completion.future;
    });
    unawaited(_runRefresh(completion));
    return completion.future;
  }

  Future<void> _runRefresh(Completer<void> completion) async {
    try {
      if (!widget.isRefreshing) await widget.onRefresh();
      // The callback may also publish an external busy state. Keep one header
      // until both sources finish, and release waiters if the widget is removed.
      while (mounted) {
        final external = _externalRefresh;
        if (external == null) break;
        await external.future;
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'app refresh control',
          context: ErrorDescription('while refreshing scrollable content'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _pullRefresh = null;
        });
      }
      completion.complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.builder case final builder?) {
      return AppRefreshViewport(
        onRefresh: _handlePullRefresh,
        notificationPredicate: widget.notificationPredicate,
        refreshTriggerPullDistance: widget.refreshTriggerPullDistance,
        refreshIndicatorExtent: widget.refreshIndicatorExtent,
        isRefreshing: widget.isRefreshing,
        showExternalRefreshIndicator: widget.showExternalRefreshIndicator,
        showRefreshIndicator: widget.showRefreshIndicator,
        pullIndicatorBuilder: widget.pullIndicatorBuilder,
        child: builder(context),
      );
    }
    final showExternal = _showExternalIndicator;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
      child: CustomScrollView(
        controller: widget.controller,
        primary: widget.primary,
        physics: AppRefreshScrollView.physics,
        keyboardDismissBehavior: widget.keyboardDismissBehavior,
        slivers: [
          CupertinoSliverRefreshControl(
            // Keep this callback stable: Cupertino schedules it after layout.
            onRefresh: _handlePullRefresh,
            refreshTriggerPullDistance: widget.refreshTriggerPullDistance,
            refreshIndicatorExtent: widget.showRefreshIndicator
                ? widget.refreshIndicatorExtent
                : 0,
            builder: (context, mode, pulledExtent, triggerDistance, extent) {
              if (!widget.showRefreshIndicator ||
                  _showExternalIndicator ||
                  mode == RefreshIndicatorMode.inactive) {
                return const SizedBox.shrink();
              }
              return ClipRect(
                child: OverflowBox(
                  minHeight: extent,
                  maxHeight: extent,
                  alignment: Alignment.bottomCenter,
                  child: Center(
                    child: _RefreshSpinner(
                      value: mode == RefreshIndicatorMode.drag
                          ? (pulledExtent / triggerDistance).clamp(0.0, 1.0)
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
          SliverToBoxAdapter(
            child: AnimatedSize(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              // Drop the external spinner immediately when a pull takes over.
              // Only its empty space animates away, avoiding a second indicator.
              child: showExternal
                  ? SizedBox(
                      height: widget.refreshIndicatorExtent,
                      child: const Center(child: _RefreshSpinner()),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ),
          ...widget.slivers,
        ],
      ),
    );
  }
}

final class _RefreshSpinner extends StatelessWidget {
  const _RefreshSpinner({this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: 2.5,
        semanticsLabel: MaterialLocalizations.of(
          context,
        ).refreshIndicatorSemanticLabel,
      ),
    );
  }
}
