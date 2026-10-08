# Create a new app from Flutter Base

This guide takes you from the existing `flutter-base` folder to an independent Android/iOS app, then through native setup. Follow the numbered steps in order. Sections marked **optional** are only for features you choose to add.

The copied foundation already includes app update checks, internet checks and the offline banner, language switching, themes, routing, networking, forms, shared media widgets, and a profile demo. Camera/gallery/file picking is an optional generator integration. Firebase, notifications, provider login, uploads, and advanced media features are added per app.

**Reading order:** Steps 1–7 create and configure the app; Steps 8–11 add Firebase notifications and iOS setup; Step 12 prepares Android signing; Step 13 covers other optional integrations; Step 14 contains analysis and launch commands. Step 6 is only for staging/production flavors. Every iOS app needs the general setup in 10.1 and 10.4, even without Firebase.

For the complete native release baseline used in Aione, also follow the skill's [native setup and development profiles](skills/create-flutter-project-from-base/references/native-setup.md), [Android signing and release setup](skills/create-flutter-project-from-base/references/android-release.md), and [iOS release setup](skills/create-flutter-project-from-base/references/ios-release.md). These extend the general guide with the tested toolchain, flavor-specific CocoaPods includes, project-local private keystore layout, shrinking/symbols, and reusable archive/verification scripts. Apply the new app's identities and credentials; this work remains a step after the generator.

## Locations used in this guide

| Item | Example location/value |
| --- | --- |
| Existing base | `D:\projects\flutter-base` |
| New app folder | `D:\projects\shop_app` |
| Example location of the same app on a Mac | `/Users/yourname/projects/shop_app` |
| Dart project name | `shop_app` |
| Display name | `Shop App` |
| Android application ID and iOS bundle ID | `com.company.shop` |
| Optional staging ID | `com.company.shop.staging` |

Replace these example values with your own. After Step 3, every relative file path refers to the **new app folder**, not `flutter-base`. Windows commands use PowerShell. Commands marked **Mac** run in Terminal from the new app's location on that Mac.

## 1. Open the existing base

**Location: `flutter-base`.** Start here; the generator runs `flutter create` for you.

```powershell
Set-Location 'D:\projects\flutter-base'
fvm install
fvm flutter --version
```

The version should match `.fvmrc`: **Flutter 3.44.9**. This guide assumes FVM is installed. Android development also needs Android Studio and its SDK; iOS development needs a Mac with Xcode. To inspect the available native tools, run:

```powershell
fvm flutter doctor -v
```

Keep the base's pinned SDK while following this guide.

## 2. Create and edit your project settings file

**Location: `flutter-base`. File to create: `flutter-base/new_project.json`.**

The example file already exists. Create your own copy:

```powershell
Copy-Item tool/new_project.example.json new_project.json
notepad new_project.json
```

If you already made this copy, open and edit it. The files now look like this:

```text
flutter-base/
├── tool/
│   └── new_project.example.json   ← existing example
└── new_project.json              ← your app's settings
```

Use this complete example, replacing the names, IDs, and destination:

```json
{
  "projectName": "shop_app",
  "displayName": "Shop App",
  "organization": "com.company",
  "androidApplicationId": "com.company.shop",
  "iosBundleId": "com.company.shop",
  "destination": "D:/projects/shop_app",
  "apiBaseUrl": "",
  "internetProbeUrl": "https://www.gstatic.com/generate_204",
  "expectedProbeStatusCode": 204,
  "updateAndroidId": "",
  "updateIosId": "",
  "storeCountry": "my",
  "updateType": "optional",
  "defaultLocale": "en",
  "mediaEnabled": false,
  "mediaPhotoLibraryUsageDescription": "",
  "mediaCameraUsageDescription": "",
  "mediaMicrophoneUsageDescription": ""
}
```

The destination must be an absolute path outside `flutter-base`. Its parent folder must exist; the destination itself must not exist yet. Forward slashes work in the JSON on Windows. On a Mac, use your actual destination, for example `/Users/yourname/projects/shop_app`.

Use an HTTPS API URL when your backend is ready. Leave store IDs blank until this app has store listings. `defaultLocale` can be `en`, `id`, or `zh`. Save the file.

Choose `mediaEnabled` before generation. Keep `false` for shared image viewing, avatar display, fields, and validation presets without native picker packages. Set it to `true` to include camera/gallery/file selection and video metadata validation. The three iOS description values may remain empty to use explanations containing your app's display name, or you may provide wording that describes the actual feature. This setting changes generated source and dependencies; it is not a flag in `config/app.json`.

## 3. Preview and create the new app

**Location: still `flutter-base`.**

First preview the identity and destination:

```powershell
fvm dart run tool/create_project.dart --config new_project.json --dry-run
```

Check the printed values. Correct the JSON if necessary, then create the app:

```powershell
fvm dart run tool/create_project.dart --config new_project.json
```

The generator runs `flutter create`, applies your native IDs and names, copies the reusable files, generates `config/app.json`, resolves packages, generates localization/routes, and runs analysis. Let it finish before running another Flutter command.

The new folder should contain:

```text
shop_app/
├── android/          ← fresh native Android project
├── ios/              ← fresh native iOS project
├── lib/              ← copied foundation
├── assets/
├── config/app.json   ← generated runtime settings
├── .fvmrc
└── pubspec.yaml
```

If generation fails, read the reported step and inspect the destination. The script keeps partial output and refuses to overwrite an existing directory. Do not repeatedly run it against that partial folder expecting a reset.

**Now open `shop_app` in your editor and switch your terminal to it:**

```powershell
Set-Location 'D:\projects\shop_app'
```

All remaining changes belong here. `flutter-base` stays reusable. The generator does not initialize Git or create branches.

## 4. Configure the retained base features

**Location: new app. File: `config/app.json`.**

```powershell
notepad config/app.json
```

This is a different file from `flutter-base/new_project.json`: the first file controls generation; this generated file configures the running app.

