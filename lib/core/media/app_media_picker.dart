import 'app_media_file.dart';
import 'app_media_preset.dart';

enum AppMediaPickerFailure { unavailable, permissionDenied, busy, unreadable }

final class AppMediaPickerException implements Exception {
  const AppMediaPickerException(this.failure);
  final AppMediaPickerFailure failure;
}

abstract interface class AppMediaPicker {
  bool get isAvailable;
  bool get supportsRecovery;
  Set<AppMediaSource> get supportedSources;

  /// Cache Android's interrupted selection at startup without requesting access.
  Future<void> initialize();
  void clearRecoveredFiles();

  /// Empty results represent cancellation. They must not clear a staged value.
  Future<List<AppMediaFile>> pick({
    required AppMediaSource source,
    required AppMediaPreset preset,
  });

  Future<List<AppMediaFile>> recoverLostFiles({required AppMediaPreset preset});
}

final class UnavailableAppMediaPicker implements AppMediaPicker {
  const UnavailableAppMediaPicker();

  @override
  bool get isAvailable => false;
  @override
  bool get supportsRecovery => false;
  @override
  Set<AppMediaSource> get supportedSources => const {};

  @override
  Future<void> initialize() async {}
  @override
  void clearRecoveredFiles() {}

  @override
  Future<List<AppMediaFile>> pick({
    required AppMediaSource source,
    required AppMediaPreset preset,
  }) async =>
      throw const AppMediaPickerException(AppMediaPickerFailure.unavailable);

  @override
  Future<List<AppMediaFile>> recoverLostFiles({
    required AppMediaPreset preset,
  }) async => const [];
}
