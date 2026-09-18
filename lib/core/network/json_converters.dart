bool? flexibleBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return switch (value?.toString().trim().toLowerCase()) {
    'true' || '1' || 'yes' => true,
    'false' || '0' || 'no' => false,
    _ => null,
  };
}

bool flexibleBoolValue(Object? value) => flexibleBool(value) ?? false;

int? flexibleInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

int flexibleIntValue(Object? value) => flexibleInt(value) ?? 0;

double? flexibleDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

double flexibleDoubleValue(Object? value) =>
    flexibleDouble(value) ??
    (throw FormatException('Expected a valid numeric value, got $value'));

DateTime? flexibleDateTime(Object? value) {
  if (value is DateTime) return value;
  return DateTime.tryParse(value?.toString() ?? '');
}

DateTime flexibleDateTimeValue(Object? value) =>
    flexibleDateTime(value) ??
    (throw FormatException('Expected a valid date-time value, got $value'));

Object? boolToJson(bool? value) => value;
Object? boolToFlagJson(bool? value) => value == null ? null : (value ? 1 : 0);
Object? intToJson(int? value) => value;
Object? doubleToJson(double? value) => value;
Object? dateTimeToJson(DateTime? value) => value?.toIso8601String();