| Setting in `config/app.json` | What to enter |
| --- | --- |
| `APP_NAME` | In-app title, such as `Shop App`. |
| `API_BASE_URL` | Your HTTPS backend URL; leave blank for the demo. |
| `INTERNET_PROBE_URL` / `INTERNET_PROBE_EXPECTED_STATUS_CODE` | A reachable HTTPS endpoint and its expected success status. Keep the generated `generate_204` / `204` pair until you have a replacement. |
| `ENABLE_INTERNET_STATUS_BANNER` | Keep `true` to show the offline banner. |
| `DEFAULT_LOCALE` | `en`, `id`, or `zh`; a user's saved language choice takes precedence. |
| `ENABLE_APP_UPDATE` | Set `true` when enabling store checks. |
| `APP_UPDATE_ANDROID_ID` | This app's Play Store package ID. Blank skips Android checks. |
| `APP_UPDATE_IOS_ID` | This app's numeric App Store ID or bundle ID. Blank skips iOS checks. |
| `APP_UPDATE_TYPE` | `optional` or `force`. |
| `APP_UPDATE_STORE_COUNTRY` | Country of the intended App Store listing, such as `my`. |
| `APP_UPDATE_TEST_VERSION` | Leave empty for normal use. |
| `ENABLE_NETWORK_LOGGING` | Keep `false` for release. |
| `NETWORK_TIMEOUT_SECONDS` | Ordinary request and connection timeout, default `20` seconds. |
| `UPLOAD_SEND_TIMEOUT_SECONDS` / `UPLOAD_RECEIVE_TIMEOUT_SECONDS` | Multipart file upload send/receive timeouts, default `5400` / `60` seconds. |

Save it. The later run/build command must include `--dart-define-from-file=config/app.json`; these settings are compiled into the app. Restart with that command after changing them.

The generator already sets native names. If you rename the app later, edit both `android:label` in `android/app/src/main/AndroidManifest.xml` and `CFBundleDisplayName` in `ios/Runner/Info.plist`; changing `APP_NAME` alone does not rename the launcher.

## 5. Generate launcher icons and splash screens

**Location: new app.** These are the normal app icons and launch screen. The Android status-bar notification icon is created separately in Step 9.

### 5.1 Prepare your artwork

```powershell
New-Item -ItemType Directory -Path assets/branding -Force
fvm flutter pub add --dev flutter_launcher_icons flutter_native_splash
```

Save your own artwork at these locations:

| File | Content |
| --- | --- |
| `assets/branding/app_icon.png` | Square full-color launcher artwork, preferably 1024 × 1024. |
| `assets/branding/app_icon_foreground.png` | Transparent foreground artwork for the Android adaptive icon. |
| `assets/branding/splash.png` | Splash logo on transparent background. |
| `assets/branding/splash_android12.png` | 1152 × 1152 transparent image, with the logo inside the central 768-pixel circle. |

### 5.2 Create launcher icons

Create `flutter_launcher_icons.yaml` beside `pubspec.yaml`:

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: assets/branding/app_icon.png
  remove_alpha_ios: true
  adaptive_icon_background: "#FFFFFF"
  adaptive_icon_foreground: assets/branding/app_icon_foreground.png
```

Run:

```powershell
fvm dart run flutter_launcher_icons
```

This updates Android launcher resources under `android/app/src/main/res/` and the iOS AppIcon asset set under `ios/Runner/Assets.xcassets/`. See the [launcher icon package instructions](https://pub.dev/packages/flutter_launcher_icons).

### 5.3 Create the native splash screen

Create `flutter_native_splash.yaml` beside `pubspec.yaml`:

```yaml
flutter_native_splash:
  android: true
  ios: true
  web: false
  color: "#FFFFFF"
  image: assets/branding/splash.png
  android_12:
    color: "#FFFFFF"
    image: assets/branding/splash_android12.png
```

Run:

```powershell
fvm dart run flutter_native_splash:create
```

The `android_12` block configures the newer Android splash system; the earlier settings alone do not do that. This example removes the native splash when Flutter draws its first frame. See the [splash package instructions](https://pub.dev/packages/flutter_native_splash).

These files are source artwork for native generators. Add a Flutter `assets:` declaration only if Dart widgets also load them, and keep the app's typed asset constants synchronized.

## 6. Add staging and production flavors — optional

Skip to Step 7 if one app environment is enough. Complete this step before configuring Firebase if you need separate staging and production installations.

### 6.1 Create two app configuration files

**Location: new app.**

```powershell
Copy-Item config/app.json config/staging.json
Copy-Item config/app.json config/production.json
```

Edit each file. Use `Shop App Staging` and your staging API URL in the first; use `Shop App` and your production API URL in the second. Keep staging store checks disabled unless you intentionally have a staging listing.

### 6.2 Add Android flavors

**File: `android/app/build.gradle.kts`.** Inside the existing `android { ... }`, add:

```kotlin
buildFeatures {
    // AGP 9 requires generated resource values to be enabled for resValue.
    resValues = true
}

