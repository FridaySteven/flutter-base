import 'dart:async';

import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../app/theme/app_colors.dart';
import 'app_toastification.dart';

enum AppToastType { success, error }

final class AppToast {
  const AppToast._();

  static const _duplicateWindow = Duration(seconds: 2);
  static const _displayDuration = Duration(seconds: 2);

  static String? _lastToastKey;
  static DateTime? _lastShownAt;
  static ToastificationItem? _activeOverlayToast;
  static Object? _activeSnackBarToken;
  static ScaffoldMessengerState? _activeSnackBarMessenger;

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.success,
    String? description,
    bool showCloseButton = false,
  }) {
    if (_trackDuplicate(message, type, description)) return;

    _showSnackBar(
      context,
      message,
      type: type,
      description: description,
      showCloseButton: showCloseButton,
    );
  }

  static void _showSnackBar(
    BuildContext context,
    String message, {
    required AppToastType type,
    required String? description,
    required bool showCloseButton,
  }) {
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      _showOverlayToast(
        context,
        message,
        type: type,
        description: description,
        showCloseButton: showCloseButton,
      );
      return;
    }

    _dismissActiveOverlayToast(showRemoveAnimation: true);
    _dismissActiveSnackBar();
    messenger.clearSnackBars();
    final snackBarToken = Object();
    final controller = messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        duration: _displayDuration,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        padding: EdgeInsets.zero,
        content: Align(
          alignment: Alignment.bottomCenter,
          child: AppToastContent(
            message: message,
            type: type,
            description: description,
            showCloseButton: showCloseButton,
            onClose: () => _dismissSnackBar(snackBarToken),
          ),
        ),
      ),
    );
    _activeSnackBarToken = snackBarToken;
    _activeSnackBarMessenger = messenger;
    unawaited(
      controller.closed.then((_) {
        if (identical(_activeSnackBarToken, snackBarToken)) {
          _activeSnackBarToken = null;
          _activeSnackBarMessenger = null;
        }
      }),
    );
  }

  static void showOverlay(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.success,
    String? description,
    bool showCloseButton = false,
  }) {
    if (_trackDuplicate(message, type, description)) return;

    _showOverlayToast(
      context,
      message,
      type: type,
      description: description,
      showCloseButton: showCloseButton,
    );
  }

  static void _showOverlayToast(
    BuildContext context,
    String message, {
    required AppToastType type,
    required String? description,
    required bool showCloseButton,
  }) {
    if (!context.mounted) return;

    _dismissActiveSnackBar();
    _dismissActiveOverlayToast(showRemoveAnimation: false);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final callbacks = ToastificationCallbacks(
      onAutoCompleteCompleted: _clearActiveOverlayToast,
      onDismissed: _clearActiveOverlayToast,
    );
    _activeOverlayToast = toastification.showCustom(
      context: context,
      overlayState: overlay,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: _displayDuration,
      callbacks: callbacks,
      builder: (context, item) {
        final viewPadding = MediaQuery.viewPaddingOf(context);
        final viewInsets = MediaQuery.viewInsetsOf(context);
        final keyboardDelta = viewInsets.bottom > viewPadding.bottom
            ? viewInsets.bottom - viewPadding.bottom
            : 0.0;
        return BuiltInContainer(
          item: item,
          margin: EdgeInsets.fromLTRB(16, 0, 16, 12 + keyboardDelta),
          closeOnClick: false,
          pauseOnHover: true,
          dragToClose: true,
          dismissDirection: DismissDirection.horizontal,
          callbacks: callbacks,
          child: Material(
            color: Colors.transparent,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppToastContent(
                message: message,
                type: type,
                description: description,
                showCloseButton: showCloseButton,
                onClose: () => _dismissOverlayToast(item),
              ),
            ),
          ),
        );
      },
    );
  }

  static void _dismissActiveSnackBar() {
    final activeSnackBarToken = _activeSnackBarToken;
    final activeMessenger = _activeSnackBarMessenger;
    _activeSnackBarToken = null;
    _activeSnackBarMessenger = null;
    if (activeSnackBarToken == null) return;

    if (activeMessenger?.mounted ?? false) {
      activeMessenger!.clearSnackBars();
    }
  }

  static void _dismissSnackBar(Object snackBarToken) {
    if (!identical(_activeSnackBarToken, snackBarToken)) return;

    final activeMessenger = _activeSnackBarMessenger;
    _activeSnackBarToken = null;
    _activeSnackBarMessenger = null;
    if (activeMessenger?.mounted ?? false) {
      activeMessenger!.clearSnackBars();
    }
  }

  static void _dismissActiveOverlayToast({required bool showRemoveAnimation}) {
    final activeOverlayToast = _activeOverlayToast;
    _activeOverlayToast = null;
    if (activeOverlayToast != null) {
      dismissToastificationItemSafely(
        activeOverlayToast,
        showRemoveAnimation: showRemoveAnimation,
      );
    }
  }

  static void _dismissOverlayToast(ToastificationItem item) {
    _clearActiveOverlayToast(item);
    dismissToastificationItemSafely(item);
  }

  static void _clearActiveOverlayToast(ToastificationItem item) {
    if (identical(_activeOverlayToast, item)) _activeOverlayToast = null;
  }

  static bool _trackDuplicate(
    String message,
    AppToastType type,
    String? description,
  ) {
    final now = DateTime.now();
    final toastKey = '${type.name}|$message|${description ?? ''}';

    if (_isDuplicate(toastKey, now)) return true;

    _lastToastKey = toastKey;
    _lastShownAt = now;
    return false;
  }

  static bool _isDuplicate(String toastKey, DateTime now) {
    final lastShownAt = _lastShownAt;
    return _lastToastKey == toastKey &&
        lastShownAt != null &&
        now.difference(lastShownAt) < _duplicateWindow;
  }

  @visibleForTesting
  static void resetForTesting() {
    _dismissActiveSnackBar();
    _dismissActiveOverlayToast(showRemoveAnimation: true);
    _lastToastKey = null;
    _lastShownAt = null;
  }
}

final class AppToastContent extends StatelessWidget {
  const AppToastContent({
    required this.message,
    this.type = AppToastType.success,
    this.description,
    this.showCloseButton = false,
    this.onClose,
    super.key,
  });

  final String message;
  final AppToastType type;
  final String? description;
  final bool showCloseButton;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final description = this.description;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 34,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Opacity(
          opacity: 0.9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF14100E),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x1AFFFFFF)),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 18, 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ToastStatusIcon(type: type),
                    const SizedBox(width: 11),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  height: 1.34,
                                ),
                          ),
                          if (description != null) ...[
                            Text(
                              description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.68),
                                    fontSize: 12.5,
                                    height: 1.3,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (showCloseButton) ...[
                      const SizedBox(width: 16),
                      Semantics(
                        button: true,
                        label: MaterialLocalizations.of(
                          context,
                        ).closeButtonLabel,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onClose,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.62),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ToastStatusIcon extends StatelessWidget {
  const _ToastStatusIcon({required this.type});

  final AppToastType type;

  @override
  Widget build(BuildContext context) {
    final isSuccess = type == AppToastType.success;

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSuccess ? null : AppColors.destructive,
        gradient: isSuccess
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.appGradient,
              )
            : null,
      ),
      child: SizedBox.square(
        dimension: 30,
        child: Center(
          child: Icon(
            isSuccess ? Icons.check : Icons.close,
            size: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
