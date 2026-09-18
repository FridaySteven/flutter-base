import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logger/logger.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../domain/services/app_version_update_service.dart';
import '../widgets/app_update_bottom_sheet.dart';

enum AppUpdatePromptLocation { home }

final class AppUpdatePromptCoordinator {
  AppUpdatePromptCoordinator({
    required AppConfig config,
    required AppPreferences preferences,
    required AppVersionUpdateService updateService,
    required Logger logger,
  }) : this._(config, preferences, updateService, logger);

  AppUpdatePromptCoordinator._(
    this._config,
    this._preferences,
    this._updateService,
    this._logger,
  );

  final AppConfig _config;
  final AppPreferences _preferences;
  final AppVersionUpdateService _updateService;
  final Logger _logger;

  Future<AppVersionUpdate?>? _checkFuture;
  AppVersionUpdate? _cachedUpdate;
  bool _hasCheckedThisForeground = false;
  Completer<void>? _presentationCompleter;
  int _foregroundCycle = 0;
  String? _handledOptionalVersionThisRun;

  void beginForegroundCycle() {
    _foregroundCycle += 1;
    _checkFuture = null;
    _cachedUpdate = null;
    _hasCheckedThisForeground = false;
  }

  /// Returns whether this update-prompt flow settled before the caller
  /// continues with another prompt.
  Future<bool> checkAndShow({
    required BuildContext context,
    required AppUpdatePromptLocation location,
    required bool Function() isStillEligible,
  }) async {
    if (!_config.enableAppUpdate) {
      _logger.i('App update check skipped: the feature is disabled.');
      return true;
    }
    final activePresentation = _presentationCompleter;
    if (activePresentation != null) {
      _logger.i('App update check waiting: a prompt is already showing.');
      await activePresentation.future;
      return true;
    }
    if (!isStillEligible()) {
      _logger.i(
        'App update check skipped: location=${location.name} is no longer '
        'eligible.',
      );
      return false;
    }

    _logger.i(
      'App update check requested: type=${_config.appUpdateType.name}, '
      'location=${location.name}.',
    );
    final requestCycle = _foregroundCycle;
    final update = await _resolveUpdate(requestCycle);
    if (requestCycle != _foregroundCycle ||
        !context.mounted ||
        !isStillEligible()) {
      return false;
    }
    if (update == null) return true;

    final presentationAfterCheck = _presentationCompleter;
    if (presentationAfterCheck != null) {
      await presentationAfterCheck.future;
      return true;
    }

    final dismissedVersion = _preferences.dismissedAppUpdateVersion;
    if (dismissedVersion != null && dismissedVersion != update.storeVersion) {
      await _clearDismissedVersion();
    }

    if (!context.mounted || !isStillEligible()) return false;

    if (_config.appUpdateType == AppUpdateType.optional) {
      if (dismissedVersion == update.storeVersion ||
          _handledOptionalVersionThisRun == update.storeVersion) {
        final reason = dismissedVersion == update.storeVersion
            ? 'saved do-not-show-again preference'
            : 'already handled in this app run';
        _logger.i(
          'App update prompt suppressed: store=${update.storeVersion}, '
          'reason=$reason.',
        );
        return true;
      }
    }

    final presentationBeforeShow = _presentationCompleter;
    if (presentationBeforeShow != null) {
      await presentationBeforeShow.future;
      return true;
    }

    _logger.i(
      'App update prompt showing: type=${_config.appUpdateType.name}, '
      'location=${location.name}, store=${update.storeVersion}.',
    );
    final presentationCompleter = Completer<void>();
    _presentationCompleter = presentationCompleter;
    try {
      final result = await showAppUpdateBottomSheet(
        context: context,
        update: update,
        type: _config.appUpdateType,
        onOpenStore: () => _updateService.openStore(update),
      );
      if (_config.appUpdateType == AppUpdateType.optional) {
        _handledOptionalVersionThisRun = update.storeVersion;
        _logger.i(
          'App update prompt handled for this app run: '
          'store=${update.storeVersion}.',
        );
        if (result.dontShowAgain) {
          await _setDismissedVersion(update.storeVersion);
        }
      }
    } on Object {
      // Update prompting is best-effort and must never block app navigation.
    } finally {
      if (identical(_presentationCompleter, presentationCompleter)) {
        _presentationCompleter = null;
      }
      if (!presentationCompleter.isCompleted) {
        presentationCompleter.complete();
      }
    }
    return true;
  }

  Future<AppVersionUpdate?> _resolveUpdate(int requestCycle) {
    if (_hasCheckedThisForeground) {
      return Future<AppVersionUpdate?>.value(_cachedUpdate);
    }

    final existingCheck = _checkFuture;
    if (existingCheck != null) return existingCheck;

    late final Future<AppVersionUpdate?> sharedCheck;
    sharedCheck = _updateService
        .checkForUpdate()
        .then((update) {
          if (requestCycle == _foregroundCycle) {
            _cachedUpdate = update;
            _hasCheckedThisForeground = true;
          }
          return update;
        })
        .catchError((Object _) => null)
        .whenComplete(() {
          if (identical(_checkFuture, sharedCheck)) {
            _checkFuture = null;
          }
        });
    _checkFuture = sharedCheck;
    return sharedCheck;
  }

  Future<void> _setDismissedVersion(String version) async {
    try {
      await _preferences.setDismissedAppUpdateVersion(version);
    } on Object {
      // A failed preference write should not affect the update flow.
    }
  }

  Future<void> _clearDismissedVersion() async {
    try {
      await _preferences.clearDismissedAppUpdateVersion();
    } on Object {
      // A failed preference clear should not affect the update flow.
    }
  }
}
