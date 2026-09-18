import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/app_preferences.dart';
import 'swipe_back_settings.dart';

/// Persists the device's navigation preference independently of its account.
final class SwipeBackCubit extends Cubit<SwipeBackStyle> {
  SwipeBackCubit(this._preferences)
    : super(_parseStyle(_preferences.swipeBackStyleName));

  final AppPreferences _preferences;
  Future<void> _pendingWrite = Future<void>.value();

  Future<void> setStyle(SwipeBackStyle style) {
    final write = _pendingWrite.then((_) async {
      await _preferences.setSwipeBackStyleName(style.name);
      if (!isClosed) emit(style);
    });
    // Keep selections in request order, while allowing later writes to proceed
    // after a failure. The caller still receives its own write's error.
    _pendingWrite = write.catchError((Object error, StackTrace stackTrace) {});
    return write;
  }

  static SwipeBackStyle _parseStyle(String? value) {
    return switch (value) {
      'interactive' => SwipeBackStyle.interactive,
      _ => SwipeBackStyle.standard,
    };
  }
}
