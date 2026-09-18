import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/services/app_version_update_service.dart';

final class NewVersionPlusAppVersionUpdateService
    implements AppVersionUpdateService {
  factory NewVersionPlusAppVersionUpdateService({
    required AppConfig config,
    required Logger logger,
  }) {
    return NewVersionPlusAppVersionUpdateService._(
      NewVersionPlus(
        androidId: config.appUpdateAndroidId,
        iOSId: config.appUpdateIosId,
        iOSAppStoreCountry: config.appUpdateStoreCountry,
        forceAppVersion: config.appUpdateTestVersion,
      ),
      logger,
      config.networkTimeout,
      config.enableAppUpdate &&
          !kIsWeb &&
          switch (defaultTargetPlatform) {
            TargetPlatform.android =>
              config.appUpdateAndroidId.trim().isNotEmpty,
            TargetPlatform.iOS => config.appUpdateIosId.trim().isNotEmpty,
            _ => false,
          },
    );
  }

  NewVersionPlusAppVersionUpdateService._(
    this._newVersionPlus,
    this._logger,
    this._networkTimeout,
    this._canCheck,
  );

  final NewVersionPlus _newVersionPlus;
  final Logger _logger;
  final Duration _networkTimeout;
  final bool _canCheck;

  @override
  Future<AppVersionUpdate?> checkForUpdate() async {
    if (!_canCheck) {
      _logger.i(
        'App update check skipped: disabled, unsupported platform or missing store ID.',
      );
      return null;
    }
    _logger.i('App update check started.');
    try {
      final status = await _newVersionPlus.getVersionStatus().timeout(
        _networkTimeout,
      );
      if (status == null) {
        _logger.i(
          'App update check finished: store version status is unavailable.',
        );
        return null;
      }

      _logger.i(
        'App update check finished: local=${status.localVersion}, '
        'store=${status.storeVersion}, canUpdate=${status.canUpdate}.',
      );
      if (!status.canUpdate) return null;

      return AppVersionUpdate(
        localVersion: status.localVersion,
        storeVersion: status.storeVersion,
        appStoreLink: status.appStoreLink,
      );
    } on Object catch (error, stackTrace) {
      _logger.w(
        'App update lookup failed; continuing without an update prompt.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<bool> openStore(AppVersionUpdate update) async {
    if (update.appStoreLink.trim().isEmpty) {
      _logger.w('Cannot open the app store because its link is empty.');
      return false;
    }

    try {
      final uri = Uri.tryParse(update.appStoreLink.trim());
      if (uri == null ||
          uri.host.isEmpty ||
          !const {'https', 'market', 'itms-apps'}.contains(uri.scheme)) {
        _logger.w('Cannot open the app store because its link is invalid.');
        return false;
      }
      // Launch directly: canLaunchUrl needs extra package-visibility queries
      // on Android and may return false even when the store URL can open.
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object catch (error, stackTrace) {
      _logger.w(
        'Failed to open the app store for an available update.',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
