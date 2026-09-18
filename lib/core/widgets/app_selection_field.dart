import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_spacing.dart';
import '../forms/app_form_dialog_scope.dart';
import '../forms/app_picker_form_input.dart';
import 'app_text_field.dart';

@immutable
final class AppSelectionOption<T> {
  const AppSelectionOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final T value;
  final String label;
  final String? subtitle;
}

/// A single choice that participates in Form validation, saving, and resetting.
/// Option values must be unique and use stable equality.
final class AppSelectionField<T> extends FormField<T> {
  AppSelectionField({
    required String label,
    required List<AppSelectionOption<T>> options,
    ValueChanged<T?>? onChanged,
    String? helperText,
    bool searchable = true,
    bool allowClear = false,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.forceErrorText,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
    super.key,
  }) : assert(
         options.map((option) => option.value).toSet().length == options.length,
       ),
       super(
         onReset: () => onChanged?.call(initialValue),
         builder: (field) {
           final selected = options.where((item) => item.value == field.value);
           final text = selected.isEmpty ? '' : selected.first.label;
           return AppPickerFormInput(
             label: label,
             text: text,
             helperText: helperText,
             errorText: field.errorText,
             enabled: enabled,
             onClear: allowClear && field.value != null
                 ? () {
                     field.didChange(null);
                     onChanged?.call(null);
                   }
                 : null,
             onTap: () async {
               final result = await _showSelection<T>(
                 context: field.context,
                 title: label,
                 options: options,
                 selected: [if (field.value != null) field.value as T],
                 multiple: false,
                 searchable: searchable,
               );
               if (!field.mounted ||
                   !field.widget.enabled ||
                   result == null ||
                   result.isEmpty) {
                 return;
               }
               field.didChange(result.first);
               onChanged?.call(result.first);
             },
           );
         },
       );
}

/// A multi-choice field. The dialog edits a draft until the user confirms it.
final class AppMultiSelectionField<T> extends FormField<List<T>> {
  AppMultiSelectionField({
    required String label,
    required List<AppSelectionOption<T>> options,
    ValueChanged<List<T>>? onChanged,
    String? helperText,
    bool searchable = true,
    bool allowClear = true,
    List<T> initialValue = const [],
    super.validator,
    super.onSaved,
    super.forceErrorText,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
    super.key,
  }) : assert(
         options.map((option) => option.value).toSet().length == options.length,
       ),
       super(
         initialValue: List<T>.unmodifiable(initialValue),
         onReset: () => onChanged?.call(List<T>.unmodifiable(initialValue)),
         builder: (field) {
           final values = field.value ?? <T>[];
           final text = options
               .where((option) => values.contains(option.value))
               .map((option) => option.label)
               .join(', ');
           return AppPickerFormInput(
             label: label,
             text: text,
             helperText: helperText,
             errorText: field.errorText,
             enabled: enabled,
             onClear: allowClear && values.isNotEmpty
                 ? () {
                     final empty = List<T>.unmodifiable(<T>[]);
                     field.didChange(empty);
                     onChanged?.call(empty);
                   }
                 : null,
             onTap: () async {
               final result = await _showSelection<T>(
                 context: field.context,
                 title: label,
                 options: options,
                 selected: values,
                 multiple: true,
                 searchable: searchable,
               );
               if (!field.mounted || !field.widget.enabled || result == null) {
                 return;
               }
               field.didChange(result);
               onChanged?.call(result);
             },
           );
         },
       );
}

Future<List<T>?> _showSelection<T>({
  required BuildContext context,
  required String title,
  required List<AppSelectionOption<T>> options,
  required List<T> selected,
  required bool multiple,
  required bool searchable,
}) => showDialog<List<T>>(
  context: context,
  builder: (dialogContext) => appFormDialogScope(
    sourceContext: context,
    dialogContext: dialogContext,
    child: _SelectionDialog<T>(
      title: title,
      options: options,
      selected: selected,
      multiple: multiple,
      searchable: searchable,
    ),
  ),
);

final class _SelectionDialog<T> extends StatefulWidget {
  const _SelectionDialog({
    required this.title,
    required this.options,
    required this.selected,
    required this.multiple,
    required this.searchable,
  });

  final String title;
  final List<AppSelectionOption<T>> options;
  final List<T> selected;
  final bool multiple;
  final bool searchable;

  @override
  State<_SelectionDialog<T>> createState() => _SelectionDialogState<T>();
}

final class _SelectionDialogState<T> extends State<_SelectionDialog<T>> {
  late final _selected = widget.selected.toSet();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = widget.options
        .where((option) {
          final query = _query.trim().toLowerCase();
          return option.label.toLowerCase().contains(query) ||
              (option.subtitle?.toLowerCase().contains(query) ?? false);
        })
        .toList(growable: false);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 440,
        height: math.min(420, MediaQuery.sizeOf(context).height * 0.5),
        child: Column(
          children: [
            if (widget.searchable) ...[
              AppTextField.search(
                hint: l10n.appSelectionSearch,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Expanded(
              child: options.isEmpty
                  ? Center(child: Text(l10n.appSelectionNoResults))
                  : ListView.builder(
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options[index];
                        final selected = _selected.contains(option.value);
                        if (widget.multiple) {
                          return CheckboxListTile(
                            title: Text(option.label),
                            subtitle: option.subtitle == null
                                ? null
                                : Text(option.subtitle!),
                            value: selected,
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (checked) => setState(() {
                              if (checked ?? false) {
                                _selected.add(option.value);
                              } else {
                                _selected.remove(option.value);
                              }
                            }),
                          );
                        }
                        return ListTile(
                          title: Text(option.label),
                          subtitle: option.subtitle == null
                              ? null
                              : Text(option.subtitle!),
                          selected: selected,
                          trailing: selected ? const Icon(Icons.check) : null,
                          contentPadding: EdgeInsets.zero,
                          onTap: () =>
                              Navigator.of(context).pop([option.value]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        if (widget.multiple)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              List<T>.unmodifiable(
                widget.options
                    .where((option) => _selected.contains(option.value))
                    .map((option) => option.value),
              ),
            ),
            child: Text(l10n.appSelectionDone),
          ),
      ],
    );
  }
}