flavorDimensions += "environment"
productFlavors {
    create("staging") {
        dimension = "environment"
        applicationIdSuffix = ".staging"
        resValue("string", "app_name", "Shop App Staging")
    }
    create("production") {
        dimension = "environment"
        resValue("string", "app_name", "Shop App")
    }
}
```

Keep the generated `namespace` and `defaultConfig.applicationId`. This produces `com.company.shop.staging` and `com.company.shop`; the Kotlin package path stays `com/company/shop`.

In `android/app/src/main/AndroidManifest.xml`, change the existing application label to:

```xml
android:label="@string/app_name"
```

The label is an attribute of the existing `<application>` tag, not a new XML element. See [Flutter Android flavors](https://docs.flutter.dev/deployment/flavors).

### 6.3 Create matching iOS schemes on a Mac

**Location: new app on the Mac.** Transfer the new app's source through your normal file-sharing method, including `pubspec.lock`, `.fvmrc`, and config files. Leave machine-specific `.dart_tool`, `build`, and `.fvm` caches on the original machine. Use your actual Mac path:

```bash
cd "/Users/yourname/projects/shop_app"
fvm install
fvm flutter pub get
open ios/Runner.xcworkspace
```

If you are still on Windows, complete this Mac subsection before Step 8.3. Keep the source changes synchronized between machines.

1. Select **Runner project → Info → Configurations**. Duplicate Debug, Profile, and Release for each flavor:

   | Staging | Production | Base configuration |
   | --- | --- | --- |
   | `Debug-staging` | `Debug-production` | `Debug.xcconfig` |
   | `Profile-staging` | `Profile-production` | `Release.xcconfig` |
   | `Release-staging` | `Release-production` | `Release.xcconfig` |

2. Under **Product → Scheme → Manage Schemes**, duplicate the existing **Runner** scheme twice. Name the copies `staging` and `production`, and mark both **Shared**. Duplicating preserves the generated Flutter prepare pre-action and debugger settings, including disabled Metal API validation. Enable that diagnostic in Xcode when investigating Metal rendering issues.
3. Edit each scheme: Run/Test/Analyze use its Debug configuration; Profile uses its Profile configuration; Archive uses its Release configuration.
4. Under **Runner target → Build Settings**, set `PRODUCT_BUNDLE_IDENTIFIER` to `com.company.shop.staging` for staging configurations and `com.company.shop` for production. Give RunnerTests matching unique test bundle IDs.
5. Add a user-defined build setting `APP_DISPLAY_NAME` for each configuration. Use `Shop App Staging` or `Shop App`; set ordinary Debug/Profile/Release too. In `ios/Runner/Info.plist`, set the value of `CFBundleDisplayName` to `$(APP_DISPLAY_NAME)`.

The configuration bases above are Flutter xcconfig files. Retain their generated includes. See [Flutter iOS flavors](https://docs.flutter.dev/deployment/flavors-ios).

If the app has `ios/Podfile`, extend its existing `project 'Runner', { ... }` mapping with all flavor configurations:

```ruby
'Debug-staging' => :debug,
'Profile-staging' => :release,
'Release-staging' => :release,
'Debug-production' => :debug,
'Profile-production' => :release,
'Release-production' => :release,
```

Keep the original Debug/Profile/Release entries and the rest of the Podfile. After editing an existing Podfile, run `pod install` from `ios`, then return to the app root.

## 7. Set Android backup and network behavior

**File: `android/app/src/main/AndroidManifest.xml` in the new app.**

The generator already sets `INTERNET` and `allowBackup="false"`. Ensure these permissions appear directly inside `<manifest>`, outside `<application>`; add any missing declaration once:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

Add `android:fullBackupContent="false"` to the existing `<application>` opening tag. For the example app without flavors, that opening tag becomes:

```xml
<application
    android:allowBackup="false"
    android:fullBackupContent="false"
    android:label="Shop App"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher">
