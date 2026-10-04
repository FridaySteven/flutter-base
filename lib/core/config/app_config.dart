enum AppUpdateType { optional, force }

/// Public, per-application settings. Never put credentials in Dart defines:
/// compiled application configuration can be extracted from the app binary.
final class AppConfig {
  const AppConfig({
    this.appName = 'Flutter Base',
    this.apiBaseUrl = '',
    this.internetProbeUrl = 'https://www.gstatic.com/generate_204',
    this.internetProbeExpectedStatusCode = 204,
    this.networkTimeout = const Duration(seconds: 20),
    this.uploadSendTimeout = const Duration(minutes: 90),
    this.uploadReceiveTimeout = const Duration(seconds: 60),
    this.enableNetworkLogging = false,
    this.enableInternetStatusBanner = true,
    this.enableAppUpdate = false,
    this.appUpdateType = AppUpdateType.optional,
    this.appUpdateAndroidId = '',
    this.appUpdateIosId = '',
    this.appUpdateStoreCountry = 'my',
    this.appUpdateTestVersion,
    this.defaultLocale = 'en',
  });

  /// Load with --dart-define-from-file=config/app.json on run/build commands.
  factory AppConfig.fromEnvironment() {
    const testVersion = String.fromEnvironment('APP_UPDATE_TEST_VERSION');
    const updateType = String.fromEnvironment(
      'APP_UPDATE_TYPE',
      defaultValue: 'optional',
    );
    return AppConfig(
      appName: const String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'Flutter Base',
      ),
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
      internetProbeUrl: const String.fromEnvironment(
        'INTERNET_PROBE_URL',
        defaultValue: 'https://www.gstatic.com/generate_204',
      ),
      internetProbeExpectedStatusCode: const int.fromEnvironment(
        'INTERNET_PROBE_EXPECTED_STATUS_CODE',
        defaultValue: 204,
      ),
      networkTimeout: const Duration(
        seconds: int.fromEnvironment(
          'NETWORK_TIMEOUT_SECONDS',
          defaultValue: 20,
        ),
      ),
      uploadSendTimeout: const Duration(
        seconds: int.fromEnvironment(
          'UPLOAD_SEND_TIMEOUT_SECONDS',
          defaultValue: 5400,
        ),
      ),
      uploadReceiveTimeout: const Duration(
        seconds: int.fromEnvironment(
          'UPLOAD_RECEIVE_TIMEOUT_SECONDS',
          defaultValue: 60,
        ),
      ),
      enableNetworkLogging: const bool.fromEnvironment(
        'ENABLE_NETWORK_LOGGING',
      ),
      enableInternetStatusBanner: const bool.fromEnvironment(
        'ENABLE_INTERNET_STATUS_BANNER',
        defaultValue: true,
      ),
      enableAppUpdate: const bool.fromEnvironment('ENABLE_APP_UPDATE'),
      appUpdateType: updateType == 'force'
          ? AppUpdateType.force
          : AppUpdateType.optional,
      appUpdateAndroidId: const String.fromEnvironment('APP_UPDATE_ANDROID_ID'),
      appUpdateIosId: const String.fromEnvironment('APP_UPDATE_IOS_ID'),
      appUpdateStoreCountry: const String.fromEnvironment(
        'APP_UPDATE_STORE_COUNTRY',
        defaultValue: 'my',
      ),
      appUpdateTestVersion: testVersion.isEmpty ? null : testVersion,
      defaultLocale: const String.fromEnvironment(
        'DEFAULT_LOCALE',
        defaultValue: 'en',
      ),
    );
  }

  final String appName;

  /// Empty until a backend is configured. Absolute request URLs still work.
  final String apiBaseUrl;

  /// Public reachability endpoint; relative paths resolve against [apiBaseUrl].
  /// Select an endpoint reachable in your app's target regions.
  final String internetProbeUrl;
  final int internetProbeExpectedStatusCode;

  /// Default connection, send, and receive timeout for ordinary requests.
  final Duration networkTimeout;

  /// Send timeout for multipart requests containing files.
  final Duration uploadSendTimeout;

  /// Receive timeout after a multipart file upload.
  final Duration uploadReceiveTimeout;

  final bool enableNetworkLogging;
  final bool enableInternetStatusBanner;
  final bool enableAppUpdate;
  final AppUpdateType appUpdateType;
  final String appUpdateAndroidId;
  final String appUpdateIosId;
  final String appUpdateStoreCountry;
  final String? appUpdateTestVersion;
  final String defaultLocale;
}
