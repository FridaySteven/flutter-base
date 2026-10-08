# Native setup and development profiles

Use after the base generator has created the new Android/iOS app. This is the reusable setup established in Aione on 8 October 2026. The examples use **Shop App**, Dart package `shop_app`, and native ID `com.company.shop`; replace these with the selected new app's details. The Android and iOS production IDs may differ when the user supplies different IDs.

## 1. Keep the tested toolchain together

| Setting | Aione baseline | Location in the new app |
| --- | --- | --- |
| Flutter | 3.44.9 through FVM | `.fvmrc` |
| Android compile / target SDK | 36 / 36 | `android/app/build.gradle.kts` |
| Android minimum SDK | 24 | `android/app/build.gradle.kts` |
| Android NDK | `flutter.ndkVersion` | `android/app/build.gradle.kts` |
| Java source / target and Kotlin JVM target | 17 | `android/app/build.gradle.kts` |
| Android Gradle Plugin / Kotlin plugin | 9.0.1 / 2.3.20 | `android/settings.gradle.kts` |
| Gradle wrapper | 9.1.0 | `android/gradle/wrapper/gradle-wrapper.properties` |
| iOS minimum | 15.0 | Runner/project/test configurations and Podfile |
| iOS plugin integration | SwiftPM plus CocoaPods where needed | `pubspec.yaml`, Xcode project, Podfile |

Run `fvm install`, `fvm flutter pub get`, and `fvm flutter doctor -v` from the new app as needed. Keep the generator's Flutter/Android plugin ordering and Gradle compatibility flags. With this AGP 9 template, `android.newDsl=false` and `android.builtInKotlin=false` accompany the separate Kotlin plugin; do not remove them as an incidental cleanup. Java compilation targeting 17 does not mean the Gradle runtime must use JDK 17: use the compatible Java installation reported by Flutter doctor.

These are a tested combination, not a claim about the latest SDKs or current store requirements. Keep the app's already selected toolchain where applicable; a later Flutter/AGP/plugin upgrade needs its own compatibility review. See [Flutter Android build configuration](https://docs.flutter.dev/deployment/android#review-the-gradle-build-configuration).

## 2. Create independent environments

| Flavor | Display name | Android application ID / iOS bundle ID | Public defines |
| --- | --- | --- | --- |
| `staging` | Shop App Staging | `com.company.shop.staging` | `config/staging.json` |
| `production` | Shop App | `com.company.shop` | `config/production.json` |

Copy the generated `config/app.json` to both environment files. Preserve its supported keys and independently set `APP_NAME`, API/probe URLs, store targets, and logging for each environment. Aione starts with blank API URLs and disabled store checks. Keep these neutral values until the new app has its own backend/listing. Keep `APP_UPDATE_TEST_VERSION` empty for normal store checks. Dart defines are public client configuration; passwords, signing material, and private server credentials belong elsewhere.

Always pair the native flavor and defines file on runs **and builds**. Flutter's `--flavor` does not choose `config/staging.json` automatically. Once flavors exist, update the generated README's original unflavored run command.

## 3. Configure Android flavors and native behavior

Preserve the generated namespace and production application ID. Add inside `android { ... }` in `android/app/build.gradle.kts`:

```kotlin
flavorDimensions += "environment"
productFlavors {
    create("staging") {
        dimension = "environment"
        applicationIdSuffix = ".staging"
    }
    create("production") {
        dimension = "environment"
    }
}
```

Set `app_name` in `android/app/src/main/res/values/app_name.xml` to `Shop App`, and add `android/app/src/staging/res/values/app_name.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name" formatted="false">Shop App Staging</string>
</resources>
```