```

Keep the existing activity and metadata inside it. If you added flavors, retain `android:label="@string/app_name"` instead. `allowBackup="false"` disables cloud backup; some Android 12+ manufacturers still allow device-to-device transfer. Configure data-extraction exclusions if particular data must also be excluded from transfer. See [Android backup rules](https://developer.android.com/identity/data/autobackup).

**File: `android/app/build.gradle.kts`.** Keep the generated Flutter SDK/NDK values and Java/JVM 17 configuration. Raise a minimum only when a selected plugin needs it. Keep the base's current Gradle plugin setup and add only the configuration required by your chosen integrations. See [Flutter Android configuration](https://docs.flutter.dev/deployment/android#review-the-gradle-build-configuration).

## 8. Register and configure Firebase — optional

Complete Steps 8–11 if adding Firebase push notifications. For Firebase Auth/Crashlytics without messaging, omit `firebase_messaging` and follow the startup alternative in 11.3. If using no Firebase services, complete the general iOS setup in 10.1 and 10.4, then continue at Step 12.

### 8.1 Create the Firebase project and install the tools

**Location: new app. Tools: browser and terminal.**

1. Open the [Firebase console](https://console.firebase.google.com/), choose **Add project**, and create a project owned by the new app's organization, or select its existing project.
2. Open **Project settings → General** and copy the **Project ID**. This differs from the display name and your Android/iOS IDs.
3. If using separate staging/production Firebase projects, record both IDs. Using two app registrations in one Firebase project does not isolate its Firebase data.
4. With Node.js/npm installed, run:

```powershell
npm install -g firebase-tools
firebase login
firebase projects:list
fvm dart pub global activate flutterfire_cli
fvm flutter pub add firebase_core firebase_messaging
```

Use `firebase projects:list` to confirm access to the intended project. The following commands invoke FlutterFire through FVM so its global executable does not need to be on `PATH` for those terminal calls. See [Firebase CLI setup](https://firebase.google.com/docs/cli) and [FlutterFire CLI instructions](https://github.com/invertase/flutterfire_cli/blob/main/README.md).

### 8.2 Configure Android on Windows

If you are already working on the Mac, go straight to 8.3; its commands configure both Android and iOS.

Replace `YOUR_FIREBASE_PROJECT_ID` and example package IDs before running. Choose **one** of the following paths.

**Without flavors:**

```powershell
fvm dart pub global run flutterfire_cli:flutterfire configure --yes --project=YOUR_FIREBASE_PROJECT_ID --platforms=android --android-package-name=com.company.shop --android-out=android/app/google-services.json --out=lib/firebase_options.dart
```

**With the staging/production flavors from Step 6:**

```powershell
fvm dart pub global run flutterfire_cli:flutterfire configure --yes --project=YOUR_STAGING_FIREBASE_PROJECT_ID --platforms=android --android-package-name=com.company.shop.staging --android-out=android/app/src/staging/google-services.json --out=lib/firebase_options_staging.dart
fvm dart pub global run flutterfire_cli:flutterfire configure --yes --project=YOUR_PRODUCTION_FIREBASE_PROJECT_ID --platforms=android --android-package-name=com.company.shop --android-out=android/app/src/production/google-services.json --out=lib/firebase_options_production.dart
```

The Firebase project IDs can be the same if you intentionally share a Firebase project. The CLI registers/selects the corresponding app and writes its configuration. Confirm the Android JSON file exists at the requested location and its `package_name` matches the final application ID.

Review the Google Services plugin wiring. If the CLI has not supplied it, add this line to the existing `plugins` block in `android/settings.gradle.kts`:

```kotlin
id("com.google.gms.google-services") version "4.5.0" apply false
```

Then add this line to the existing `plugins` block in `android/app/build.gradle.kts`:

```kotlin
id("com.google.gms.google-services")
```

Version 4.5.0 is the version currently shown in [Firebase's Android Gradle setup](https://firebase.google.com/docs/android/setup#add-config-file). Keep existing valid plugin declarations once, and retain the generated Flutter/Android plugin versions. Let the FlutterFire packages supply their native Firebase libraries.

### 8.3 Configure iOS on a Mac

Apple native configuration runs on **macOS**, not Windows. Open the same new project's source on the Mac, including any Firebase configuration already generated on Windows. Use your actual Mac path:

```bash
cd "/Users/yourname/projects/shop_app"
fvm install
fvm flutter pub get
```

Then install/sign into the CLI tools from 8.1 on that Mac if needed. For flavors, finish 6.3's Xcode configuration before continuing.

FlutterFire also uses Ruby's `xcodeproj` library to edit the Xcode project, even with SwiftPM. Check it before configuring iOS:

```bash
ruby -e 'require "xcodeproj"; puts Xcodeproj::VERSION'
```

If Ruby reports that the library is missing, install it for your Ruby user, then repeat the check:

```bash
gem install xcodeproj --user-install
```

Use the same Ruby environment for installation and FlutterFire. See the [FlutterFire Apple writer](https://github.com/invertase/flutterfire_cli/blob/main/packages/flutterfire_cli/lib/src/firebase/firebase_apple_writes.dart).

Before adding Firebase native dependencies, open `ios/Runner.xcworkspace` and set **Runner target → Build Settings → iOS Deployment Target** to **at least 15.0** for all relevant configurations. Raise it further if your chosen package versions require that. The fresh base currently starts at 13.0. Align RunnerTests too; if a Podfile exists, set its `platform :ios, '15.0'` or your higher target. See [Firebase Flutter requirements](https://firebase.google.com/docs/flutter/setup).

**Without flavors**, run on the Mac:

```bash
fvm dart pub global run flutterfire_cli:flutterfire configure --yes --project=YOUR_FIREBASE_PROJECT_ID --platforms=android,ios --android-package-name=com.company.shop --android-out=android/app/google-services.json --ios-bundle-id=com.company.shop --ios-out=ios/Runner/GoogleService-Info.plist --out=lib/firebase_options.dart
```

This updates the same Dart options file to include both platforms. Check `ios/Runner/GoogleService-Info.plist` has the correct bundle ID and appears in the Runner target's **Build Phases → Copy Bundle Resources** exactly once.

**With flavors**, complete Step 6's iOS schemes/configurations first, then run these two loops on the Mac:

```bash
(
set -e
for buildConfig in Debug-staging Profile-staging Release-staging; do
  fvm dart pub global run flutterfire_cli:flutterfire configure --yes \
    --project=YOUR_STAGING_FIREBASE_PROJECT_ID --platforms=android,ios \
    --android-package-name=com.company.shop.staging \
    --android-out=android/app/src/staging/google-services.json \
    --ios-bundle-id=com.company.shop.staging \
    --ios-build-config="$buildConfig" \
    --ios-out=ios/firebase/staging/GoogleService-Info.plist \
    --out=lib/firebase_options_staging.dart
done

for buildConfig in Debug-production Profile-production Release-production; do
  fvm dart pub global run flutterfire_cli:flutterfire configure --yes \
    --project=YOUR_PRODUCTION_FIREBASE_PROJECT_ID --platforms=android,ios \
    --android-package-name=com.company.shop \
    --android-out=android/app/src/production/google-services.json \
    --ios-bundle-id=com.company.shop \
    --ios-build-config="$buildConfig" \
    --ios-out=ios/firebase/production/GoogleService-Info.plist \
    --out=lib/firebase_options_production.dart
done
)
```

The subshell stops both loops on the first failed command without closing your terminal. Fix the error and complete the missing configurations before continuing. In `firebase.json`, confirm mappings for all six configurations. In Xcode, confirm the CLI's **[flutterfire] bundle-service-file** build phase exists. It selects the correct plist using the active configuration; do not additionally add both flavor plists to Copy Bundle Resources. The [CLI's Apple configuration code](https://github.com/invertase/flutterfire_cli/blob/main/packages/flutterfire_cli/lib/src/firebase/firebase_apple_writes.dart) manages this wiring.

For that build phase, keep `flutterfire` available on the Mac's build environment PATH. After global activation, verify `flutterfire --version`; the default Dart global bin directory on macOS is `$HOME/.pub-cache/bin`. See the [service-file build command](https://github.com/invertase/flutterfire_cli/blob/main/packages/flutterfire_cli/lib/src/commands/bundle_service_file.dart).

## 9. Configure Android notifications

**Location: new app.** Complete this after adding `firebase_messaging`.

### 9.1 Create the small notification icon

1. In Android Studio, open the new project's `android` folder.
2. Right-click **app → src → main → res**, then choose **New → Image Asset**.
3. Select **Notification Icons** and name the resource `ic_stat_notification`.
4. Supply a white silhouette on a transparent background. Generate into the **main** source set.

Expect these PNGs under `android/app/src/main/res/`:

| Resource folder | File | Size |
| --- | --- | --- |
| `drawable-mdpi` | `ic_stat_notification.png` | 24 × 24 |
| `drawable-hdpi` | `ic_stat_notification.png` | 36 × 36 |
| `drawable-xhdpi` | `ic_stat_notification.png` | 48 × 48 |
| `drawable-xxhdpi` | `ic_stat_notification.png` | 72 × 72 |
| `drawable-xxxhdpi` | `ic_stat_notification.png` | 96 × 96 |

These sizes cover screen densities, including older supported Android phones. The status bar uses the icon's silhouette, so an opaque/full-color launcher image can render as a solid shape. See [Android's icon tool](https://developer.android.com/studio/write/create-app-icons).

### 9.2 Add notification permission and defaults

**File: `android/app/src/main/AndroidManifest.xml`.**

Add this directly inside `<manifest>`, alongside the other permissions, if absent:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

Add these elements **inside the existing `<application>`**, alongside its other metadata:

```xml
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/ic_stat_notification" />
<meta-data
    android:name="com.google.firebase.messaging.default_notification_channel_id"
    android:value="app_default_notifications" />
