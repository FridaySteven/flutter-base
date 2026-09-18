import 'package:flutter/material.dart';

final class AppColors {
  const AppColors._();

  static const primary = Color(0xFF3459A3);
  static const modalScrim = Color.fromRGBO(0, 0, 0, 0.68);
  static const appGradientStart = Color(0xFF6284C4);
  static const appGradientMiddle = Color(0xFF3459A3);
  static const appGradientEnd = Color(0xFF253F75);
  static const success = Color(0xFF5DD6B0);
  static const warning = Color(0xFFF4B740);
  static const destructive = Color(0xFFE84A4A);

  static const appGradient = [
    appGradientStart,
    appGradientMiddle,
    appGradientEnd,
  ];
}
