---
name: create-flutter-project-from-base
description: Create an independent Android and iOS Flutter app from the reusable Flutter base using its FVM generator, applying the new app identity and configuration. Use when the user asks to start a new project from this base or copy its reusable foundation into a fresh app.
---

# Create a Flutter Project from the Base

Use the base's generator to create a fresh native scaffold and copy the reusable Dart foundation into an independent destination. Use the base checkout supplied by the user. Otherwise, check whether the current working directory contains this repository's `tool/create_project.dart`, `tool/new_project.example.json`, and `README.md`. If it does not, locate the checkout from the conversation context or ask for its path. Do not assume a machine-specific location.

## Establish the inputs

- Read the actual base `README.md`, then run `fvm dart run tool/create_project.dart --help` with the base as the working directory. Treat the current script and configuration example as authoritative; inspect them if the README and behavior disagree.
- Reuse project details already supplied in the conversation. Obtain the intended destination, Dart project name, display name, and organization/native identifiers when they cannot be inferred safely. Do not use the base's sample identifiers for a real app without making that choice clear.
- Honor the requested API endpoint, connectivity probe, default locale, update mode, and store identifiers. Unspecified optional settings can use the documented neutral defaults. Store update checks require the new app's own store targets; a blank target leaves checks disabled for that platform.
- Preserve the base's pinned FVM SDK unless the user asks to change it. Check FVM and the selected SDK are available before generating; if missing, follow the user's existing authorization and local installation policy.

## Generate the project

1. Write a JSON configuration using the current schema in `tool/new_project.example.json`, if that file exists; otherwise use the schema in `--help` and the README. Keep a task-specific config outside the source files being copied. These are public app settings, not a secret store.
2. Ensure the destination does not exist, its parent exists, and it is outside the base. Use a resolved absolute path. Do not overwrite or delete an existing folder to make generation succeed; if the user's chosen path exists, inspect it and obtain a different destination or specific instructions for its contents.
3. From the base directory, run:

   ```powershell
   fvm dart run tool/create_project.dart --config <absolute-config-path> --dry-run
   ```

   Review the resolved identity, destination, configuration, and validation errors. Correct the configuration within the user's requested scope. Dry-run validates and reports without creating a project.
4. When project creation is already authorized and the dry-run matches the request, run the same command without `--dry-run`. An additional confirmation is unnecessary.
5. Let the generator complete dependency resolution, localization, code generation, and analysis. Do not run concurrent Flutter commands against either directory. If it fails, inspect the reported step and the actual destination before retrying. A partial destination must not be silently removed or overwritten.

The generator makes fresh Android and iOS scaffolding. Keep that workflow; do not substitute a full copy of the base's native folders or a global text replacement. Other platforms, flavors, additional integrations, or merging into an existing app need their own requested scope.

## Respect the project boundaries

- Run base-generator commands with the base as the working directory. After creation, run new-app commands explicitly from the destination. Leave the base unchanged while creating a project.
- Do not initialize Git or create a branch unless asked.
- Do not add tests, run web builds, or write extra plan/documentation files unless asked. The generator's analysis is the ordinary completion check; analysis does not validate native builds, permissions, store responses, or device behavior.
- Carry the existing update feature, internet reachability/banner, saved locale switching, theme selection, and architecture through the generator's maintained copy rules. Use shared components and conventions when implementing the user's next features.
- New store listings, Firebase/OAuth registrations, signing identities, credentials, and release setup belong to the new app. Apply supplied configuration only within the requested scope; do not register services, submit releases, or transmit credentials as an implied part of scaffolding.
- Config values passed with `--dart-define-from-file` are compiled into the client. Keep private server credentials outside the application.

## Handoff

Report the created location, app identity, retained features, and actual command results. Explain any unfinished step precisely. Provide the new project's run command from its README, including `--dart-define-from-file=config/app.json`. Mention that the project owns its copied files: future base changes do not update it automatically.