```

Give the backend these values: icon `ic_stat_notification`, channel `app_default_notifications`. It can omit these payload fields to use the manifest defaults. A different payload icon overrides your default. If a local-notifications package posts notifications, configure its small icon too. See [FCM defaults](https://firebase.google.com/docs/cloud-messaging/android/receive-messages).

### 9.3 Create the channel name resource

Create `android/app/src/main/res/values/notifications.xml`:

```xml
<resources>
    <string name="notification_channel_name">General notifications</string>
</resources>
```

You can add translations in native `values-id` and `values-zh` resource folders using the same string key.

### 9.4 Register the channel in MainActivity

For the example ID, open `android/app/src/main/kotlin/com/company/shop/MainActivity.kt`. If your ID differs, use its generated package directory. You can locate the file with:

```powershell
Get-ChildItem android/app/src/main -Filter MainActivity.kt -Recurse
```

For the fresh generated activity, use the following content, retaining **your own package line**:

```kotlin
package com.company.shop

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "app_default_notifications",
                getString(R.string.notification_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            )
            getSystemService(NotificationManager::class.java)
                ?.createNotificationChannel(channel)
        }
    }
}
```

If you already added native functionality, merge the imports and channel block into your activity instead of replacing it. Keep any plugin-required superclass. Staging uses the same Kotlin package as production in this guide.

The manifest only names the channel; this code creates it. The version guard matters:

| Android version | Behavior |
| --- | --- |
| Android 7–7.1 / API 24–25, if within your supported minimum | Same icon; no channel APIs. Priority/sound are per notification. |
| Android 8+ / API 26+ | Channel importance controls alerts. |
| Android 13+ / API 33+ | Channels plus runtime notification permission from Step 11. |

Users can change channel settings; creating the channel again does not reset their choices. See [Android channels](https://developer.android.com/develop/ui/compose/notifications/channels) and [FCM notification permission](https://firebase.google.com/docs/cloud-messaging/android/get-started).

## 10. Complete iOS signing and native setup on a Mac

**Location: new app on the Mac.** Every iOS app needs 10.1 and 10.4. For Firebase notifications, finish Step 8.3 and also complete the push-specific parts 10.2 and 10.3.

```bash
open ios/Runner.xcworkspace
```

### 10.1 Set signing for every iOS app

1. Select **Runner target → Signing & Capabilities**. Choose your Apple development team, enable **Automatically manage signing** if that is your team's workflow, and confirm the bundle ID for every intended configuration. Configure RunnerTests signing if you use that target.
2. In **Build Settings**, set an iOS deployment target supported by your plugins. For Firebase, use the minimum from Step 8.3; an app without Firebase need not raise it just because this guide has a Firebase section.
3. Keep `ios/Runner/Runner.entitlements` and its existing Keychain entries. Confirm `CODE_SIGN_ENTITLEMENTS` points to that file for all app configurations.

### 10.2 Connect Apple push credentials to Firebase

For push notifications, first add **Push Notifications** under Runner's **Signing & Capabilities**. Add **Background Modes** and enable **Background fetch** and **Remote notifications**. Let signing/provisioning supply the appropriate push entitlement for the build. Keep Firebase method swizzling enabled; do not set `FirebaseAppDelegateProxyEnabled` to `NO`. See [Flutter FCM Apple setup](https://firebase.google.com/docs/cloud-messaging/flutter/get-started).

1. In the Apple Developer account, go to **Certificates, Identifiers & Profiles → Keys**. Use a suitable existing APNs key, or create one with **Apple Push Notifications service** enabled.
2. Choose an environment/scope that covers the app and its intended builds. Download the `.p8` when creating a key and store it securely outside the app. Apple permits downloading it once. Record its **Key ID** and your **Team ID**. See [Apple key creation](https://developer.apple.com/help/account/keys/create-a-private-key/).
3. In Firebase, open **Project settings → Cloud Messaging → the matching iOS app → APNs authentication key**. Upload the key and enter its Key ID and Team ID. Repeat for the other Firebase project/app if using flavors.

The `.p8` is a private credential; it is not an app asset or a Dart define. See [Firebase APNs configuration](https://firebase.google.com/docs/cloud-messaging/flutter/get-started).

### 10.3 Keep the Flutter scene lifecycle and add the messaging delegate

**File: `ios/Runner/AppDelegate.swift`.** The early delegate setup below uses the API documented by `firebase_messaging` 16.5.0. With a version that supports this API, the fresh base's file becomes:

```swift
import Flutter
import UIKit
import firebase_messaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
```

Keep `ios/Runner/SceneDelegate.swift` extending `FlutterSceneDelegate` and retain the generated scene configuration in `Info.plist`. Check the installed [firebase_messaging instructions](https://pub.dev/packages/firebase_messaging) if the delegate API differs. Standard FlutterFire initialization is done from Dart in Step 11.

### 10.4 Resolve native dependencies

Swift Package Manager is enabled in this base. In Xcode, retain the `FlutterGeneratedPluginSwiftPackage` dependency and the scheme's **Run Prepare Flutter Framework Script** pre-action. Flutter manages the plugin package references. Follow [Flutter's SwiftPM setup](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

Some added plugins may still require CocoaPods. If the project has a Podfile, retain it, align its deployment target and flavor mapping, and run on the Mac:

```bash
cd ios
pod install
cd ..
```

If a plugin requires CocoaPods but there is no Podfile, follow that plugin's current Flutter integration instructions to add it.

## 11. Initialize Firebase and enable notifications in Flutter

**Location: new app.** These examples fit the fresh base's file structure. If you have already changed those files, merge the additions while preserving your startup and widget code.

### 11.1 Select the correct Firebase options

Create `lib/core/config/firebase_config.dart`. Choose one version.

**Without flavors:**

```dart
import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';

