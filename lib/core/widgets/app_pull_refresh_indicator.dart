import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../responsive/responsive_context.dart';

/// Shows pull progress and announces when releasing will start a refresh.
///
/// Use in `AppRefreshScrollView.builder`'s `pullIndicatorBuilder`. Alignment and
/// padding are relative to that viewport; include any fixed header or safe-area
/// inset in [padding] when the scrollable draws underneath it.
final class AppPullRefreshIndicator extends StatefulWidget {
  const AppPullRefreshIndicator({
    required this.progress,
    this.alignment = Alignment.topCenter,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  }) : assert(progress >= 0 && progress <= 1);

  final double progress;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;

  @override
  State<AppPullRefreshIndicator> createState() =>
      _AppPullRefreshIndicatorState();
}

final class _AppPullRefreshIndicatorState extends State<AppPullRefreshIndicator>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final armed = widget.progress >= 1;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .reduceMotion;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final l10n = AppLocalizations.of(context);
    final label = armed ? l10n.appReleaseToRefresh : l10n.appPullToRefresh;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: widget.padding,
      child: Align(
        alignment: widget.alignment,
        child: Semantics(
          liveRegion: true,
          label: label,
          child: ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(reduceMotion),
              tween: Tween(begin: 0, end: armed ? 1 : 0),
              duration: duration,
              curve: Curves.easeInOutCubic,
              builder: (context, readiness, child) {
                final color = Color.lerp(
                  colors.onInverseSurface,
                  colors.inversePrimary,
                  readiness,
                )!;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.inverseSurface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: color.withValues(alpha: 0.18 + 0.22 * readiness),
                    ),
                  ),
                  child: AnimatedSize(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w(AppSpacing.md),
                        vertical: context.w(AppSpacing.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            // A single small pop acknowledges the threshold.
                            scale: reduceMotion
                                ? 1
                                : 1 + 0.10 * math.sin(math.pi * readiness),
                            child: SizedBox.square(
                              dimension: context.w(10),
                              child: CircularProgressIndicator(
                                // Keep the ring tied directly to the finger.
                                value: widget.progress,
                                strokeWidth: 3,
                                color: color,
                                backgroundColor: colors.onInverseSurface
                                    .withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          SizedBox(width: context.w(AppSpacing.sm)),
                          Flexible(
                            child: Text(
                              label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onInverseSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
