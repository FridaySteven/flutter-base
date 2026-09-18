import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/router/swipe_back_gesture_region.dart';

/// Lets a page's back gesture start over the first settled tab's content.
///
/// Other tabs keep their horizontal paging. The route captures eligibility on
/// pointer-down, so returning to the first tab requires a fresh swipe to pop.
class AppTabSwipeBackRegion extends StatelessWidget {
  const AppTabSwipeBackRegion({
    required this.controller,
    required this.child,
    super.key,
  });

  final TabController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([controller, controller.animation]),
    builder: (context, child) => SwipeBackGestureRegion(
      claimDismissGesture:
          !controller.indexIsChanging &&
          controller.index == 0 &&
          controller.offset.abs() < precisionErrorTolerance,
      child: child!,
    ),
    child: child,
  );
}