FirebaseOptions get currentFirebaseOptions =>
    DefaultFirebaseOptions.currentPlatform;
```

**With staging/production:**

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

import '../../firebase_options_production.dart' as production;
import '../../firebase_options_staging.dart' as staging;

FirebaseOptions get currentFirebaseOptions => switch (appFlavor) {
  'staging' => staging.DefaultFirebaseOptions.currentPlatform,
  'production' => production.DefaultFirebaseOptions.currentPlatform,
  _ => throw StateError('Run with --flavor staging or --flavor production.'),
};
```

The flavor comes from Flutter's `--flavor` option. No `APP_FLAVOR` Dart define is needed by this implementation.

### 11.2 Add Firebase startup and the background handler

Create `lib/core/messaging/firebase_bootstrap.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../config/firebase_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: currentFirebaseOptions);
  // Add any app-specific background data processing here; never navigate here.
}

Future<void> initializeFirebaseMessaging() async {
  await Firebase.initializeApp(options: currentFirebaseOptions);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: false,
    badge: false,
    sound: false,
  );
}
```

The top-level handler and entry-point annotation are needed for release background handling. This minimal handler initializes Firebase; it does not process a business payload. Foreground system presentation is disabled because 11.4 adds an in-app banner. See [Flutter FCM message handling](https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages).

### 11.3 Call startup from main.dart

Update `lib/main.dart`. For the fresh base, the complete file is:

```dart
import 'package:flutter/widgets.dart';

import 'app/base_app.dart';
import 'app/di/service_locator.dart';
import 'core/config/app_config.dart';
import 'core/media/app_media_picker_factory.dart';
import 'core/messaging/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  await initializeFirebaseMessaging();
  await configureDependencies(config);
  await createAppMediaPicker().initialize();
  runApp(const BaseApp());
}
```

Firebase now initializes before messaging subscriptions. Its options must contain the running platform; finish the Mac configuration before running this app on iOS. Keep the media picker initialization: it caches interrupted Android selections when media is enabled and is a no-op when the optional integration is disabled.

**Firebase without messaging:** Complete 11.1, skip 11.2 and 11.4–11.6, and retain the base's existing `main.dart`. Add imports for `package:firebase_core/firebase_core.dart` and `core/config/firebase_config.dart`, then insert `await Firebase.initializeApp(options: currentFirebaseOptions);` before `configureDependencies(config)`. Do not import or call `firebase_bootstrap.dart` in that case. Add and configure the specific Firebase services you selected.

### 11.4 Show a foreground banner using the base's existing toast

**File: `lib/app/base_app.dart`.** Add these imports alongside the existing imports:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/widgets/app_toast.dart';
```

Inside `_BaseAppState`, add this field:

```dart
late final StreamSubscription<RemoteMessage> _foregroundMessages;
```

Inside its existing `initState()`, after the `super.initState()` call, add:

```dart
_foregroundMessages = FirebaseMessaging.onMessage.listen((message) {
  final title = message.notification?.title?.trim() ?? '';
  final body = message.notification?.body?.trim() ?? '';
  if (title.isEmpty && body.isEmpty) return;
  final overlayContext = getIt<AppRouter>().navigatorKey.currentContext;
  if (overlayContext == null || !overlayContext.mounted) return;
  AppToast.showOverlay(
    overlayContext,
    title.isEmpty ? body : title,
    description: title.isEmpty || body.isEmpty ? null : body,
    showCloseButton: true,
  );
});
```

Inside the existing `dispose()`, before `super.dispose()`, add:

```dart
unawaited(_foregroundMessages.cancel());
```

The file already imports `dart:async`. Keep its existing internet/lifecycle code and update-banner wrappers. This gives a basic title/body banner through the shared toast; a product-specific notification badge or destination can be added later.

### 11.5 Add an explicit notification permission action

**Files: `lib/l10n/app_en.arb`, `app_id.arb`, and `app_zh.arb`.** Merge these properties into each existing JSON object; keep its current messages and valid commas.

English:

```json
{
  "notificationPermissionAction": "Enable notifications",
  "notificationPermissionEnabled": "Notifications are allowed.",
  "notificationPermissionDisabled": "Notifications are disabled. You can change this in your phone settings.",
  "notificationPermissionFailed": "Could not request notification permission. Please try again."
}
```

Indonesian:

```json
{
  "notificationPermissionAction": "Aktifkan notifikasi",
  "notificationPermissionEnabled": "Notifikasi diizinkan.",
  "notificationPermissionDisabled": "Notifikasi dinonaktifkan. Anda dapat mengubahnya di pengaturan ponsel.",
  "notificationPermissionFailed": "Tidak dapat meminta izin notifikasi. Silakan coba lagi."
}
```

Chinese:

```json
{
  "notificationPermissionAction": "启用通知",
  "notificationPermissionEnabled": "已允许通知。",
  "notificationPermissionDisabled": "通知已关闭。你可以在手机设置中更改。",
  "notificationPermissionFailed": "无法请求通知权限，请重试。"
}
```

Run `fvm flutter gen-l10n` from the new app root.

Open `lib/features/settings/presentation/screens/settings_page.dart` and add:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
```

