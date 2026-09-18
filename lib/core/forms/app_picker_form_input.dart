import 'package:flutter/material.dart';

/// Shared visual shell for picker-backed FormFields.
final class AppPickerFormInput extends StatefulWidget {
  const AppPickerFormInput({
    required this.label,
    required this.text,
    required this.enabled,
    required this.onTap,
    this.icon = Icons.expand_more,
    this.helperText,
    this.errorText,
    this.onClear,
    super.key,
  });

  final String label;
  final String text;
  final bool enabled;
  final Future<void> Function() onTap;
  final IconData icon;
  final String? helperText;
  final String? errorText;
  final VoidCallback? onClear;

  @override
  State<AppPickerFormInput> createState() => _AppPickerFormInputState();
}

final class _AppPickerFormInputState extends State<AppPickerFormInput> {
  bool _opening = false;

  bool get _enabled => widget.enabled && !_opening;

  Future<void> _open() async {
    if (!_enabled) return;
    setState(() => _opening = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: _enabled,
    child: InkWell(
      onTap: _enabled ? _open : null,
      child: InputDecorator(
        isEmpty: widget.text.isEmpty,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helperText,
          helperMaxLines: 3,
          errorText: widget.errorText,
          errorMaxLines: 3,
          enabled: _enabled,
          suffixIcon: widget.onClear == null
              ? Icon(widget.icon)
              : IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  onPressed: _enabled ? widget.onClear : null,
                  icon: const Icon(Icons.close),
                ),
        ),
        child: Text(widget.text, maxLines: 3, overflow: TextOverflow.ellipsis),
      ),
    ),
  );
}
