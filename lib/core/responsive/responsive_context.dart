import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'app_breakpoints.dart';

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  double get shortestSide => screenSize.shortestSide;

  AppDeviceClass get deviceClass {
    return AppBreakpoints.classify(screenWidth);
  }

  bool get isCompact => deviceClass == AppDeviceClass.compact;
  bool get isMedium => deviceClass == AppDeviceClass.medium;
  bool get isExpanded => deviceClass == AppDeviceClass.expanded;

  double get _scale {
    final scale = screenWidth / 390; // your design width

    if (shortestSide >= 600) {
      return math.min(scale, 1.18); // tablet cap
    }

    if (screenHeight < 700) {
      return math.min(scale, 1.0); // short phone protection
    }

    return scale.clamp(0.92, 1.08);
  }

  double get _textScale {
    final scale = screenWidth / 390;

    if (shortestSide >= 600) {
      return math.min(scale, 1.12);
    }

    if (screenHeight < 700) {
      return math.min(scale, 1.0);
    }

    return scale.clamp(0.92, 1.05);
  }

  /// Width / horizontal spacing
  double w(double value) => value * _scale;

  /// Bottom spacing that respects the system gesture area without stacking
  /// the design spacing on top of the full device inset.
  double bottomSafeSpacing(double value) =>
      math.max(w(value), MediaQuery.viewPaddingOf(this).bottom);

  /// Font size
  double sp(double value) => value * _textScale;

  /// Radius
  double r(double value) => value * _scale;
}
