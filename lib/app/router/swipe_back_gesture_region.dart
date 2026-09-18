import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Controls whether a page's swipe-back gesture can start inside [child].
///
/// Disable this around controls that own dragging, such as video scrubbers,
/// sliders, and image editors. It does not affect the child's own gestures.
class SwipeBackGestureRegion extends StatelessWidget {
  const SwipeBackGestureRegion({
    super.key,
    required this.child,
    this.enabled = true,
    this.claimDismissGesture = false,
  });

  final Widget child;
  final bool enabled;

  /// Gives a deliberate dismissal drag priority over a child's recognizer.
  ///
  /// Use for media at its resting size, where a scale recognizer would
  /// otherwise swallow one-finger dismissal. Disable the region while zoomed
  /// so image panning keeps the gesture. Two-finger gestures remain with media.
  final bool claimDismissGesture;

  @override
  Widget build(BuildContext context) {
    return MetaData(
      metaData: _SwipeBackRegionConfiguration(enabled, claimDismissGesture),
      child: child,
    );
  }
}

class _SwipeBackRegionConfiguration {
  const _SwipeBackRegionConfiguration(this.enabled, this.claimDismissGesture);

  final bool enabled;
  final bool claimDismissGesture;
}

/// Eligibility captured when the finger first touches the page.
class SwipeBackHitTest {
  const SwipeBackHitTest({
    required this.enabled,
    this.claimDismissGesture = false,
  });

  final bool enabled;

  /// Whether the page may win over a scrollable at the top or opted-in media.
  final bool claimDismissGesture;
}

/// Checks only content under [event], including nested scrollable viewports.
///
/// Call once per pointer-down. Rechecking during a scroll could turn the same
/// gesture into a dismissal when the content eventually reaches the top.
SwipeBackHitTest inspectSwipeBackHitTest(
  BuildContext routeContext,
  PointerDownEvent event,
  Axis axis,
) {
  final result = HitTestResult();
  GestureBinding.instance.hitTestInView(result, event.position, event.viewId);
  final targets = result.path.map((entry) => entry.target).toList();

  var claimDismissGesture = false;
  for (final target in targets) {
    if (target is RenderMetaData) {
      final configuration = target.metaData;
      if (configuration is _SwipeBackRegionConfiguration) {
        if (!configuration.enabled) {
          return const SwipeBackHitTest(enabled: false);
        }
        claimDismissGesture |= configuration.claimDismissGesture;
      }
    }
  }

  if (claimDismissGesture) {
    return const SwipeBackHitTest(enabled: true, claimDismissGesture: true);
  }

  if (axis == Axis.horizontal) {
    // Ordinary horizontal gesture arbitration gives child carousels and
    // sliders priority without having to claim their pointer sequence.
    return const SwipeBackHitTest(enabled: true);
  }

  final hitRenderAncestors = <RenderObject>{};
  for (final target in targets) {
    if (target is RenderObject) {
      RenderObject? ancestor = target;
      while (ancestor != null && hitRenderAncestors.add(ancestor)) {
        ancestor = ancestor.parent;
      }
    }
  }

  final scrollables = <ScrollableState>[];
  void visit(Element element) {
    if (!element.mounted) return;
    if (element is RenderObjectElement &&
        !hitRenderAncestors.contains(element.renderObject)) {
      return;
    }
    if (element is StatefulElement && element.state is ScrollableState) {
      final state = element.state as ScrollableState;
      final handler = state.position.context.notificationContext
          ?.findRenderObject();
      if (targets.contains(handler) &&
          axisDirectionToAxis(state.axisDirection) == Axis.vertical) {
        scrollables.add(state);
      }
    }
    element.visitChildren(visit);
  }

  // Scrollable's public notification context identifies its actual gesture
  // handler. The pruned walk also supports SingleChildScrollView, whose
  // viewport implementation is private, without relying on debug-only data.
  visit(routeContext as Element);

  if (scrollables.isEmpty) {
    return const SwipeBackHitTest(enabled: true);
  }

  var firstScrollableHandler = targets.length;
  for (final scrollable in scrollables) {
    final position = scrollable.position;
    if (scrollable.axisDirection != AxisDirection.down ||
        !position.hasPixels ||
        !position.hasContentDimensions ||
        position.pixels > position.minScrollExtent + 0.5) {
      // Reversed lists retain their normal scrolling. Every nested vertical
      // scrollable must already be at the top before a new drag may dismiss.
      return const SwipeBackHitTest(enabled: false);
    }
    final handler = position.context.notificationContext?.findRenderObject();
    final index = targets.indexOf(handler!);
    if (index < firstScrollableHandler) firstScrollableHandler = index;
  }

  for (final target in targets.take(firstScrollableHandler)) {
    if (target is RenderSemanticsGestureHandler &&
        target.onVerticalDragUpdate != null) {
      // Keep normal child-first arbitration for a draggable control inside
      // the scrollable. Raw render-object controls use the explicit region.
      return const SwipeBackHitTest(enabled: true);
    }
  }

  // The route may claim an intentional downward movement before Scrollable's
  // recognizer receives it; otherwise the child wins even at the top boundary.
  return const SwipeBackHitTest(enabled: true, claimDismissGesture: true);
}
