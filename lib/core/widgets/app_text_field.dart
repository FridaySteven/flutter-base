import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_spacing.dart';

/// A themed field with optional search clearing or password visibility.
/// [height] is a minimum: text scaling and validation messages can grow it.
final class AppTextField extends StatefulWidget {
  const AppTextField({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.helperText,
    this.hint,
    this.leading,
    this.trailing,
    this.prefix,
    this.obscureText = false,
    this.height = 54,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.validator,
    this.onSaved,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.inputFormatters,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.textCapitalization = TextCapitalization.none,
    this.showPasswordTooltip,
    this.hidePasswordTooltip,
    super.key,
  }) : assert(controller == null || initialValue == null),
       assert(!obscureText || maxLines == 1),
       _isSearch = false,
       clearTooltip = null;

  const AppTextField.search({
    required String this.hint,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.helperText,
    this.trailing,
    this.prefix,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.validator,
    this.onSaved,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.inputFormatters,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.clearTooltip,
    super.key,
  }) : assert(controller == null || initialValue == null),
       leading = const Icon(Icons.search),
       minLines = null,
       maxLines = 1,
       textCapitalization = TextCapitalization.none,
       obscureText = false,
       height = 46,
       showPasswordTooltip = null,
       hidePasswordTooltip = null,
       _isSearch = true;

  const AppTextField.password({
    required String this.hint,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.helperText,
    this.leading = const Icon(Icons.lock_outline),
    this.prefix,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.validator,
    this.onSaved,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.inputFormatters,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.showPasswordTooltip,
    this.hidePasswordTooltip,
    super.key,
  }) : assert(controller == null || initialValue == null),
       trailing = null,
       minLines = null,
       maxLines = 1,
       textCapitalization = TextCapitalization.none,
       obscureText = true,
       height = 54,
       clearTooltip = null,
       _isSearch = false;

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? label;
  final String? helperText;
  final String? hint;
  final Widget? leading;
  final Widget? trailing;
  final Widget? prefix;
  final bool obscureText;
  final double height;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final bool enabled;
  final bool readOnly;
  final TextCapitalization textCapitalization;
  final String? clearTooltip;
  final String? showPasswordTooltip;
  final String? hidePasswordTooltip;
  final bool _isSearch;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

final class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _ownedFocusNode = FocusNode();
  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode;
  late TextEditingController _controller;
  late bool _ownsController;
  late String _resetText;
  late bool _obscured;
  late bool _hasText;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _setController(
      widget.controller,
      initialValue: TextEditingValue(text: widget.initialValue ?? ''),
    );
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
    if (oldWidget.controller != widget.controller) {
      final previousValue = _controller.value;
      _controller.removeListener(_handleTextChanged);
      if (_ownsController) {
        // Let the descendant field detach its listeners before disposal.
        final previousController = _controller;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          previousController.dispose();
        });
      }
      _setController(widget.controller, initialValue: previousValue);
    } else if (_ownsController &&
        oldWidget.initialValue != widget.initialValue) {
      _resetText = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    if (_ownsController) _controller.dispose();
    _ownedFocusNode.dispose();
    super.dispose();
  }

  void _setController(
    TextEditingController? controller, {
    TextEditingValue? initialValue,
  }) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController.fromValue(initialValue);
    _resetText = widget.initialValue ?? _controller.text;
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    final hasText = _controller.text.isNotEmpty;
    if (_hasText == hasText) return;
    _hasText = hasText;
    if (widget._isSearch && mounted) setState(() {});
  }

  void _clearSearch() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.height),
      child: _AppControlledTextFormField(
        controller: _controller,
        initialValue: _resetText,
        validator: widget.validator,
        onSaved: widget.onSaved,
        onChanged: widget.onChanged,
        autovalidateMode: widget.autovalidateMode,
        forceErrorText: widget.errorText?.isNotEmpty == true
            ? widget.errorText
            : null,
        enabled: widget.enabled,
        builder: (field) => TextField(
          focusNode: _focusNode,
          controller: _controller,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          maxLength: widget.maxLength,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          textCapitalization: widget.textCapitalization,
          autocorrect: false,
          enableSuggestions: !widget.obscureText,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onTapOutside: (_) => _focusNode.unfocus(),
          decoration: InputDecoration(
            hintText: widget.hint,
            labelText: widget.label,
            helperText: widget.helperText,
            errorText: field.errorText,
            errorMaxLines: 3,
            helperMaxLines: 3,
            prefixIcon: _prefixIcon,
            suffixIcon: _suffixIcon(context),
          ),
        ),
      ),
    );
  }

  Widget? get _prefixIcon {
    if (widget.leading == null && widget.prefix == null) return null;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?widget.leading,
          if (widget.leading != null && widget.prefix != null)
            const SizedBox(width: AppSpacing.sm),
          ?widget.prefix,
        ],
      ),
    );
  }

  Widget? _suffixIcon(BuildContext context) {
    if (widget.obscureText) {
      final l10n = AppLocalizations.of(context);
      return IconButton(
        onPressed: widget.enabled
            ? () => setState(() => _obscured = !_obscured)
            : null,
        tooltip: _obscured
            ? widget.showPasswordTooltip ?? l10n.appTextFieldShowPassword
            : widget.hidePasswordTooltip ?? l10n.appTextFieldHidePassword,
        constraints: const BoxConstraints(
          minWidth: kMinInteractiveDimension,
          minHeight: kMinInteractiveDimension,
        ),
        visualDensity: VisualDensity.standard,
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      );
    }

    final suffixes = <Widget>[
      if (widget._isSearch && _hasText)
        IconButton(
          onPressed: widget.enabled && !widget.readOnly ? _clearSearch : null,
          tooltip:
              widget.clearTooltip ??
              MaterialLocalizations.of(context).deleteButtonTooltip,
          constraints: const BoxConstraints(
            minWidth: kMinInteractiveDimension,
            minHeight: kMinInteractiveDimension,
          ),
          visualDensity: VisualDensity.standard,
          icon: const Icon(Icons.close_rounded),
        ),
      ?widget.trailing,
    ];
    if (suffixes.isEmpty) return null;
    if (suffixes.length == 1) return suffixes.single;
    return Row(mainAxisSize: MainAxisSize.min, children: suffixes);
  }
}

