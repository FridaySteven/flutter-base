import 'package:flutter/widgets.dart';
import 'package:toastification/toastification.dart';

void dismissToastificationItemSafely(
  ToastificationItem item, {
  bool showRemoveAnimation = true,
}) {
  item.stop();
  toastification.dismiss(item, showRemoveAnimation: showRemoveAnimation);

  // showCustom inserts on the next frame. Retry after that insertion so a
  // toast dismissed immediately after being shown cannot be left behind.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    toastification.dismiss(item);
  });
}
