import 'package:flutter/material.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

import '../../app/theme/app_colors.dart';
import '../responsive/responsive_context.dart';

Future<T?> showAppPrimaryBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxHeightFactor = 0.55,
  EdgeInsetsGeometry? padding,
  Color? color,
  Color? barrierColor = AppColors.modalScrim,
  double topRadius = 0,
  bool useRootNavigator = false,
  bool barrierDismissible = true,
  bool swipeDismissible = true,
}) {
  final sheetMaxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );

  return showModalSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    swipeDismissible: swipeDismissible,
    swipeDismissSensitivity: const SwipeDismissSensitivity(
      minFlingVelocityRatio: 2,
      dismissalOffset: SheetOffset(0.75),
    ),
    builder: (_) => themes.wrap(
      Builder(
        builder: (sheetContext) => Sheet(
          initialOffset: const SheetOffset(1),
          snapGrid: const SheetSnapGrid.single(snap: SheetOffset(1)),
          physics: const ClampingSheetPhysics(),
          scrollConfiguration: const SheetScrollConfiguration(),
          decoration: MaterialSheetDecoration(
            size: SheetSize.stretch,
            color: color ?? Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.w(topRadius)),
            ),
            clipBehavior: Clip.antiAlias,
          ),
          child: AppPrimaryBottomSheet(
            maxHeight: sheetMaxHeight,
            padding: padding,
            child: builder(sheetContext),
          ),
        ),
      ),
    ),
  );
}

final class AppPrimaryBottomSheet extends StatelessWidget {
  const AppPrimaryBottomSheet({
    required this.child,
    required this.maxHeight,
    this.padding,
    super.key,
  });

  final Widget child;
  final double maxHeight;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final sheetMaxWidth = MediaQuery.sizeOf(context).width;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: sheetMaxWidth,
          maxHeight: maxHeight,
        ),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.fromLTRB(
                context.w(24),
                context.w(18),
                context.w(24),
                context.w(12),
              ),
          child: child,
        ),
      ),
    );
  }
}