/// Keeps the reset baseline independent of controller text on widget rebuilds.
final class _AppControlledTextFormField extends FormField<String> {
  const _AppControlledTextFormField({
    required this.controller,
    required super.initialValue,
    required super.builder,
    this.onChanged,
    super.validator,
    super.onSaved,
    super.forceErrorText,
    super.enabled,
    super.autovalidateMode,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _AppControlledTextFormFieldState();
}

final class _AppControlledTextFormFieldState extends FormFieldState<String> {
  bool _resetting = false;

  _AppControlledTextFormField get _field =>
      widget as _AppControlledTextFormField;

  @override
  void initState() {
    super.initState();
    setValue(_field.controller.text);
    _field.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _AppControlledTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != _field.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      _field.controller.addListener(_handleControllerChanged);
      setValue(_field.controller.text);
    }
  }

  @override
  void dispose() {
    _field.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_field.controller.text != (value ?? '')) {
      _field.controller.value = TextEditingValue(text: value ?? '');
    }
  }

  @override
  void reset() {
    _resetting = true;
    try {
      _field.controller.value = TextEditingValue(
        text: widget.initialValue ?? '',
      );
      super.reset();
    } finally {
      _resetting = false;
    }
    _field.onChanged?.call(_field.controller.text);
  }

  void _handleControllerChanged() {
    if (!_resetting && _field.controller.text != value) {
      didChange(_field.controller.text);
    }
  }
}
