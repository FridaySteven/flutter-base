# Flutter Base

A small, runnable Flutter foundation for creating independent Android and iOS apps. Start each app with a fresh Flutter native scaffold, then let the generator copy the reusable Dart code and apply the new app's identity.

The base uses **Flutter 3.44.9 through FVM** and is available under the [MIT license](LICENSE). New projects own their copied files; later changes to this base do not update existing apps automatically.

```sh
git clone https://github.com/FridaySteven/flutter-base.git
cd flutter-base
```

For a step-by-step guide with working folders, file locations, commands, and configuration examples for Android, Firebase, notification icons, and iOS, see [New project setup](NEW_PROJECT_SETUP.md).

## Included

- Store version checks with optional and forced update modes. Blank store targets disable checks for that platform.
- Internet connection monitoring, HTTP reachability checks, a no-internet banner, and retry handling.
- English (`en`), Indonesian (`id`), and Chinese (`zh`) localization, with a saved language choice.
- Light, dark, and system theme selection.
- iOS status-bar tap-to-top for the visible page or sheet, including nested tabs.
- Saved optional interactive swipe-back on Android/iOS, with shared gesture exclusions and a reusable switch. The option is off by default.
- Pull-to-refresh feedback, animated refresh tab labels, shared refresh requests, and manual refresh cooldowns.
- Reusable bottom-tab selection/reselection and nested-tab scroll-to-top helpers, plus Android double-back to background the app.
- Bloc/Cubit state management, GetIt dependency injection, AutoRoute navigation, Dio networking, storage abstractions, shared widgets, and error handling.
- A neutral example screen showing the shared settings and connection state.
- A component gallery with categorized examples of shared controls, forms, dialogs, media, navigation, and motion.
- Shared forms, selection fields, confirmation dialogs, media inputs, image viewing, and avatar display, with an interactive profile demo.
- Failed network images retry automatically, optionally on tap, and when the connection returns; their fallback stays visible until an image loads successfully.
- Separate configurable send/receive timeouts for multipart file uploads, while ordinary requests keep their shorter timeout.
- Camera, gallery, and document selection in this base's demo. Generated apps opt in to native media integration with `mediaEnabled`.

Product-specific data models, Firebase, provider authentication, messaging, realtime, uploads, advanced media editing/playback, KYC, wallet flows, product-specific native bridges, and previous branding are not included. Add integrations when the new app needs them. Networking does not prescribe a backend response envelope or business data model.

## Run the base

Install FVM and the platform's development tools, then run these commands from the base folder:

```powershell
fvm install
fvm flutter pub get
fvm flutter gen-l10n
fvm dart run build_runner build
fvm flutter analyze
fvm flutter run --dart-define-from-file=config/app.json
```

Choose an Android device/emulator, or an iOS device/simulator on macOS. Native builds need the corresponding toolchain; analysis alone does not validate native or device behavior.

The neutral configuration has no backend URL or store listing IDs. Internet checks use the configured public connectivity probe. Use an endpoint you control if your application requires a different reachability policy.

## Create a new project

Run the generator **from the base folder**, using its pinned FVM SDK. The generator is a Dart script, so the same workflow can be used on Windows or macOS with the appropriate path syntax.

### 1. Set the new app's details

Copy `tool/new_project.example.json` to a task-specific JSON file and edit it. For example:

```json
{
  "projectName": "shop_app",
  "displayName": "Shop App",
  "organization": "com.example",
  "androidApplicationId": "com.example.shop",
  "iosBundleId": "com.example.shop",
  "destination": "D:\\projects\\shop_app",
  "apiBaseUrl": "",
  "internetProbeUrl": "https://www.gstatic.com/generate_204",
  "expectedProbeStatusCode": 204,
  "updateAndroidId": "",
  "updateIosId": "",
  "storeCountry": "my",
  "defaultLocale": "en",
  "updateType": "optional",
  "mediaEnabled": false,
  "mediaPhotoLibraryUsageDescription": "",
  "mediaCameraUsageDescription": "",
  "mediaMicrophoneUsageDescription": ""
}
```

