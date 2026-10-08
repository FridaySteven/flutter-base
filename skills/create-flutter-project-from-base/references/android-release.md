# Android signing and release setup

Use in the new app after generation. Replace `shop-upload` and the sample app identity throughout. Keep an existing app's registered signing arrangement; creating a new project does not justify rotating or replacing an existing key.

## 1. Apply the Android release baseline

Inside the generated `android` block in `android/app/build.gradle.kts`, set `compileSdk = 36`, `ndkVersion = flutter.ndkVersion`, `defaultConfig.minSdk = 24`, and `defaultConfig.targetSdk = 36` for the Aione baseline. Retain `versionCode = flutter.versionCode` and `versionName = flutter.versionName` so `pubspec.yaml` owns version/build values.

Keep Java source/target 17 under `compileOptions`. With the tested Kotlin 2.3.20 plugin, keep/import `org.jetbrains.kotlin.gradle.dsl.JvmTarget` and configure:

```kotlin
kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}
```

Preserve Flutter's generated plugin order and the toolchain combination in [native setup](native-setup.md). Resolve any higher plugin minimum explicitly rather than lowering a dependency's declared requirement.

## 2. Store this app's upload key privately

The Aione layout is project-local and entirely ignored:

```text
<new-app>/
  .credential/
    shop-upload.jks
    shop-upload-certificate.pem
  android/
    key.properties
```

Set the exclusions from [native setup](native-setup.md) **before** creating files. An organization-managed location outside the checkout also works; in that case set its actual path in `key.properties`. For an existing app, restore its known key/properties and verify its alias/certificate without displaying passwords. Keep recoverable private backups of the key **and** its properties; an ignored folder is not a backup.

For a new app requiring a new key, use the JDK's `keytool`. If missing from PATH, locate the Java installation with `fvm flutter doctor -v` and use the sibling keytool executable. Example from the app root on macOS/Linux:

```sh
(
  set -eu
  umask 077
  mkdir -p .credential
  if [ -e .credential/shop-upload.jks ]; then
    echo 'Upload key already exists; use it instead of replacing it.' >&2
    exit 1
  fi
  keytool -genkeypair -v -storetype JKS -keyalg RSA -keysize 2048 \
    -validity 10000 -alias shop-upload -keystore .credential/shop-upload.jks
  keytool -exportcert -rfc -alias shop-upload \
    -keystore .credential/shop-upload.jks \
    -file .credential/shop-upload-certificate.pem
)
```

Enter the store/key passwords and certificate owner details interactively; keep the passwords in the organization's private vault. If automating creation within the authorized task, generate passwords cryptographically, use private files or secret-backed environment input for keytool, and write the properties directly without printing secrets or embedding them in command history. Do not invent legal certificate owner details when they matter to the app owner. On Windows, use equivalent PowerShell directory/existence checks and the same keytool flags; use forward slashes in properties paths.

