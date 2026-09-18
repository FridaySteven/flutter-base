import 'package:flutter/material.dart';

final class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.value,
    required this.onChanged,
    this.size = 22,
    super.key,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) => Checkbox(
    value: value,
    onChanged: onChanged == null ? null : (value) => onChanged!(value ?? false),
  );
}
