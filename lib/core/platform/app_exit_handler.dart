import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class AppExitHandler {
  Future<void> moveTaskToBack();
}

final class MethodChannelAppExitHandler implements AppExitHandler {
  const MethodChannelAppExitHandler();

  static const MethodChannel _channel = MethodChannel('app.lifecycle');

  @override
  Future<void> moveTaskToBack() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    await _channel.invokeMethod<void>('moveTaskToBack');
  }
}
