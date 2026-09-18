import 'package:flutter/material.dart';

/// Preserve locally previewed language and text size in routes on a navigator.
Widget appFormDialogScope({
  required BuildContext sourceContext,
  required BuildContext dialogContext,
  required Widget child,
}) => Localizations.override(
  context: sourceContext,
  child: MediaQuery(
    data: MediaQuery.of(
      dialogContext,
    ).copyWith(textScaler: MediaQuery.textScalerOf(sourceContext)),
    child: child,
  ),
);