The PEM is the public upload certificate, not the private key. Play App Signing distinguishes the upload certificate from the certificate used for apps distributed by Google; provider registrations may need the distribution certificate separately. Follow [Android app signing](https://developer.android.com/studio/publish/app-signing) when setting up those registrations.

## 3. Write local properties without logging secrets

Create `android/key.properties` privately with the actual values:

```properties
storePassword=REPLACE_WITH_STORE_PASSWORD
keyPassword=REPLACE_WITH_KEY_PASSWORD
keyAlias=shop-upload
storeFile=../../.credential/shop-upload.jks
```

With `file(storeFile)` in the app Gradle module, the relative path resolves from **`android/app`**, not the project root or `android/`. The `../../` is intentional. The file holding these values is found separately with `rootProject.file("key.properties")`, relative to `android/`.

Escape Java-properties special characters in passwords, especially backslashes and leading whitespace; generated passwords can use a properties-safe alphabet. Do not leave the example password text as real credentials. Use private filesystem permissions (for example, `chmod 600 android/key.properties .credential/shop-upload.jks` on macOS/Linux) and backup/restore the layout privately on another machine. See [Flutter keystore configuration](https://docs.flutter.dev/deployment/android#reference-the-keystore-from-the-app).

## 4. Fail release builds when signing is incomplete

In `android/app/build.gradle.kts`, add `import java.util.Properties` before `plugins`, then add after the plugins and before `android`:

```kotlin
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.isFile) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val releaseKeystoreFile = keystoreProperties.getProperty("storeFile")
    ?.takeIf { it.isNotBlank() }
    ?.let { file(it) }

val validateReleaseSigning = tasks.register("validateReleaseSigning") {
    group = "verification"
    description = "Checks this app's release signing configuration."
    doLast {
        val missingProperties = listOf(
            "keyAlias", "keyPassword", "storeFile", "storePassword",
        ).filter { keystoreProperties.getProperty(it).isNullOrBlank() }
        val validationError = when {
            !keystorePropertiesFile.isFile ->
                "Release signing requires android/key.properties. See android/RELEASE.md."
            missingProperties.isNotEmpty() ->
                "Release signing is missing properties: " + missingProperties.joinToString(", ")
            releaseKeystoreFile?.isFile != true ->
                "Release keystore not found; check storeFile in android/key.properties."
            else -> null
        }
        if (validationError != null) throw GradleException(validationError)
    }
}
```

Inside `android`, add/merge a release signing configuration and replace the generated release block's debug signing assignment:

```kotlin
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties.getProperty("keyAlias")
        keyPassword = keystoreProperties.getProperty("keyPassword")
        storeFile = releaseKeystoreFile
        storePassword = keystoreProperties.getProperty("storePassword")
    }
}
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
        isMinifyEnabled = true
        isShrinkResources = true
        ndk {
            debugSymbolLevel = "FULL"
        }
        proguardFiles(
            getDefaultProguardFile("proguard-android-optimize.txt"),
            "proguard-rules.pro",
        )
    }
}
```

After `android`, wire the check to **every release flavor**, retaining the generated Flutter block:

```kotlin
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        val variantName = variant.name.replaceFirstChar { it.uppercaseChar() }
        tasks.matching { it.name == "pre${variantName}Build" }.configureEach {
            dependsOn(validateReleaseSigning)
        }
    }
}
```

Missing credentials must fail Release with an actionable message while Debug and Profile remain usable without them. There is no fallback from release signing to the debug key. Checking required values/file existence does not verify passwords or the key alias; an actual signed build is the stronger check. See [Flutter Gradle signing](https://docs.flutter.dev/deployment/android#configure-signing-in-gradle).

## 5. Keep release shrinking compatible with native code

Create/merge `android/app/proguard-rules.pro`:

```proguard
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable
-keepclasseswithmembernames class * {
    native <methods>;
}
```

Flutter/plugins contribute consumer rules. Add focused rules for enabled reflection/JNI integrations when needed; do not keep every class merely to make a build succeed. Aione suppresses optional `com.google.android.play.core.**` warnings because it has no deferred components. Apply that suppression only after confirming the unresolved classes are optional for the new app; do not suppress missing required dependencies.

Retain R8 mapping files and native debug symbols with the exact version/build. `FULL` includes available symbols; it cannot reconstruct symbols already stripped from a third-party library. Dart obfuscation is a separate optional choice with its own `--split-debug-info` artifacts.

## 6. Build and verify when native validation is requested

From the new app root, one command at a time:

```sh
fvm flutter build appbundle --release --flavor production \
  --dart-define-from-file=config/production.json
fvm flutter build apk --release --flavor production \
  --dart-define-from-file=config/production.json
```

Use `staging` with `config/staging.json` for staging checks. With the tested flavored layout, expect the production AAB at `build/app/outputs/bundle/productionRelease/app-production-release.aab` and the APK at `build/app/outputs/flutter-apk/app-production-release.apk`; confirm actual output paths in the build log. Update `pubspec.yaml`'s version/build for each store upload.

When validating the full native setup:

- Build an Android Debug and Profile variant without release credentials in an isolated copy to prove the release check does not block development. Check a Release build rejects missing/malformed properties and a nonexistent key. Never temporarily remove a real app's key to do this.
- Build both release flavors and a minified production APK with the app's own key, or a clearly isolated temporary validation key. Temporary keys/artifacts must not become the app's real store credentials or release. Remove only temporary files created for the check.
- Inspect each merged manifest/application identity with SDK `apkanalyzer`/`aapt2` or `bundletool`; confirm flavor ID, version/build, SDK 24/36 for this baseline, backup settings, release networking permissions, and disabled debugging.
- Verify the APK with SDK `apksigner verify --verbose --print-certs`; compare its public signing certificate to the expected upload certificate. Verify the AAB's JAR signature separately (for example, `jarsigner -verify`) and inspect `BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map` and `BUNDLE-METADATA/com.android.tools.build.debugsymbols/`.
- Check both ELF alignment of every bundled 64-bit `.so` and APK ZIP alignment. Use the SDK's `zipalign -c -P 16 -v 4 <apk>` and the NDK/official ELF checking tools. Check the AAB's page-alignment configuration with `bundletool dump config`; test APKs produced from the bundle too. ZIP alignment alone does not prove library or runtime compatibility. Follow the current [Android 16 KB verification workflow](https://developer.android.com/guide/practices/page-sizes).
- Cold-launch the minified build, exercise startup/settings/networking and relevant native integrations, and check logs. For 16 KB validation, use a 16 KB device/emulator (`adb shell getconf PAGE_SIZE` should show `16384`) with compatibility/backcompat mode disabled according to the official workflow. Keep a temporary validation emulator separate from the user's normal device.

Do not claim native validation solely from Flutter analysis, or store readiness solely from a signed local build. Document actual successes and unresolved icons/listings/service registrations in the new app's `android/RELEASE.md` and README.
