import 'package:flutter/material.dart';

@immutable
final class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.success,
    required this.warning,
    required this.destructive,
  });
  final Color success;
  final Color warning;
  final Color destructive;

  @override
  AppThemeExtension copyWith({
    Color? success,
    Color? warning,
    Color? destructive,
  }) => AppThemeExtension(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    destructive: destructive ?? this.destructive,
  );

  @override
  AppThemeExtension lerp(covariant AppThemeExtension? other, double t) =>
      other == null
      ? this
      : AppThemeExtension(
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          destructive: Color.lerp(destructive, other.destructive, t)!,
        );
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get appColors =>
      Theme.of(this).extension<AppThemeExtension>()!;
}