Inside its existing `ListView.children`, add this tile. `l10n`, `AppToast`, and the theme are already provided by this page:

```dart
ListTile(
  contentPadding: EdgeInsets.zero,
  leading: const Icon(Icons.notifications_outlined),
  title: Text(l10n.notificationPermissionAction),
  onTap: () async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (!context.mounted) return;
      final allowed =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      AppToast.show(
        context,
        allowed
            ? l10n.notificationPermissionEnabled
            : l10n.notificationPermissionDisabled,
        type: allowed ? AppToastType.success : AppToastType.error,
      );
    } on Object {
      if (context.mounted) {
        AppToast.show(
          context,
          l10n.notificationPermissionFailed,
          type: AppToastType.error,
        );
      }
    }
  },
),
```

This requests the system permission when the user selects the action. Permission status alone does not prove delivery: channel settings and the OS can still affect presentation.

### 11.6 Connect the new app's backend and tap routes

Native registration, permission, and a foreground banner are now configured. Backend registration and notification destinations use the new app's contract. Implement those in its messaging service, for example `lib/core/messaging/app_messaging_service.dart`:

| Hook | Where and how to use it |
| --- | --- |
| `FirebaseMessaging.instance.getAPNSToken()` | On iOS, wait until this is non-null before token-dependent FCM calls. Retry later if APNs registration is still pending. |
| `FirebaseMessaging.instance.getToken()` | After Firebase/APNs readiness, send the token through your authenticated device-registration API. Keep it out of public logs. |
| `FirebaseMessaging.instance.onTokenRefresh` | Subscribe after Firebase initialization and update that backend registration. Cancel the subscription when its owning service is disposed. |
| `FirebaseMessaging.instance.getInitialMessage()` | Read once after startup, then route the message after the navigator and any required login are ready. |
| `FirebaseMessaging.onMessageOpenedApp` | Handle notification taps that bring a background app to the foreground. Map payload data to your own routes. |

Use the new backend's account/device rules when logging in or out. See [FCM token and tap handling](https://firebase.google.com/docs/cloud-messaging/flutter/get-started).

## 12. Configure Android release signing

**Location: new app.** The fresh Flutter scaffold signs release builds with the debug key until you change it. This step prepares signing; it does not build or publish an app.

### 12.1 Create a new upload key, or use the app's existing one

For a new app, choose a private company-owned location outside the project. Example PowerShell commands:

```powershell
New-Item -ItemType Directory -Path 'D:\private-keys\shop_app' -Force
if (Test-Path -LiteralPath 'D:\private-keys\shop_app\upload-keystore.jks') {
    throw 'Key already exists. Use the existing key or choose another path.'
}
keytool -genkeypair -v -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload -keystore 'D:\private-keys\shop_app\upload-keystore.jks'
```

Enter the passwords interactively and record them in the company's vault. If `keytool` is not found, run `fvm flutter doctor -v`, locate its Java binary, and use the sibling `keytool.exe` by its full path with PowerShell's `&` operator.

An app already published under an existing key should use its registered signing setup. Keep recoverable company-owned access to the key and passwords. With Play App Signing, the upload key and Google's distribution signing key are distinct. See [Android app signing](https://developer.android.com/studio/publish/app-signing).

### 12.2 Create local signing properties

Create `android/key.properties` with your real values:

```properties
storeFile=D:/private-keys/shop_app/upload-keystore.jks
storePassword=REPLACE_WITH_YOUR_STORE_PASSWORD
keyAlias=upload
keyPassword=REPLACE_WITH_YOUR_KEY_PASSWORD
```

Use forward slashes for the Windows path. Java properties treats backslashes as escapes; escape them in a password if present. The base's `.gitignore` already excludes this file, `*.jks`, and `*.keystore`. Keep the private originals and passwords outside source control.

### 12.3 Wire signing in Gradle

**File: `android/app/build.gradle.kts`.** Add at the top, before `plugins`:

```kotlin
import java.util.Properties
```

After the existing `plugins { ... }`, before `android { ... }`, add:

```kotlin
val uploadPropertiesFile = rootProject.file("key.properties")
val uploadProperties = Properties()
if (uploadPropertiesFile.isFile) {
    uploadPropertiesFile.inputStream().use { uploadProperties.load(it) }
}
val uploadKeystore = uploadProperties.getProperty("storeFile")
    ?.takeIf { it.isNotBlank() }
    ?.let { file(it) }
val signingProblem = when {
    !uploadPropertiesFile.isFile -> "Create android/key.properties for release."
    listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .any { uploadProperties.getProperty(it).isNullOrBlank() } ->
        "Complete all four values in android/key.properties."
    uploadKeystore?.isFile != true -> "The configured upload keystore is missing."
    else -> null
}
val checkUploadSigning = tasks.register("checkUploadSigning") {
    doLast { signingProblem?.let { throw GradleException(it) } }
}
```

Inside the existing `android` block, before `buildTypes`, add:

```kotlin
signingConfigs {
    create("release") {
        storeFile = uploadKeystore
        storePassword = uploadProperties.getProperty("storePassword")
        keyAlias = uploadProperties.getProperty("keyAlias")
        keyPassword = uploadProperties.getProperty("keyPassword")
    }
}
```

Inside its existing `buildTypes.release`, replace the debug signing assignment with:

```kotlin
signingConfig = signingConfigs.getByName("release")
```

After the closing brace of `android`, add the release validation wiring:

```kotlin
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        val capitalizedName = variant.name.replaceFirstChar { it.uppercaseChar() }
        tasks.matching { it.name == "pre${capitalizedName}Build" }
            .configureEach { dependsOn(checkUploadSigning) }
    }
}
```