Replace the sample names and identifiers with your own. The destination must be an absolute path outside this base, its parent directory must exist, and the destination itself must not exist. On macOS, use a path such as `/Users/yourname/projects/shop_app`.

| Setting | Purpose |
| --- | --- |
| `projectName` | Required Dart package name, for example `shop_app`. The generator updates package imports. |
| `displayName` | Required user-facing app name applied to the app and native launchers. |
| `organization` | Required reverse-domain organization used for fresh Flutter scaffolding. |
| `androidApplicationId` | Required final Android application ID, independent of the Dart package name. |
| `iosBundleId` | Required final iOS bundle identifier. |
| `destination` | Required absolute path for the new, independent project. |
| `apiBaseUrl` | Optional HTTPS backend URL. An empty value leaves the demo without a configured backend. |
| `internetProbeUrl` | HTTPS endpoint used to verify internet reachability; defaults to the URL above. |
| `expectedProbeStatusCode` | Successful probe response code; defaults to `204`. Match this to your endpoint. |
| `updateAndroidId` | Android Play Store package ID for update checks. Empty disables Android store checks. |
| `updateIosId` | New app's numeric App Store ID or bundle ID. Empty disables iOS store checks. |
| `storeCountry` | Store lookup country, default `my`. Use the country for your app's listing. |
| `defaultLocale` | Initial locale before a saved selection: `en`, `id`, or `zh`; default `en`. |
| `updateType` | `optional` (default) or `force`. Applies when a store target is configured. |
| `mediaEnabled` | `false` (default) retains shared media widgets and presets without picker plugins. `true` includes camera/gallery/file selection and video metadata validation. This controls generated source, not runtime behavior. |
| `mediaPhotoLibraryUsageDescription` | Optional iOS photo-library explanation. Empty uses wording containing the new app's display name when media is enabled. |
| `mediaCameraUsageDescription` | Optional iOS camera explanation; same default behavior. |
| `mediaMicrophoneUsageDescription` | Optional iOS microphone explanation for captured videos; same default behavior. |

The generator accepts HTTPS API/probe URLs. If an app needs HTTP for local development, configure and review that app's native network security exceptions separately.

The store targets are separate from native IDs so an unpublished project does not accidentally check a sample store listing. Leave them blank until you configure the new app's listings.

### 2. Preview and generate

```powershell
fvm dart run tool/create_project.dart --help
fvm dart run tool/create_project.dart --config path/to/new_project.json --dry-run
fvm dart run tool/create_project.dart --config path/to/new_project.json
```

`--dry-run` validates the configuration and reports the intended work without changing the destination or invoking generation subprocesses. FVM/Dart may prepare their normal tooling caches before the script starts. Generation creates Android and iOS projects only; web and desktop platforms are outside this generator's current scope.

The generator:

1. Creates fresh Android and iOS native scaffolding with Flutter 3.44.9.
2. Copies the reusable Dart code, assets, localization/lint setup, FVM pin, and dependency manifest. The base lockfile is retained when media is enabled; otherwise media plugins/platform code are omitted and dependency resolution creates a new lockfile.
3. Replaces Dart package imports, applies display names and native IDs, and writes the new app's runtime configuration.
4. Resolves dependencies and generates localization and Dart code in the destination.
5. Runs analysis. It does not initialize Git, build the app, or run tests.

Generated Dart files are regenerated for the new package. Previous native folders, service files, signing credentials, caches, and product integrations are not copied.

With `mediaEnabled: true`, the generator retains `image_picker`, `file_selector`, and `video_player`, copies the platform adapter, and adds camera/photo-library/microphone explanations to the fresh iOS plist. The Android system picker integration needs no extra storage, camera, or microphone permissions. With media disabled, image display/viewing, avatars, shared fields, and presets remain available; selection controls report that picking is unavailable. Upload endpoints, permanent file storage, and server validation remain app-specific.

For the retained network and storage services, the generator adds Android `INTERNET` permission and `android:allowBackup="false"`. It also registers the `app.lifecycle` method channel in the fresh Android activity so double-back can call `moveTaskToBack(true)`. It creates iOS `Runner.entitlements` with `keychain-access-groups` and references it in the app's build configurations. Select the new app's signing team separately. These settings still require native/device validation for the new app.

