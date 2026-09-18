import 'package:flutter/widgets.dart';

/// The app-wide navigation gesture preference on Android and iOS.
enum SwipeBackStyle {
  /// Keeps the existing Cupertino transitions and edge-swipe behavior.
  standard,

  /// Allows finger-driven dismissal from suitable content across the page.
  interactive,
}

/// Makes the navigation preference available above every route's navigator.
class SwipeBackSettings extends InheritedWidget {
  const SwipeBackSettings({
    super.key,
    required this.style,
    required super.child,
  });

  final SwipeBackStyle style;

  static SwipeBackStyle of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<SwipeBackSettings>()
            ?.style ??
        SwipeBackStyle.standard;
  }

  @override
  bool updateShouldNotify(SwipeBackSettings oldWidget) =>
      style != oldWidget.style;
}
