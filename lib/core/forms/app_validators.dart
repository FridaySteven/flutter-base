import 'package:flutter/widgets.dart';

/// Composable form rules; callers supply localized messages and policy limits.
final class AppValidators {
  const AppValidators._();

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static FormFieldValidator<String> required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  /// Empty values are optional; combine with [required] when necessary.
  static FormFieldValidator<String> email(String message) => (value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || _emailPattern.hasMatch(text) ? null : message;
  };

  static FormFieldValidator<String> minLength(int length, String message) {
    assert(length >= 0);
    return (value) =>
        (value?.trim().characters.length ?? 0) < length ? message : null;
  }

  static FormFieldValidator<T> requiredValue<T>(String message) =>
      (value) => value == null ? message : null;

  static FormFieldValidator<List<T>> requiredSelection<T>(String message) =>
      (value) => value == null || value.isEmpty ? message : null;

  static FormFieldValidator<T> compose<T>(List<FormFieldValidator<T>> rules) =>
      (value) {
        for (final rule in rules) {
          final error = rule(value);
          if (error != null) return error;
        }
        return null;
      };
}
