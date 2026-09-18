import 'package:flutter/material.dart';

enum AppButtonVariant { primary, outline, compact }

/// Shared button with theme-aware styling and a consistent loading state.
final class AppButton extends StatelessWidget {
  const AppButton({
    required this.variant,
    required this.onPressed,
    required this.label,
    this.icon,
    this.height,
    this.width,
    this.isLoading = false,
    this.borderRadius,
    this.style,
    this.autofocus = false,
    super.key,
  });
  const AppButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.width,
    this.isLoading = false,
    this.borderRadius,
    this.style,
    this.autofocus = false,
    super.key,
  }) : variant = AppButtonVariant.primary,
       height = 48;
  const AppButton.outline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.width,
    this.isLoading = false,
    this.borderRadius,
    this.style,
    this.autofocus = false,
    super.key,
  }) : variant = AppButtonVariant.outline,
       height = 48;
  const AppButton.compact({
    required this.label,
    required this.onPressed,
    this.icon,
    this.width,
    this.isLoading = false,
    this.borderRadius,
    this.style,
    this.autofocus = false,
    super.key,
  }) : variant = AppButtonVariant.compact,
       height = 48;

  final AppButtonVariant variant;
  final String label;
  final Object? icon;
  final VoidCallback? onPressed;
  final double? height;
  final double? width;
  final bool isLoading;
  final double? borderRadius;

  /// Optional overrides for semantic actions, such as destructive confirmation.
  final ButtonStyle? style;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading) ...[
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          if (icon is IconData)
            Icon(icon as IconData, size: 20)
          else if (icon is Widget)
            icon as Widget,
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final resolvedStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, height ?? 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      shape: borderRadius == null
          ? null
          : WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius!),
              ),
            ),
    ).merge(style);
    return SizedBox(
      width: width,
      child: switch (variant) {
        AppButtonVariant.outline => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: resolvedStyle,
          autofocus: autofocus,
          child: content,
        ),
        _ => FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: resolvedStyle,
          autofocus: autofocus,
          child: content,
        ),
      },
    );
  }
}