If a step fails, the script exits with an error and retains the new folder for inspection. It does not roll back, delete, overwrite, or silently retry into that folder. Review the reported command and fix the partial project, or deliberately choose another destination.

### 3. Run the new app

From the **new project folder**:

```powershell
fvm flutter run --dart-define-from-file=config/app.json
```

The generated README includes that app's identity and setup commands. The app is independent; develop its features and configure its services there. The base remains reusable for the next project.

## App configuration

`config/app.json` supplies compile-time settings through `--dart-define-from-file`. `lib/core/config/app_config.dart` defines the supported keys and defaults. The generator translates its project JSON into this runtime format; the two files have different purposes.

Update `config/app.json` for the app's backend, connectivity probe, store targets, default language, and update mode. Its main keys are:

| Runtime key | Use |
| --- | --- |
| `APP_NAME`, `API_BASE_URL` | In-app name and optional backend endpoint. Native launcher names are applied separately during generation. |
| `INTERNET_PROBE_URL`, `INTERNET_PROBE_EXPECTED_STATUS_CODE` | Reachability endpoint and expected response. |
| `ENABLE_INTERNET_STATUS_BANNER` | Show or hide the connectivity banner. |
| `ENABLE_APP_UPDATE` | Master switch for store checks. Set `true` when enabling checks manually. |
| `APP_UPDATE_TYPE` | `optional` or `force`. |
| `APP_UPDATE_ANDROID_ID`, `APP_UPDATE_IOS_ID`, `APP_UPDATE_STORE_COUNTRY` | This app's store lookup targets and country. |
| `DEFAULT_LOCALE` | Initial language before the user saves a choice. |
| `NETWORK_TIMEOUT_SECONDS`, `ENABLE_NETWORK_LOGGING` | Request timeout and optional development logging. |
| `UPLOAD_SEND_TIMEOUT_SECONDS`, `UPLOAD_RECEIVE_TIMEOUT_SECONDS` | Multipart file upload send/receive timeouts; defaults to `5400` / `60` seconds. The connection timeout remains `NETWORK_TIMEOUT_SECONDS`. |

The generator enables the update master switch when a store target is supplied. If adding store IDs afterward, also enable `ENABLE_APP_UPDATE`. Restart/rebuild with the define file after changing it; hot reload is not a way to replace compile-time values. Saved language/theme choices override their initial defaults where applicable.

The upload interceptor applies to `FormData` containing files on both shared Dio clients. It preserves request-specific send/receive timeouts that differ from the ordinary default. Multipart forms without files and ordinary requests retain their normal timeouts. This does not add upload endpoints or a chunk-upload protocol.

`AppNetworkImage`, `AppImage`, and `AppAvatar` expose `enableTapRetry` (default `false`). Tap retry is disabled throughout the base so failed images do not consume parent actions. Developers can opt in with `enableTapRetry: true` for an image that should handle retry taps. Editable avatars always give `onEdit` precedence over tap retry. Automatic and connection-recovery retries remain enabled in either case.

Do not put private API keys, server credentials, signing passwords, or other secrets in either config file. Values compiled into a client application are accessible to its users.

## Code organization

| Location | Responsibility |
| --- | --- |
| `lib/app/` | App composition, dependency injection, routing, localization, and theme tokens/selection under `lib/app/theme/`. |
| `lib/core/` | Reusable configuration, networking, storage, connectivity, error handling, and shared widgets. |
| `lib/features/` | Home/settings example UI and app features. Store updates live under `lib/features/app_gate/` with data/domain/presentation layers. |
| `lib/l10n/` | Translation source files; generated localization goes under `lib/app/localization/generated/`. |
| `assets/` | Reusable assets declared in `pubspec.yaml`. |
| `config/app.json` | Public settings passed to the running app at compilation. |
| `tool/` | New-project generator and its input example. |
| `skills/create-flutter-project-from-base/` | Portable AI instructions for using the generator. |

Keep backend response mapping and business entities in the new app's feature layers. Reuse shared widgets and tokens, and keep asset declarations and localization messages synchronized with their source files.

## Reuse navigation and refresh interactions

