# Repository Guidelines

## Project Structure & Module Organization

This reusable Android/iOS base uses Flutter 3.44.9 through FVM.

- `lib/main.dart` starts the app; `lib/app/` contains composition, GetIt injection, AutoRoute routing, localization, and themes.
- `lib/core/` holds shared networking, storage, connectivity, utilities, and widgets.
- `lib/features/` contains home/settings examples and `app_gate/` with data/domain/presentation layers. Follow this separation for features.
- `lib/l10n/` contains English, Indonesian, and Chinese ARBs; generated translations live in `lib/app/localization/generated/`.
- `assets/` contains fonts; synchronize assets with `pubspec.yaml` and `AppAssets` where applicable.
- `android/` and `ios/` contain native projects; `config/app.json` supplies runtime settings; `tool/` contains the project generator.

## Build, Test, and Development Commands

Run from the repository root using FVM:

- `fvm install`, then `fvm flutter pub get`: install the pinned SDK and resolve dependencies.
- `fvm flutter gen-l10n`: regenerate translations after ARB changes.
- `fvm dart run build_runner build`: regenerate routing code.
- `fvm dart format <changed-paths>`: format changed Dart files.
- `fvm flutter analyze`: required validation after code changes.
- `fvm flutter run --dart-define-from-file=config/app.json`: launch on a device/emulator.
- `fvm flutter build apk --dart-define-from-file=config/app.json`: build Android when requested. iOS builds require macOS/Xcode.

## Coding Style & Naming Conventions

Use two-space indentation, `snake_case.dart` filenames, `UpperCamelCase` types, and `lowerCamelCase` members. Follow `flutter_lints` and strict casts, inference, and raw-type checks in `analysis_options.yaml`. Reuse shared widgets, theme tokens, and localization. Regenerate generated files instead of editing them manually.

## Testing Guidelines

No Dart test suite, test dependency, or coverage threshold is configured. Add tests only when requested; use `flutter_test`, mirror `lib/` under `test/`, name files `*_test.dart`, and run `fvm flutter test`. For routine code changes, stop after successful analysis. Analysis does not prove device behavior. Build or test web only when explicitly requested.

## Commit & Pull Request Guidelines

Use concise imperative commit subjects. PRs should describe behavior changes, validation, relevant issues, and screenshots for UI changes. Do not create branches unless requested.

## Configuration & Agent Instructions

Keep secrets out of compile-time configuration. Generate independent apps with fresh identities using `tool/create_project.dart`; follow `NEW_PROJECT_SETUP.md` and preview with `--dry-run`.

Do not write plans or plan documents unless requested. Postman MCP access is read-only.
