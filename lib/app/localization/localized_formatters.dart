import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

const _compactNumberThreshold = 10000;

extension LocalizedDisplayFormatters on BuildContext {
  String formatCompactNumber(num value) {
    final locale = Localizations.localeOf(this);
    final localeTag = locale.toLanguageTag();
    if (value.abs() < _compactNumberThreshold) {
      return NumberFormat.decimalPattern(localeTag).format(value);
    }

    final compactValue = _truncateToCompactDecimal(value, locale.languageCode);
    final numberFormat = NumberFormat.compact(locale: localeTag)
      ..significantDigitsInUse = false
      ..maximumFractionDigits = 1;
    return numberFormat.format(compactValue);
  }

  String formatRelativeTime(DateTime dateTime, {DateTime? relativeTo}) {
    final l10n = AppLocalizations.of(this);
    final difference = (relativeTo ?? DateTime.now()).difference(
      dateTime.toLocal(),
    );
    if (difference.isNegative || difference.inMinutes < 1) {
      return l10n.relativeTimeNow;
    }
    if (difference.inHours < 1) {
      return l10n.relativeTimeMinutes(difference.inMinutes);
    }
    if (difference.inDays < 1) {
      return l10n.relativeTimeHours(difference.inHours);
    }
    if (difference.inDays < 7) {
      return l10n.relativeTimeDays(difference.inDays);
    }
    if (difference.inDays < 30) {
      return l10n.relativeTimeWeeks(difference.inDays ~/ 7);
    }
    if (difference.inDays < 365) {
      return l10n.relativeTimeMonths(difference.inDays ~/ 30);
    }
    return l10n.relativeTimeYears(difference.inDays ~/ 365);
  }

  String formatLocalTime(DateTime dateTime) {
    final locale = Localizations.localeOf(this);
    return DateFormat(
      _twelveHourTimePattern(locale),
      locale.toLanguageTag(),
    ).format(dateTime.toLocal());
  }

  String formatLocalMonthDay(DateTime dateTime) {
    final locale = Localizations.localeOf(this).toLanguageTag();
    return DateFormat.MMMd(locale).format(dateTime.toLocal());
  }

  String formatLocalDate(DateTime dateTime) {
    final locale = Localizations.localeOf(this).toLanguageTag();
    return DateFormat.yMMMd(locale).format(dateTime.toLocal());
  }

  String formatLocalDateTime(DateTime dateTime) {
    final locale = Localizations.localeOf(this);
    return DateFormat.yMMMd(
      locale.toLanguageTag(),
    ).addPattern(_twelveHourTimePattern(locale)).format(dateTime.toLocal());
  }
}

String _twelveHourTimePattern(Locale locale) =>
    locale.languageCode == 'zh' ? 'a h:mm' : 'h:mm a';

num _truncateToCompactDecimal(num value, String languageCode) {
  final divisor = _compactDivisor(value.abs(), languageCode);
  final tenths = (value * 10) ~/ divisor;
  return tenths * divisor / 10;
}

int _compactDivisor(num absoluteValue, String languageCode) {
  // Chinese compact units group by 10,000; English and Indonesian use 1,000.
  if (languageCode == 'zh') {
    if (absoluteValue >= 1000000000000) return 1000000000000;
    if (absoluteValue >= 100000000) return 100000000;
    return 10000;
  }

  if (absoluteValue >= 1000000000000) return 1000000000000;
  if (absoluteValue >= 1000000000) return 1000000000;
  if (absoluteValue >= 1000000) return 1000000;
  return 1000;
}
