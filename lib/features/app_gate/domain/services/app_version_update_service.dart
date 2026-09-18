final class AppVersionUpdate {
  const AppVersionUpdate({
    required this.localVersion,
    required this.storeVersion,
    required this.appStoreLink,
  });

  final String localVersion;
  final String storeVersion;
  final String appStoreLink;
}

abstract interface class AppVersionUpdateService {
  Future<AppVersionUpdate?> checkForUpdate();

  Future<bool> openStore(AppVersionUpdate update);
}