The starter keeps Home and a pushed Settings page. Home pulls to refresh the connection and uses Android double-back; Settings saves the interactive swipe-back preference. `BaseApp` installs the status-bar host once above the navigator and provides gesture settings for every route. `AppRouter` builds AutoRoute pages through the Flutter Material route adapter so Settings, nested tab stacks, and directly pushed pages share `AppTheme`'s transition builders. Android/iOS Material routes use shared Cupertino-style transitions, including when the interactive option is off; the option enables the expanded finger-following gesture.

| Component | Use |
| --- | --- |
| `AppStatusBarScrollToTop` / `AppScrollToTopBoundary` | The host scrolls only visible eligible iOS content; use a boundary to pause handling during a custom transition. Keep one host for the app lifetime. |
| `SwipeBackGestureRegion` | Set `enabled: false` around horizontal controls that own their gestures. `AppSwitch` already does this. |
| `AppTabSwipeBackRegion` / `AppNestedTabView` | Allow route back-swiping from a settled first tab while preserving other tab swipes and retained scroll positions. Opt in with `allowSwipeBackFromFirstTab`. |
| `InteractiveSlidePushSession` / `InteractiveSlidePushRoute` | Optional finger-driven forward navigation for a feature that supplies its own gesture trigger. Use `InteractiveSlidePushSession.onCommit` to defer a navigation callback until release; cancellation leaves navigation unchanged. |
| `AppRefreshScrollView` | Use slivers, or `.builder` for an existing clamping scrollable. Its refresh Future must cover the work. |
| `AppPullRefreshIndicator` | Pass to the builder constructor's `pullIndicatorBuilder` for localized pull/release feedback. Position it below any fixed header. |
| `AppRefreshTabLabel` | Replace a tab's text with a spinner during refresh while preserving its label and layout. Set `showRefreshIndicator: false` on the scroll view when showing progress in the tab. |
| `RefreshOperation` / `ManualRefreshCooldown` | Join in-flight work and optionally throttle subsequent manual refreshes. Reset a cooldown on failed refreshes so retries stay available. |
| `AppTabShell` / `AppShellTabScope` | Supply your own registered child routes and navigation UI. Reselecting a root tab invokes its registered action; reselecting a deeper branch first returns it to its root. Android Back pops a branch, returns to the home tab, then requires two presses to background the app. |
| `AppNestedTabReselection` | Register a nested tab page with its shell index. Reselection scrolls the active body/header to the top, or refreshes if already at the top; other retained tabs keep their positions. |

See each component's Dart documentation for callbacks and setup. New apps receive these files through the generator. Product-specific feed behavior, data refreshes, and publishing flows belong in the new app.

## Add app-specific integrations

Each new app needs its own store registration, signing setup, and any required service registrations. The generator applies supplied app identifiers; it does not create store listings, Firebase projects, OAuth clients, signing keys, or publish releases.

Add Firebase, authentication providers, notifications, deep links, additional media capabilities, flavors, and other native integrations deliberately in the new project. Enable the built-in picker integration through generator settings when needed. Check Android and iOS setup together. Do not restore the old product's native files or reuse its service credentials.

## Use with an AI assistant

The portable skill is at `skills/create-flutter-project-from-base/SKILL.md`. Install its folder in your AI assistant's skill directory, or ask the assistant to read that file directly. For Codex, copy the folder to `$CODEX_HOME/skills/` (normally `~/.codex/skills/`) to make it discoverable.

Example request:

> Use `$create-flutter-project-from-base` to create Shop App from this base in `D:\projects\shop_app`. Use Dart package `shop_app`, organization `com.example`, Android ID and iOS bundle ID `com.example.shop`, and English by default. Keep store checks disabled until I provide the store targets.

The skill reads the current README and generator help, checks the supplied details, runs a dry-run, creates the project when authorized, and reports the actual validation results. It preserves the chosen destination and does not overwrite an existing project.

For a complete native setup or the same setup as Aione, the skill also includes [native flavors and development profiles](skills/create-flutter-project-from-base/references/native-setup.md), [Android keystore and release setup](skills/create-flutter-project-from-base/references/android-release.md), and [iOS signing and archive preparation](skills/create-flutter-project-from-base/references/ios-release.md), with portable iOS release scripts. These steps run in the new app after generation; the generator itself still creates the fresh scaffold without credentials or release builds. Replace the example identities and use the new app's own signing material.

