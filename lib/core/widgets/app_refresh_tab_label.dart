import 'package:flutter/material.dart';

import '../responsive/responsive_context.dart';

/// Animates a tab's label into refresh progress while preserving its name.
///
/// Fits both intrinsic-width Material tabs and fixed-width tab buttons. The
/// label reserves its space while refreshing, so adjacent tabs do not move.
/// Text and progress inherit the tab's text color unless [indicatorColor] is set.
final class AppRefreshTabLabel extends StatefulWidget {
  const AppRefreshTabLabel({
    required this.label,
    required this.isRefreshing,
    this.indicatorColor,
    super.key,
  });

  final String label;
  final bool isRefreshing;
  final Color? indicatorColor;

  @override
  State<AppRefreshTabLabel> createState() => _AppRefreshTabLabelState();
}

final class _AppRefreshTabLabelState extends State<AppRefreshTabLabel>
    with WidgetsBindingObserver {
  late bool _platformReduceMotion;

  @override
  void initState() {
    super.initState();
    _platformReduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAccessibilityFeatures() {
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion;
    if (_platformReduceMotion == reduceMotion) return;
    setState(() => _platformReduceMotion = reduceMotion);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) || _platformReduceMotion;
    final indicatorSize = context.w(18);

    Widget buildLabel({Key? key}) => Text(
      widget.label,
      key: key,
      softWrap: false,
      overflow: TextOverflow.fade,
    );

    return Semantics(
      label: widget.label,
      value: widget.isRefreshing
          ? MaterialLocalizations.of(context).refreshIndicatorSemanticLabel
          : null,
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Reserve both sizes through the transition without requiring an
            // expanded parent (Material Tab can provide unbounded width).
            Opacity(opacity: 0, child: buildLabel()),
            SizedBox.square(dimension: indicatorSize),
            AnimatedSwitcher(
              key: ValueKey(reduceMotion),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: widget.isRefreshing
                  ? SizedBox.square(
                      key: const ValueKey(true),
                      dimension: indicatorSize,
                      child: CircularProgressIndicator(
                        // A static arc preserves feedback with reduced motion.
                        value: reduceMotion ? 0.75 : null,
                        color:
                            widget.indicatorColor ??
                            DefaultTextStyle.of(context).style.color,
                        strokeWidth: 2,
                      ),
                    )
                  : buildLabel(key: const ValueKey(false)),
            ),
          ],
        ),
      ),
    );
  }
}
