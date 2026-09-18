import 'package:flutter/material.dart';

import '../../app/router/swipe_back_gesture_region.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../responsive/responsive_context.dart';

/// The app's gradient switch, with tap and horizontal drag support.
final class AppSwitch extends StatefulWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

final class _AppSwitchState extends State<AppSwitch> {
  double _dragValue = 0;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onChanged != null;
    return SwipeBackGestureRegion(
      enabled: false,
      child: Semantics(
        toggled: widget.value,
        enabled: isInteractive,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isInteractive ? () => widget.onChanged!(!widget.value) : null,
          onHorizontalDragStart: isInteractive
              ? (_) => _dragValue = widget.value ? 1 : 0
              : null,
          onHorizontalDragUpdate: isInteractive
              ? (details) {
                  _dragValue =
                      (_dragValue + details.primaryDelta! / context.w(20))
                          .clamp(0.0, 1.0);
                }
              : null,
          onHorizontalDragEnd: isInteractive
              ? (_) {
                  final value = _dragValue >= 0.5;
                  if (value != widget.value) widget.onChanged?.call(value);
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: context.w(50),
            height: context.w(30),
            padding: EdgeInsets.all(context.w(3)),
            decoration: BoxDecoration(
              gradient: widget.value
                  ? const LinearGradient(colors: AppColors.appGradient)
                  : null,
              color: widget.value
                  ? null
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(context.r(AppRadius.pill)),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: widget.value
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x4D000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: SizedBox.square(dimension: context.w(24)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