## Routine maintenance

Use FVM from the project being changed. After localization or generated model/router changes, regenerate the relevant files and run analysis:

```powershell
fvm flutter gen-l10n
fvm dart run build_runner build
fvm flutter analyze
```

Builds and device testing are separate checks when needed. SDK upgrades are also separate work: this cleanup keeps the existing 3.44.9 pin. Bring useful fixes back into the base intentionally, and copy them into existing apps only after reviewing their local changes.

The October 4, 2026 sync reviewed `flutter_sople` staging changes from September 24 through October 3 (`50599ab..026a1c8`), preserving the earlier October 2 sync. The reusable changes covered by this review are:

| Source commit | Base behavior |
| --- | --- |
| `ec4f253` | Keep the revealed page stationary throughout an interactive swipe-back and its release animation. |
| `2fb1249` | Offer a commit-only gesture callback for apps that reuse an existing route; cancellation does not navigate. |
| `4d15623` | Give multipart file uploads configurable send/receive timeouts. |
| `f7d9187`, `306cd62`, `5b3d875` | Retry failed network images on recovery with a persistent fallback, bounded automatic retries, and optional tap retry (disabled by default). Already covered by the earlier sync. |
| `84153a1` | Enable generated resource values in the optional Android flavor setup example for AGP 9. |
| `7e0f174` | Disable text fields and their auxiliary controls together; already supported by the base's `AppTextField`. |
| `078e5c7` | Explicitly disable Metal API validation in the iOS Runner launch scheme, including newly generated apps. Enable it in Xcode when diagnosing Metal rendering issues. |

The base already uses AGP `9.0.1` and Gradle `9.1.0` from the reviewed Android update, and has no broad ProGuard keep rules to remove. No Android code change was needed. Sople-specific R8 rules, Sumsub adjustments, CocoaPods/iOS 15 settings, release identities, Shorebird registration, authentication/session coordination, account caches, notifications, chat, publishing/chunk-upload endpoints, feed caches, and patched media playback were not copied: their corresponding features and dependencies are absent from the base. The base retains its fresh native scaffold, Swift Package Manager setup, and neutral configuration. Image recovery uses Flutter's memory cache without adding Sople's disk-cache dependency. The adaptation also resets stale image-stream errors when the URL or decoded size changes, including after a late error that retained a successful frame.

## Validation scope

The October 2 sync passed localization/router generation and Flutter analysis in the base. The generator's dry-run passed, and a temporary app with `mediaEnabled: false` passed dependency resolution, code generation, and analysis. Its upload timeout configuration, copied shared fixes, optional-media omission, package imports, and native IDs were inspected. No native build, web build, test suite, or device validation was performed.

The October 4 sync passed `fvm flutter analyze` in the base and a generator dry-run. A newly generated app with `mediaEnabled: false` also passed dependency resolution, localization/router generation, and analysis. Both iOS schemes parsed successfully with Metal API validation disabled and their Debug/Profile/Release configurations preserved; the generated Android/iOS identities and absence of an inherited signing team were verified. Native builds and device behavior remain unvalidated.

## Contributing

Use [GitHub issues](https://github.com/FridaySteven/flutter-base/issues) to report a reproducible problem or discuss a proposed change. Include the Flutter version, platform, steps to reproduce, and relevant logs with private values removed. Keep contributions focused, reuse the existing components and localization, and run `fvm flutter analyze` before opening a pull request.

## License

The original project code is licensed under [MIT](LICENSE). Flutter-derived template material and launcher assets retain the [Flutter BSD notice](licenses/flutter-LICENSE.txt). Bundled fonts retain their own SIL Open Font License notices: [Geist](assets/fonts/Geist-OFL.txt) and [Noto Sans SC](assets/fonts/NotoSansSC-OFL.txt). Dependencies retain their respective licenses.

The generator preserves the base's MIT notice as `licenses/flutter-base-LICENSE.txt`, along with Flutter and font notices. Choose licensing for your own app code separately and retain the notices for the reused material.