Set the existing manifest application label to `@string/app_name`. The staging resource overrides the main value; production uses the main value. Use the same string escaping as the generator when names contain quotes, apostrophes, or backslashes. This XML resource approach works without generated `resValue` settings. If adapting an existing app that uses `resValue`, retain `buildFeatures.resValues = true` with AGP 9 and avoid defining `app_name` twice. See [Flutter Android flavors](https://docs.flutter.dev/deployment/flavors#create-a-distinct-app-display-name).

Review `android/app/src/main/AndroidManifest.xml`:

- Keep `INTERNET` and `ACCESS_NETWORK_STATE` at manifest level, including release builds.
- Retain `android:allowBackup="false"` and add `android:fullBackupContent="false"` to the existing application. They are the token-storage baseline; inspect actual data-extraction behavior if excluding device-to-device transfer is part of the app's requirements.
- For token storage without biometric authentication, remove the unused merged `USE_BIOMETRIC` / `USE_FINGERPRINT` declarations using `tools:node="remove"` and `xmlns:tools="http://schemas.android.com/tools"`. Retain them when an enabled feature needs them.
- Keep the launch activity, embedding metadata, process-text queries, and existing keyboard/window configuration. Keep HTTPS as the default; configure a development HTTP exception deliberately if required.

Keep the generated Kotlin package/path aligned with the namespace. Staging's application ID suffix does not require a second activity package. Preserve `configureFlutterEngine`, its call to `super`, and the `app.lifecycle` / `moveTaskToBack` handler when adding native code: `AppDoubleBackExitScope` depends on that channel. Merge feature-specific native hooks into this activity rather than replacing it with an older app's activity.

Apply the SDK/JVM/release configuration and signing from [Android release setup](android-release.md). Complete iOS identities and schemes from [iOS release setup](ios-release.md) before treating the flavor setup as complete.

## 4. Exclude machine files and credentials

Merge these entries into the new app's `.gitignore` where absent; preserve existing exclusions and tracked configuration:

```gitignore
/.credential/
android/local.properties
android/key.properties
ios/Flutter/Signing.xcconfig
*.jks
*.keystore
*.p12
*.p8
*.pem
*.key
*.pfx
*.mobileprovision
.env
.env.*
config/*.local.json
tool/*.local.json
.fvm/
android/.kotlin/
ios/Flutter/Generated.xcconfig
ios/Flutter/flutter_export_environment.sh
ios/Flutter/ephemeral/
ios/Pods/
ios/.symlinks/
**/google-services.json
**/GoogleService-Info.plist
**/service-account*.json
**/*firebase-adminsdk*.json
```

Retain source control for `.fvmrc`, public environment JSON, shared Xcode schemes/xcconfigs, `pubspec.lock`, `Podfile.lock` when CocoaPods is used, signing **example** files, release scripts, and setup instructions. Ignore generated configurations instead of copying them between machines.

Check intended exclusions with `git check-ignore` if the new app is already a Git repository. Do not initialize Git just to perform this check. Ignoring a path does not remove an already tracked credential; report that situation without displaying its content.

## 5. Add FVM and VS Code profiles

Install/recommend `Dart-Code.dart-code` and `Dart-Code.flutter`. Keep `.vscode/settings.json` pointed at the SDK link actually created by FVM; Aione uses `.fvm/versions/3.44.9`. Do not assume `.fvm/flutter_sdk` exists on every machine.

Create six launch profiles in `.vscode/launch.json`: Staging and Production, each with Debug, Profile, and Release. Every profile uses `lib/main.dart`, `${workspaceFolder}`, its `flutterMode`, and matching `toolArgs`. For example:

```json
{
  "name": "Shop App Staging (Debug)",
  "type": "dart",
  "request": "launch",
  "program": "lib/main.dart",
  "cwd": "${workspaceFolder}",
  "flutterMode": "debug",
  "toolArgs": [
    "--flavor", "staging",
    "--dart-define-from-file=config/staging.json"
  ]
}
```

Place these entries inside `{"version":"0.2.0","configurations":[...]}`. Use `toolArgs` for Flutter flags; `args` is for the Dart program. See [Dart Code launch configuration](https://dartcode.org/docs/launch-configuration/).

For terminal launch tasks in `.vscode/tasks.json`, use a process task running `fvm` with args `flutter`, `run`, `--debug`, `--flavor`, the selected flavor, and `--dart-define-from-file=config/<flavor>.json`; set `options.cwd` to `${workspaceFolder}` and `problemMatcher` to `[]`. Retain the base's Git exceptions for `launch.json`, `settings.json`, `tasks.json`, and `extensions.json`.

From the new app root, supported commands are:

```sh
fvm flutter run --debug --flavor staging --dart-define-from-file=config/staging.json
fvm flutter run --profile --flavor staging --dart-define-from-file=config/staging.json
fvm flutter run --release --flavor staging --dart-define-from-file=config/staging.json
fvm flutter run --debug --flavor production --dart-define-from-file=config/production.json
fvm flutter run --profile --flavor production --dart-define-from-file=config/production.json
fvm flutter run --release --flavor production --dart-define-from-file=config/production.json
```

Run one Flutter command at a time. Choose a device or append `-d <device-id>`; list devices with `fvm flutter devices`. Use Debug on an iOS simulator; iOS Profile/Release runs need a physical device. Android Release runs require the release credentials; Android Debug/Profile must continue to work without them.

## 6. Record what was configured and validated

Keep the new app's README and Android/iOS release notes consistent with the actual setup: identities, flavors, defines, SDK targets, keystore path/alias and private backup instructions, signing team setup, script usage, run/build commands, and outstanding service/icon/store work. Setup documentation is part of this native setup request, not a separate plan document.

The Aione reference setup was checked with Android Debug/Profile without release credentials, temporary-key release bundles/APK, merged manifests, signatures, R8 mappings/native symbols, 16 KB alignment and startup, both unsigned iOS release flavors, all six flavor configurations, and invalid-input script checks. These are historical results for Aione, not verification of a newly generated app. Run the appropriate checks again when native build/device validation is requested and report the actual outcome.