Debug work can proceed without private signing files; release builds report missing signing setup. Preserve the rest of the generated Gradle configuration. The signing configuration follows [Flutter's Kotlin DSL signing instructions](https://docs.flutter.dev/deployment/android#configure-signing-in-gradle).

## 13. Add feature-specific permissions and provider setup — optional

### 13.1 Media selection, camera, and microphone

If you selected `mediaEnabled: true` in Step 2, the generator already included `image_picker`, `file_selector`, and `video_player`, the platform adapter under `lib/core/media/platform/`, and the three iOS usage descriptions below. Open `ios/Runner/Info.plist` and review the wording for this app. Edit existing descriptions rather than adding duplicate keys. The base demo enables this integration; generated apps opt in separately.

The included Android integration launches system camera/gallery/file pickers and needs no extra camera, microphone, or storage permissions. Keep the generated manifest as-is for those actions. The image picker can lose its caller when Android reclaims the activity; retain the shared adapter's recovery handling when reusing its inputs. Files returned by capture can be temporary: move accepted files into your app's permanent storage when that is required. See the installed version's [image_picker setup and recovery instructions](https://pub.dev/packages/image_picker).

If you kept `mediaEnabled: false`, the generated app omits those packages and `lib/core/media/platform/`, uses an unavailable picker factory, and keeps the shared widgets. To enable it in that existing app later, add the three dependencies with `fvm flutter pub add image_picker file_selector video_player`, copy `lib/core/media/platform/` and `lib/core/media/app_media_picker_factory.dart` from the base while adapting package imports if necessary, then add the relevant iOS descriptions shown below. Resolve packages and run analysis as in Step 14. A fresh native launch is needed to use newly added plugins.

For a separate custom camera or audio recorder that directly accesses Android hardware, follow that plugin's permission instructions. If required by that integration, add only the relevant entries directly under `<manifest>` in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.any" android:required="false" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
<uses-feature android:name="android.hardware.microphone" android:required="false" />
```

Include only the capabilities you use. These hardware flags assume the rest of the app works without that hardware. The explicit autofocus flag prevents CAMERA permission from implying required autofocus. See [Android hardware requirements](https://developer.android.com/guide/topics/manifest/uses-feature-element#permissions).

In `ios/Runner/Info.plist`, the relevant keys live inside the top-level `<dict>`. Add missing keys or edit existing ones, adapting the explanations to the actual feature:

```xml
<key>NSCameraUsageDescription</key>
<string>Use the camera to take photos and record videos you choose to share.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Use the microphone to record audio in your videos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Choose photos and videos from your library to share.</string>
```

Request permissions through the selected camera/picker plugin when its feature is used. Some pickers need different or fewer permissions: follow the installed plugin's instructions. If using `permission_handler` through SwiftPM, Podfile permission macros do not configure that integration.

### 13.2 Provider login and deep links

When adding a login provider, use the new app's own registration. Work in this order:

1. Enable the provider in its console, and in Firebase Authentication if that is your auth backend.
2. Register each final Android/iOS ID. For Android certificate fingerprints, run `./gradlew signingReport` from `android` on Mac, or `./gradlew.bat signingReport` there in PowerShell. Register the relevant debug/upload/distribution certificate fingerprints required by the provider.
3. Add the activities and intent filters required by the provider SDK to `android/app/src/main/AndroidManifest.xml`, preserving MainActivity's launcher entry. Add iOS callback URL schemes in `ios/Runner/Info.plist` under `CFBundleURLTypes`, as required by that SDK.
4. For Apple sign-in, add its capability to the new Apple App ID and Xcode Runner target. For verified HTTPS links, configure the new domains and their Android/iOS association files with the domain owner.
5. Add the provider's Flutter package and implement its login flow against the new backend. Exact client IDs, redirects, domains, and callback code come from that integration and must belong to the new app.

### 13.3 Custom native media integrations

If porting an existing custom native media integration, review its Dart lifecycle/channel caller, `MainActivity.kt` hooks, `android/app/src/main/cpp/` bridge, CMake wiring in Gradle, and applicable release rules together. Rewrite JNI names for the new Kotlin package. An activity that loads a custom native library also needs that library's build integration. Adapt system-bar protection colors to the new app's theme.

Provider login and custom native media integrations are separate feature work; the steps above identify the native locations and required inputs. The generator's optional media integration supplies basic selection and validation, without upload/backend contracts or an advanced playback stack.

## 14. Generate code, analyze, and open the new app

**Location: new app root.** After following the sections you need, run:

```powershell
fvm flutter pub get
fvm flutter gen-l10n
fvm dart run build_runner build
fvm flutter analyze
```

Resolve reported analysis errors before continuing. Clean analysis completes ordinary setup validation; it does not prove native compilation, signing, or notification delivery.

When you want to launch on a connected device/emulator, use the matching command:

**Without flavors:**

```powershell
fvm flutter run --dart-define-from-file=config/app.json
```

**With flavors:**

```powershell
fvm flutter run --flavor staging --dart-define-from-file=config/staging.json
fvm flutter run --flavor production --dart-define-from-file=config/production.json
```

Run one at a time. iOS launches run from the Mac. Native changes require a rebuild/relaunch; hot reload alone does not apply them. This guide does not require a web build.

When device verification is requested, exercise the permission action, foreground banner, background notification icon, tap routing, and the oldest supported Android version. On iOS, verify APNs delivery with a properly signed app. Also verify the retained update, offline, language, and theme flows. Do not assume an analysis pass covers those checks.

Before the first release, set the version/build number in `pubspec.yaml`, configure the app's own store IDs in its config, and confirm release signing and network logging settings. Building/uploading a release is a separate action.

---

**Using AI:** Ask `$create-flutter-project-from-base` to create the app with your name, IDs, destination, and settings. Then name the optional integrations you want and point the AI to this guide. All setup changes should be made in the new app.

The generator's full reference remains in [README.md](README.md). Native/plugin instructions were checked against the base and the linked primary documentation on 15 September 2026; check plugin instructions when selecting different versions.
