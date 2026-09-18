import 'package:flutter/material.dart';

import '../forms/app_form_dialog_scope.dart';
import '../forms/app_picker_form_input.dart';

final class AppDateField extends FormField<DateTime> {
  AppDateField({
    required String label,
    required DateTime firstDate,
    required DateTime lastDate,
    ValueChanged<DateTime?>? onChanged,
    String? helperText,
    bool allowClear = false,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.forceErrorText,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
    super.key,
  }) : assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
       ),
       super(
         onReset: () => onChanged?.call(initialValue),
         builder: (field) => AppPickerFormInput(
           label: label,
           text: field.value == null
               ? ''
               : MaterialLocalizations.of(
                   field.context,
                 ).formatMediumDate(field.value!),
           enabled: enabled,
           helperText: helperText,
           errorText: field.errorText,
           icon: Icons.calendar_today_outlined,
           onClear: allowClear && field.value != null
               ? () {
                   field.didChange(null);
                   onChanged?.call(null);
                 }
               : null,
           onTap: () async {
             final first = DateUtils.dateOnly(firstDate);
             final last = DateUtils.dateOnly(lastDate);
             var initial = DateUtils.dateOnly(field.value ?? DateTime.now());
             if (initial.isBefore(first)) initial = first;
             if (initial.isAfter(last)) initial = last;
             final result = await showDatePicker(
               context: field.context,
               initialDate: initial,
               firstDate: first,
               lastDate: last,
               locale: Localizations.localeOf(field.context),
               builder: (context, child) => appFormDialogScope(
                 sourceContext: field.context,
                 dialogContext: context,
                 child: child!,
               ),
             );
             if (!field.mounted || !field.widget.enabled || result == null) {
               return;
             }
             field.didChange(result);
             onChanged?.call(result);
           },
         ),
       );
}

final class AppTimeField extends FormField<TimeOfDay> {
  AppTimeField({
    required String label,
    ValueChanged<TimeOfDay?>? onChanged,
    String? helperText,
    bool allowClear = false,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.forceErrorText,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
    super.key,
  }) : super(
         onReset: () => onChanged?.call(initialValue),
         builder: (field) => AppPickerFormInput(
           label: label,
           text: field.value?.format(field.context) ?? '',
           enabled: enabled,
           helperText: helperText,
           errorText: field.errorText,
           icon: Icons.schedule_outlined,
           onClear: allowClear && field.value != null
               ? () {
                   field.didChange(null);
                   onChanged?.call(null);
                 }
               : null,
           onTap: () async {
             final result = await showTimePicker(
               context: field.context,
               initialTime: field.value ?? TimeOfDay.now(),
               builder: (context, child) => appFormDialogScope(
                 sourceContext: field.context,
                 dialogContext: context,
                 child: child!,
               ),
             );
             if (!field.mounted || !field.widget.enabled || result == null) {
               return;
             }
             field.didChange(result);
             onChanged?.call(result);
           },
         ),
       );
}
