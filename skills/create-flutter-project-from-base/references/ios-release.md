# iOS native setup and release preparation

Use in the new app on macOS with Xcode. Examples use `com.company.shop` / `com.company.shop.staging`; substitute this app's supplied iOS IDs and display names. Preserve its fresh Flutter scaffold and existing enabled integrations.

## 1. Align the deployment target and plugin lifecycle

The Aione release baseline targets **iOS 15.0**. Set the minimum on the Runner project, Runner target, RunnerTests, and every ordinary/flavor configuration. Raise it if enabled plugins require a higher minimum. If `AppFrameworkInfo.plist` contains `MinimumOSVersion`, keep it consistent; do not invent a second generated framework configuration.

Keep `flutter.config.enable-swift-package-manager: true` in `pubspec.yaml`, the `FlutterGeneratedPluginSwiftPackage` dependency, and Runner's **Run Prepare Flutter Framework Script** scheme pre-action. Flutter generates the package under `ios/Flutter/ephemeral/`; do not commit or hand-edit it to work around an incorrect minimum. Run Flutter configuration preparation after changing the project's target. See [Flutter SwiftPM deployment targets](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers#how-to-use-a-swift-package-manager-flutter-plugin-that-requires-a-higher-os-version).

Retain `AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate`, `GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)` in `didInitializeImplicitFlutterEngine`, and `SceneDelegate: FlutterSceneDelegate`. Keep the corresponding scene manifest in `Info.plist`. Preserve the generated Keychain entitlement file and `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements` on every Runner configuration. Provider/push/media changes must accompany their actual enabled plugins; an older product's delegate or entitlements are not a starter template.

## 2. Create all flavor configurations and shared schemes

Open `ios/Runner.xcworkspace`. In **Runner project → Info → Configurations**, duplicate Debug/Profile/Release for both flavors, including corresponding target/test configurations. Keep the ordinary three configurations too.

| Runner configuration | Flutter base xcconfig | CocoaPods suffix | Bundle ID / display name |
| --- | --- | --- | --- |
| `Debug` | `Flutter/Debug.xcconfig` | `debug` | Production |
| `Profile` | `Flutter/Profile.xcconfig` | `profile` | Production |
| `Release` | `Flutter/Release.xcconfig` | `release` | Production |
| `Debug-staging` | `Flutter/Debug-staging.xcconfig` | `debug-staging` | Staging |
| `Profile-staging` | `Flutter/Profile-staging.xcconfig` | `profile-staging` | Staging |
| `Release-staging` | `Flutter/Release-staging.xcconfig` | `release-staging` | Staging |
| `Debug-production` | `Flutter/Debug-production.xcconfig` | `debug-production` | Production |
| `Profile-production` | `Flutter/Profile-production.xcconfig` | `profile-production` | Production |
| `Release-production` | `Flutter/Release-production.xcconfig` | `release-production` | Production |

For each Runner configuration, set `PRODUCT_BUNDLE_IDENTIFIER` to the intended production/staging ID and `APP_DISPLAY_NAME` to `Shop App` / `Shop App Staging`. Give RunnerTests its corresponding unique `.RunnerTests` ID. Set **both** `CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist` to `$(APP_DISPLAY_NAME)`. Keep Flutter-derived version/build values in the plist.

Create each xcconfig from the table and assign it as that Runner configuration's base in Xcode. For example, `ios/Flutter/Debug-staging.xcconfig` contains:

```xcconfig
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug-staging.xcconfig"
#include "Generated.xcconfig"
#include? "Signing.xcconfig"
```

Use the table's exact CocoaPods suffix in each of the nine files, including the **profile** files. A Profile-staging configuration pointing to plain Release.xcconfig does not select `Pods-Runner.profile-staging.xcconfig`. These flavor-specific Flutter files fix that ambiguity. Do not base Runner directly on the Pods file and lose Flutter's generated settings. If there is no CocoaPods integration, the optional Pods include may be omitted; keep `Generated.xcconfig` and the optional local signing include.

Duplicate the shared **Runner** scheme to shared lowercase **staging** and **production** schemes. Keep Flutter's prepare pre-action, build references, LLDB initialization, and existing launch settings. Select the matching configurations:

| Scheme action | Staging | Production |
| --- | --- | --- |
| Run / Test / Analyze | `Debug-staging` | `Debug-production` |
| Profile | `Profile-staging` | `Profile-production` |
| Archive | `Release-staging` | `Release-production` |

Commit the shared scheme files under `ios/Runner.xcodeproj/xcshareddata/xcschemes/`. The generated Runner scheme disables Metal API validation for ordinary debugging; duplicates should retain that setting. Enable it when diagnosing Metal-specific behavior. For Profile/Release configurations, retain `DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym"`; Debug uses `dwarf`. See [Flutter iOS flavor setup](https://docs.flutter.dev/deployment/flavors-ios).

## 3. Keep CocoaPods aligned with SwiftPM

Some installed plugins still use CocoaPods. Retain an existing Podfile, or add one using the selected Flutter SDK/plugin integration if required. Keep its Flutter helper setup, plugin installation, and target structure. For this baseline, use `platform :ios, '15.0'` and the complete mapping:

```ruby
project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
  'Debug-staging' => :debug,
  'Profile-staging' => :release,
  'Release-staging' => :release,
  'Debug-production' => :debug,
  'Profile-production' => :release,
  'Release-production' => :release,
}
```

Keep `flutter_additional_ios_build_settings(target)` in the post-install hook. Raise lower pod targets to the selected app minimum, **without lowering a pod that already requires a higher target**. The Aione hook uses `Gem::Version` for comparison, disables bitcode, and retains `use_frameworks!`/the Flutter helper. Merge into the existing hook rather than creating a second one:

```ruby
ios_deployment_target = '15.0'
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      deployment_target = config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']
      if deployment_target.nil? ||
          Gem::Version.new(deployment_target) < Gem::Version.new(ios_deployment_target)
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = ios_deployment_target
      end
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
```

Run `fvm flutter pub get` from the app root, then `pod install` from `ios`. Commit `ios/Podfile.lock` and keep Pods, symlinks, and generated Flutter/SwiftPM files ignored. Confirm the generated `Pods-Runner.<suffix>.xcconfig` files match all nine includes.

## 4. Configure this app's Apple signing

Choose the new app's Apple Developer team in **Runner target → Signing & Capabilities**, or create tracked `ios/Flutter/Signing.xcconfig.example`:

```xcconfig
// Copy to ignored Signing.xcconfig and set this app's Apple Developer team.
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

Copy the example to the ignored `ios/Flutter/Signing.xcconfig` and replace the placeholder locally. Keep the optional include in all nine Flutter xcconfigs. An explicit per-target/per-configuration Xcode build setting can override an xcconfig value; resolve any conflicting inherited team setting before archiving.

Use the team's existing signing/provisioning workflow for both intended bundle IDs. New Apple account registrations, certificates, and store listings are separate external actions; do not create or reuse another product's registrations merely to finish a local scaffold. Preserve Keychain capabilities; add APNs, Apple sign-in, associated domains, or media privacy strings only with their corresponding features.

## 5. Copy the portable release helpers

From this skill's assets, copy [prepare_release.sh](../assets/ios/prepare_release.sh) and [verify_distribution_app.sh](../assets/ios/verify_distribution_app.sh) into the new app's `ios/scripts/`. Resolve asset paths relative to the skill folder. Merge deliberately if destination scripts already exist. These helpers need a POSIX shell and Python 3; verification additionally uses macOS `codesign`, `security`, and `PlistBuddy`.

The preparation helper is for the staging/production setup above. Its `required_minimum` value is 15.0; update that constant alongside the project's target if a higher minimum is selected. It runs Flutter configuration preparation, then checks the generated SwiftPM minimum, selected flavor, version/build, and every supplied Dart define. It rejects stale/mismatched settings without printing define values.

The distribution helper requires the expected bundle ID explicitly and accepts an optional expected Apple team ID. It does not carry Aione's IDs into the new app. It checks the exported `.app` signature, profile/entitlement identifiers, matching signing team, expiration, disabled development debugging, and App Store profile type. It is for App Store exports; development/ad hoc/enterprise exports use different profile criteria.

## 6. Prepare, archive, and verify

From the new app root, prepare Flutter's generated settings before an Xcode GUI archive:

```sh
sh ios/scripts/prepare_release.sh production
open ios/Runner.xcworkspace
```

Select **production**, a generic iOS device, then **Product → Archive**. For staging, prepare `staging` and choose its scheme. Repeat preparation after changing dependencies, environment, target, or version. This runs `fvm flutter build ios --config-only --release --no-codesign` with the matching flavor/defines; preparation alone neither compiles a release nor produces a signed archive.

After signing is configured, a CLI archive/IPA export uses:

```sh
fvm flutter build ipa --release --flavor production \
  --dart-define-from-file=config/production.json
```

For a compilation check without Apple signing:

```sh
fvm flutter build ios --release --no-codesign --flavor production \
  --dart-define-from-file=config/production.json
```

Use the matching staging arguments to check that flavor. An unsigned build proves compilation, not provisioning or store export. See [Flutter iOS release](https://docs.flutter.dev/deployment/ios#create-an-app-bundle).

Extract the exported IPA into a temporary directory and inspect its actual `Payload/<app>.app`, rather than the unsigned build folder. Example verification after replacing the expected identity/team:

```sh
sh ios/scripts/verify_distribution_app.sh \
  /path/to/Payload/Runner.app com.company.shop YOUR_TEAM_ID
```

The bundle ID must be the staging ID for a staging export. Check archive dSYMs, privacy reports against the app's actual SDKs/behavior, icons, version/build, and store metadata. Validate through Xcode Organizer and test the exported build on a physical device when release validation is requested. Submission/upload is a separate authorized action.

For full setup validation, inspect resolved Xcode settings for all six flavor configurations (for example with `xcodebuild -showBuildSettings`), compile both release flavors without signing, and check the helpers reject invalid flavors, stale generated configuration, wrong bundle IDs, and unsigned/non-store apps. Actual signing/export checks remain pending until this app has Apple credentials.

Record this workflow and actual results in the new app's `ios/RELEASE.md` and README. Never claim the new app inherits Aione's historical build/signing verification.
