import 'dart:convert';
import 'dart:io';

const _supportedFlutter = '3.44.9';
const _templatePackage = 'flutter_base';
const _encoder = JsonEncoder.withIndent('  ');
const _mediaPackages = ['image_picker', 'file_selector', 'video_player'];
const _disabledMediaPickerFactory = '''
import 'app_media_picker.dart';

AppMediaPicker createAppMediaPicker() => const UnavailableAppMediaPicker();
''';

const _help = '''
Create an independent Android/iOS app from this Flutter base.

Run from the base project with its pinned FVM SDK:
  fvm dart run tool/create_project.dart --config new_project.json
  fvm dart run tool/create_project.dart --config new_project.json --dry-run
  fvm dart run tool/create_project.dart --help

Copy tool/new_project.example.json and edit it first. Required JSON strings:
  projectName, displayName, organization, androidApplicationId, iosBundleId,
  destination (absolute path; its parent must exist and destination must not).

Optional settings:
  apiBaseUrl: HTTPS URL, or empty to leave backend unconfigured
  internetProbeUrl: HTTPS endpoint (default Google generate_204)
  expectedProbeStatusCode: expected 2xx response (default 204)
  updateAndroidId: published Android package ID (default empty)
  updateIosId: numeric App Store ID or bundle ID (default empty)
  storeCountry: two-letter store country (default my)
  updateType: optional or force (default optional)
  defaultLocale: en, id, or zh (default en)
  mediaEnabled: include camera/gallery/file picker integration (default false)
  mediaPhotoLibraryUsageDescription, mediaCameraUsageDescription,
  mediaMicrophoneUsageDescription: optional iOS explanations; empty uses
    app-specific defaults when mediaEnabled is true

Updates are enabled when an update target is supplied. The base's Flutter
version is fixed at 3.44.9. FVM and that SDK must already be installed.
--dry-run leaves the destination untouched and invokes no generation subprocesses.
FVM/Dart may prepare their normal tooling caches before this script starts.
Generation runs pub get, gen-l10n, build_runner, and analyze. It does not build,
run tests, initialize Git, install FVM, or configure credentials/signing.
On failure, the newly created folder is retained for inspection. Existing
destinations are always rejected, including on a retry.
''';

// Covers Dart keywords and Java/Kotlin package hazards. Being conservative here
// prevents identifiers accepted by one platform from breaking another.
const _reserved = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'bool',
  'boolean',
  'break',
  'byte',
  'case',
  'catch',
  'char',
  'class',
  'const',
  'constructor',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'double',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'field',
  'final',
  'finally',
  'float',
  'for',
  'fun',
  'Function',
  'get',
  'goto',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'inline',
  'instanceof',
  'int',
  'interface',
  'internal',
  'is',
  'late',
  'library',
  'long',
  'mixin',
  'native',
  'new',
  'null',
  'object',
  'on',
  'operator',
  'out',
  'override',
  'package',
  'part',
  'private',
  'protected',
  'public',
  'reified',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'short',
  'show',
  'static',
  'strictfp',
  'super',
  'suspend',
  'switch',
  'sync',
  'synchronized',
  'this',
  'throw',
  'throws',
  'transient',
  'true',
  'try',
  'typealias',
  'typedef',
  'val',
  'var',
  'void',
  'volatile',
  'when',
  'while',
  'with',
  'yield',
};

Future<void> main(List<String> arguments) async {
  Directory? createdDestination;
  try {
    final options = _Options.parse(arguments);
    if (options.help) {
      stdout.write(_help);
      return;
    }

    final base = File.fromUri(Platform.script).parent.parent;
    final config = _ProjectConfig.read(File(options.configPath!));
    final template = _Template.read(base);
    if (RegExp(
          '^  ${RegExp.escape(config.projectName)}:',
          multiLine: true,
        ).hasMatch(template.pubspec) ||
        {'collection', 'meta', 'flutter_test'}.contains(config.projectName)) {
      throw const _UsageError(
        'projectName conflicts with a Flutter/base dependency.',
      );
    }
    final destination = _validateDestination(config.destination, base);
    _printSummary(config, template, destination, options.dryRun);
    if (options.dryRun) {
      return;
    }

    final fvm = _Fvm.locate();
    await fvm.checkVersion(base);
    // Recheck immediately before Flutter creates the destination.
    _validateDestination(config.destination, base);
    createdDestination = destination;
    await fvm.run(base, [
      'flutter',
      'create',
      '--empty',
      '--no-pub',
      '--org',
      config.organization,
      '--project-name',
      config.projectName,
      '--platforms',
      'android,ios',
      '--android-language',
      'kotlin',
      destination.path,
    ]);

    await template.copyTo(destination, config);
    await _configureAndroid(destination, config);
    await _configureIos(destination, config);
    await _writeAppConfiguration(destination, config);
    await _writeProjectReadme(destination, config);

    await fvm.run(destination, ['flutter', 'pub', 'get']);
    await fvm.run(destination, ['flutter', 'gen-l10n']);
    await fvm.run(destination, ['dart', 'run', 'build_runner', 'build']);
    await fvm.run(destination, ['flutter', 'analyze']);
    stdout.writeln('\nCreated ${destination.path}');
    stdout.writeln(
      'Dependency resolution, code generation, and analysis passed.',
    );
    stdout.writeln('Native build and device behavior have not been validated.');
    stdout.writeln('Run from the new project:');
    stdout.writeln('  fvm flutter run --dart-define-from-file=config/app.json');
  } on _UsageError catch (error) {
    stderr.writeln('Configuration error: ${error.message}');
    stderr.writeln('Use --help for usage.');
    exitCode = 64;
  } catch (error) {
    stderr.writeln('Generation failed: $error');
    exitCode = 1;
  } finally {
    if (exitCode != 0 && createdDestination != null) {
      stderr.writeln(
        'No rollback was performed. Inspect any files created at:',
      );
      stderr.writeln('  ${createdDestination.path}');
      stderr.writeln(
        'Existing destinations cannot be reused by this generator.',
      );
    }
  }
}

class _Options {
  const _Options({this.configPath, this.dryRun = false, this.help = false});

  final String? configPath;
  final bool dryRun;
  final bool help;

  static _Options parse(List<String> arguments) {
    if (arguments.length == 1 &&
        (arguments.single == '--help' || arguments.single == '-h')) {
      return const _Options(help: true);
    }
    String? configPath;
    var dryRun = false;
    for (var i = 0; i < arguments.length; i++) {
      switch (arguments[i]) {
        case '--config':
          if (configPath != null ||
              i + 1 == arguments.length ||
              arguments[i + 1].startsWith('--')) {
            throw const _UsageError('Provide --config once with a JSON file.');
          }
          configPath = arguments[++i];
        case '--dry-run':
          if (dryRun) {
            throw const _UsageError('Duplicate --dry-run.');
          }
          dryRun = true;
        default:
          throw _UsageError('Unknown argument: ${arguments[i]}');
      }
    }
    if (configPath == null || configPath.trim().isEmpty) {
      throw const _UsageError('A --config JSON file is required.');
    }
    return _Options(configPath: configPath, dryRun: dryRun);
  }
}

class _ProjectConfig {
  _ProjectConfig(Map<String, Object?> json)
    : projectName = _string(json, 'projectName'),
      displayName = _string(json, 'displayName'),
      organization = _string(json, 'organization'),
      androidApplicationId = _string(json, 'androidApplicationId'),
      iosBundleId = _string(json, 'iosBundleId'),
      destination = _string(json, 'destination'),
      apiBaseUrl = _string(json, 'apiBaseUrl', fallback: ''),
      internetProbeUrl = _string(
        json,
        'internetProbeUrl',
        fallback: 'https://www.gstatic.com/generate_204',
      ),
      expectedProbeStatusCode = json['expectedProbeStatusCode'] ?? 204,
      updateAndroidId = _string(json, 'updateAndroidId', fallback: ''),
      updateIosId = _string(json, 'updateIosId', fallback: ''),
      storeCountry = _string(json, 'storeCountry', fallback: 'my'),
      defaultLocale = _string(json, 'defaultLocale', fallback: 'en'),
      mediaEnabled = _boolean(json, 'mediaEnabled', fallback: false),
      mediaPhotoLibraryUsageDescription = _string(
        json,
        'mediaPhotoLibraryUsageDescription',
        fallback: '',
      ),
      mediaCameraUsageDescription = _string(
        json,
        'mediaCameraUsageDescription',
        fallback: '',
      ),
      mediaMicrophoneUsageDescription = _string(
        json,
        'mediaMicrophoneUsageDescription',
        fallback: '',
      ),
      updateType = _string(json, 'updateType', fallback: 'optional') {
    final unknown = json.keys.toSet().difference({
      'projectName',
      'displayName',
      'organization',
      'androidApplicationId',
      'iosBundleId',
      'destination',
      'apiBaseUrl',
      'internetProbeUrl',
      'expectedProbeStatusCode',
      'updateAndroidId',
      'updateIosId',
      'storeCountry',
      'defaultLocale',
      'updateType',
      'mediaEnabled',
      'mediaPhotoLibraryUsageDescription',
      'mediaCameraUsageDescription',
      'mediaMicrophoneUsageDescription',
    });
    if (unknown.isNotEmpty) {
      throw _UsageError('Unknown configuration keys: ${unknown.join(', ')}');
    }
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(projectName) ||
        _reserved.contains(projectName) ||
        {'flutter', 'dart', _templatePackage}.contains(projectName) ||
        projectName.length > 64) {
      throw const _UsageError(
        'projectName must be a new lower_snake_case Dart package name, '
        'start with a letter, and not be a reserved word (max 64 characters).',
      );
    }
    if (displayName.isEmpty ||
        displayName.length > 100 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(displayName) ||
        displayName.contains(r'$(')) {
      throw const _UsageError(
        'displayName must be 1-100 characters without control characters '
        'or Xcode build-variable syntax.',
      );
    }
    _validateAndroidId(organization, 'organization');
    _validateAndroidId(androidApplicationId, 'androidApplicationId');
    _validateIosId(iosBundleId, 'iosBundleId');
    if (apiBaseUrl.isNotEmpty) {
      _validateHttps(apiBaseUrl, 'apiBaseUrl');
    }
    _validateHttps(internetProbeUrl, 'internetProbeUrl');
    if (expectedProbeStatusCode is! int ||
        (expectedProbeStatusCode as int) < 200 ||
        (expectedProbeStatusCode as int) > 299) {
      throw const _UsageError(
        'expectedProbeStatusCode must be an integer 200-299.',
      );
    }
    if (updateAndroidId.isNotEmpty) {
      _validateAndroidId(updateAndroidId, 'updateAndroidId');
    }
    if (updateIosId.isNotEmpty &&
        !RegExp(r'^[1-9][0-9]*$').hasMatch(updateIosId)) {
      _validateIosId(updateIosId, 'updateIosId');
    }
    if (!RegExp(r'^[a-z]{2}$').hasMatch(storeCountry)) {
      throw const _UsageError(
        'storeCountry must contain two lowercase letters.',
      );
    }
    if (!{'en', 'id', 'zh'}.contains(defaultLocale)) {
      throw const _UsageError('defaultLocale must be en, id, or zh.');
    }
    if (!{'optional', 'force'}.contains(updateType)) {
      throw const _UsageError('updateType must be optional or force.');
    }
    for (final entry in mediaUsageDescriptions.entries) {
      if (entry.value.length > 500 || entry.value.contains(r'$(')) {
        throw _UsageError(
          '${entry.key} must be at most 500 characters without '
          'Xcode build-variable syntax.',
        );
      }
    }
  }

  final String projectName;
  final String displayName;
  final String organization;
  final String androidApplicationId;
  final String iosBundleId;
  final String destination;
  final String apiBaseUrl;
  final String internetProbeUrl;
  final Object expectedProbeStatusCode;
  final String updateAndroidId;
  final String updateIosId;
  final String storeCountry;
  final String defaultLocale;
  final String updateType;
  final bool mediaEnabled;
  final String mediaPhotoLibraryUsageDescription;
  final String mediaCameraUsageDescription;
  final String mediaMicrophoneUsageDescription;

  Map<String, String> get mediaUsageDescriptions => {
    'NSPhotoLibraryUsageDescription': mediaPhotoLibraryUsageDescription.isEmpty
        ? 'Choose photos and videos to attach in $displayName.'
        : mediaPhotoLibraryUsageDescription,
    'NSCameraUsageDescription': mediaCameraUsageDescription.isEmpty
        ? 'Take photos and record videos to attach in $displayName.'
        : mediaCameraUsageDescription,
    'NSMicrophoneUsageDescription': mediaMicrophoneUsageDescription.isEmpty
        ? 'Record audio with videos you capture in $displayName.'
        : mediaMicrophoneUsageDescription,
  };

  bool get updatesEnabled =>
      updateAndroidId.isNotEmpty || updateIosId.isNotEmpty;

  static _ProjectConfig read(File file) {
    if (!file.existsSync()) {
      throw _UsageError('Config file does not exist: ${file.path}');
    }
    Object? decoded;
    try {
      final contents = file.readAsStringSync();
      decoded = jsonDecode(
        contents.startsWith('\uFEFF') ? contents.substring(1) : contents,
      );
    } on FormatException catch (error) {
      throw _UsageError('Invalid JSON in ${file.path}: ${error.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const _UsageError('The configuration must be a JSON object.');
    }
    return _ProjectConfig(decoded);
  }
}

String _string(Map<String, Object?> json, String key, {String? fallback}) {
  if (!json.containsKey(key) && fallback != null) {
    return fallback;
  }
  final value = json[key];
  if (value is! String ||
      value != value.trim() ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) {
    throw _UsageError(
      '$key must be a string without outer whitespace or control characters.',
    );
  }
  if (fallback == null && value.isEmpty) {
    throw _UsageError('$key is required.');
  }
  return value;
}

bool _boolean(Map<String, Object?> json, String key, {required bool fallback}) {
  if (!json.containsKey(key)) {
    return fallback;
  }
  final value = json[key];
  if (value is! bool) {
    throw _UsageError('$key must be true or false.');
  }
  return value;
}

void _validateAndroidId(String value, String key) {
  final parts = value.split('.');
  if (value.length > 200 ||
      parts.length < 2 ||
      parts.any(
        (part) =>
            !RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(part) ||
            _reserved.contains(part),
      )) {
    throw _UsageError(
      '$key must be a reverse-domain identifier, with letter-led '
      'segments containing letters, digits, or underscores and no reserved words.',
    );
  }
}

void _validateIosId(String value, String key) {
  if (value.length > 200 ||
      value.split('.').length < 2 ||
      value
          .split('.')
          .any((part) => !RegExp(r'^[a-zA-Z][a-zA-Z0-9-]*$').hasMatch(part))) {
    throw _UsageError(
      '$key must be a reverse-domain identifier with letter-led '
      'segments containing letters, digits, or hyphens.',
    );
  }
}

void _validateHttps(String value, String key) {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.fragment.isNotEmpty) {
    throw _UsageError(
      '$key must be an HTTPS URL without credentials or a fragment. '
      'HTTP development endpoints require app-specific native configuration.',
    );
  }
}

Directory _validateDestination(String path, Directory base) {
  final absolute = Platform.isWindows
      ? RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path)
      : path.startsWith('/');
  if (!absolute) {
    throw const _UsageError('destination must be an absolute path.');
  }
  if (Platform.isWindows &&
      (RegExp(r'[<>:"|?*]').hasMatch(path.substring(2)) ||
          path
              .split(RegExp(r'[\\/]'))
              .skip(1)
              .any(
                (part) =>
                    part.endsWith('.') ||
                    part.endsWith(' ') ||
                    RegExp(
                      r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)',
                      caseSensitive: false,
                    ).hasMatch(part),
              ))) {
    throw const _UsageError(
      'destination contains an unsupported Windows path segment.',
    );
  }
  final destination = Directory.fromUri(
    Directory(path).absolute.uri.normalizePath(),
  );
  if (FileSystemEntity.typeSync(destination.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw _UsageError('destination already exists: ${destination.path}');
  }
  if (!destination.parent.existsSync()) {
    throw _UsageError(
      'destination parent must already exist: ${destination.parent.path}',
    );
  }
  final realParent = Directory(destination.parent.resolveSymbolicLinksSync());
  final destinationName = destination.uri.pathSegments
      .where((part) => part.isNotEmpty)
      .last;
  final canonicalDestination = Directory.fromUri(
    realParent.uri.resolveUri(Uri(path: '$destinationName/')),
  );
  final realBase = Directory(base.resolveSymbolicLinksSync());
  if (_isWithin(canonicalDestination, realBase) ||
      _isWithin(realBase, canonicalDestination)) {
    throw const _UsageError(
      'destination must be outside the base and its ancestor directories.',
    );
  }
  // Recheck the resolved target to avoid aliases to an existing directory.
  if (FileSystemEntity.typeSync(
        canonicalDestination.path,
        followLinks: false,
      ) !=
      FileSystemEntityType.notFound) {
    throw _UsageError(
      'Resolved destination already exists: ${canonicalDestination.path}',
    );
  }
  return canonicalDestination;
}

bool _isWithin(Directory candidate, Directory parent) {
  var candidatePath = candidate.absolute.uri.normalizePath().path;
  var parentPath = parent.absolute.uri.normalizePath().path;
  if (Platform.isWindows) {
    candidatePath = candidatePath.toLowerCase();
    parentPath = parentPath.toLowerCase();
  }
  return candidatePath == parentPath || candidatePath.startsWith(parentPath);
}

class _Template {
  _Template(this.base, this.pubspec, this.files);

  final Directory base;
  final String pubspec;
  final List<File> files;

  static _Template read(Directory base) {
    for (final name in [
      '.fvmrc',
      '.gitignore',
      'pubspec.yaml',
      'pubspec.lock',
      'l10n.yaml',
      'analysis_options.yaml',
      'LICENSE',
      'lib/main.dart',
    ]) {
      if (!File.fromUri(base.uri.resolve(name)).existsSync()) {
        throw _UsageError('Incomplete base: missing $name.');
      }
    }
    final fvm = jsonDecode(
      File.fromUri(base.uri.resolve('.fvmrc')).readAsStringSync(),
    );
    if (fvm is! Map<String, dynamic> || fvm['flutter'] != _supportedFlutter) {
      throw const _UsageError(
        'This generator supports the reviewed Flutter 3.44.9 base only.',
      );
    }
    final pubspec = File.fromUri(
      base.uri.resolve('pubspec.yaml'),
    ).readAsStringSync();
    if (!RegExp(
          r'^name:\s*flutter_base\s*$',
          multiLine: true,
        ).hasMatch(pubspec) ||
        RegExp(r'^\s*path:', multiLine: true).hasMatch(pubspec) ||
        RegExp(r'^dependency_overrides:', multiLine: true).hasMatch(pubspec) ||
        !RegExp(r'^\s+build_runner:', multiLine: true).hasMatch(pubspec)) {
      throw const _UsageError(
        'Use the cleaned flutter_base pubspec with build_runner '
        'and without local path dependencies or dependency overrides.',
      );
    }
    final files = <File>[];
    for (final name in ['lib', 'assets', 'licenses']) {
      final directory = Directory.fromUri(base.uri.resolve('$name/'));
      if (!directory.existsSync()) {
        throw _UsageError('Incomplete base: missing $name/.');
      }
      for (final entity in directory.listSync(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is Link) {
          throw _UsageError(
            'Base copy inputs must not contain links: ${entity.path}',
          );
        }
        if (entity is! File) {
          continue;
        }
        final relative = _relative(base, entity);
        if (relative.startsWith('lib/app/localization/generated/') ||
            relative.endsWith('.g.dart') ||
            relative.endsWith('.gr.dart') ||
            relative.endsWith('.freezed.dart')) {
          continue;
        }
        files.add(entity);
      }
    }
    for (final name in [
      '.fvmrc',
      '.gitignore',
      'l10n.yaml',
      'analysis_options.yaml',
      'pubspec.lock',
      'LICENSE',
    ]) {
      files.add(File.fromUri(base.uri.resolve(name)));
    }
    files.sort((a, b) => a.path.compareTo(b.path));
    return _Template(base, pubspec, files);
  }

  Future<void> copyTo(Directory destination, _ProjectConfig config) async {
    for (final file in filesFor(config)) {
      final relative = _relative(base, file);
      final targetPath = relative == 'LICENSE'
          ? 'licenses/flutter-base-LICENSE.txt'
          : relative;
      final target = File.fromUri(
        destination.uri.resolveUri(Uri(path: targetPath)),
      );
      await target.parent.create(recursive: true);
      if (relative == '.gitignore') {
        final freshIgnores = await target.exists()
            ? await target.readAsString()
            : '';
        await target.writeAsString(
          '$freshIgnores\n# Reusable base exclusions\n${await file.readAsString()}',
        );
      } else if (!config.mediaEnabled &&
          relative == 'lib/core/media/app_media_picker_factory.dart') {
        await target.writeAsString(_disabledMediaPickerFactory);
      } else if (relative.endsWith('.dart')) {
        final content = await file.readAsString();
        await target.writeAsString(
          content.replaceAll(
            'package:$_templatePackage/',
            'package:${config.projectName}/',
          ),
        );
      } else {
        await file.copy(target.path);
      }
    }
    var newPubspec = _replaceExact(
      pubspec,
      RegExp(r'^name:\s*flutter_base\s*$', multiLine: true),
      'name: ${config.projectName}',
      'pubspec package name',
    );
    newPubspec = _replaceExact(
      newPubspec,
      RegExp(r'^description:[^\r\n]*', multiLine: true),
      'description: ${jsonEncode('${config.displayName} application.')}',
      'pubspec description',
    );
    newPubspec = _replaceExact(
      newPubspec,
      RegExp(r'^version:[^\r\n]*', multiLine: true),
      'version: 1.0.0+1',
      'pubspec version',
    );
    if (!config.mediaEnabled) {
      for (final package in _mediaPackages) {
        newPubspec = _replaceExact(
          newPubspec,
          RegExp('^  $package:[^\\r\\n]*[\\r\\n]+', multiLine: true),
          '',
          'optional media dependency $package',
        );
      }
    }
    await File.fromUri(
      destination.uri.resolve('pubspec.yaml'),
    ).writeAsString(newPubspec);
  }

  Iterable<File> filesFor(_ProjectConfig config) => files.where((file) {
    final relative = _relative(base, file);
    // Resolve a new lockfile when removing plugins so generated apps do not
    // inherit obsolete native integrations or unrelated transitive packages.
    return config.mediaEnabled ||
        (relative != 'pubspec.lock' &&
            !relative.startsWith('lib/core/media/platform/'));
  });
}

String _relative(Directory base, File file) =>
    file.absolute.uri.path.substring(base.absolute.uri.path.length);

Future<void> _configureAndroid(
  Directory destination,
  _ProjectConfig config,
) async {
  final gradle = File.fromUri(
    destination.uri.resolve('android/app/build.gradle.kts'),
  );
  var source = await gradle.readAsString();
  final namespacePattern = RegExp(r'\bnamespace\s*=\s*"([^"]+)"');
  final oldNamespace = namespacePattern.firstMatch(source)?.group(1);
  if (oldNamespace == null) {
    throw StateError('Generated Android namespace was not found.');
  }
  source = _replaceExact(
    source,
    namespacePattern,
    'namespace = "${config.androidApplicationId}"',
    'Android namespace',
  );
  source = _replaceExact(
    source,
    RegExp(r'\bapplicationId\s*=\s*"[^"]+"'),
    'applicationId = "${config.androidApplicationId}"',
    'Android application ID',
  );
  await gradle.writeAsString(source);

  final oldActivity = File.fromUri(
    destination.uri.resolve(
      'android/app/src/main/kotlin/${oldNamespace.replaceAll('.', '/')}/MainActivity.kt',
    ),
  );
  final newActivity = File.fromUri(
    destination.uri.resolve(
      'android/app/src/main/kotlin/${config.androidApplicationId.replaceAll('.', '/')}/MainActivity.kt',
    ),
  );
  var activitySource = _replaceExact(
    await oldActivity.readAsString(),
    RegExp(r'^package\s+[^\r\n]+', multiLine: true),
    'package ${config.androidApplicationId}',
    'Kotlin activity package',
  );
  activitySource = _replaceExact(
    activitySource,
    RegExp(r'import io\.flutter\.embedding\.android\.FlutterActivity'),
    'import io.flutter.embedding.android.FlutterActivity\n'
        'import io.flutter.embedding.engine.FlutterEngine\n'
        'import io.flutter.plugin.common.MethodChannel',
    'Android lifecycle channel imports',
  );
  // Extend only the fresh scaffold; no source app activity or native identity
  // is copied. Keep this channel in sync with MethodChannelAppExitHandler.
  activitySource = _replaceExact(
    activitySource,
    RegExp(r'class MainActivity\s*:\s*FlutterActivity\(\)\s*(?:\{\s*\})?\s*$'),
    '''class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.lifecycle",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "moveTaskToBack" -> {
                    moveTaskToBack(true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
''',
    'Android lifecycle channel handler',
  );
  await newActivity.parent.create(recursive: true);
  await newActivity.writeAsString(activitySource);
  // Case-only package changes can alias the same file on macOS and Windows.
  final sameActivity = await FileSystemEntity.identical(
    oldActivity.path,
    newActivity.path,
  );
  if (!sameActivity) {
    await oldActivity.delete();
  }

  final manifest = File.fromUri(
    destination.uri.resolve('android/app/src/main/AndroidManifest.xml'),
  );
  var manifestSource = _replaceExact(
    await manifest.readAsString(),
    RegExp(r'android:label="[^"]*"'),
    'android:label="@string/app_name"',
    'Android display label',
  );
  if (!manifestSource.contains('android.permission.INTERNET')) {
    manifestSource = _replaceExact(
      manifestSource,
      RegExp(r'<application\b'),
      '<uses-permission android:name="android.permission.INTERNET"/>\n'
          '    <application',
      'Android application manifest element',
    );
  }
  manifestSource = _replaceExact(
    manifestSource,
    RegExp(r'<application\b'),
    '<application android:allowBackup="false"',
    'Android backup configuration',
  );
  await manifest.writeAsString(manifestSource);
  // Android resource quoting preserves apostrophes, spaces, and literal @/?;
  // backslashes and inner quotes still require Android string escaping.
  final androidName = config.displayName
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"');
  final strings = File.fromUri(
    destination.uri.resolve('android/app/src/main/res/values/app_name.xml'),
  );
  await strings.parent.create(recursive: true);
  await strings.writeAsString(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<resources>\n'
    '    <string name="app_name" formatted="false">"${_xml(androidName)}"</string>\n'
    '</resources>\n',
  );
}

Future<void> _configureIos(Directory destination, _ProjectConfig config) async {
  final project = File.fromUri(
    destination.uri.resolve('ios/Runner.xcodeproj/project.pbxproj'),
  );
  final source = await project.readAsString();
  final identifiers = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;\r\n]+);');
  final matches = identifiers.allMatches(source).toList();
  if (matches.length != 6 ||
      matches
              .where((match) => match.group(1)!.endsWith('.RunnerTests'))
              .length !=
          3) {
    throw StateError(
      'Unexpected Xcode bundle ID layout for Flutter $_supportedFlutter.',
    );
  }
  var configured = source.replaceAllMapped(identifiers, (match) {
    final suffix = match.group(1)!.endsWith('.RunnerTests')
        ? '.RunnerTests'
        : '';
    return 'PRODUCT_BUNDLE_IDENTIFIER = ${config.iosBundleId}$suffix;';
  });
  final appIdentifiers = RegExp(
    'PRODUCT_BUNDLE_IDENTIFIER = ${RegExp.escape(config.iosBundleId)};',
  );
  if (appIdentifiers.allMatches(configured).length != 3 ||
      configured.contains('CODE_SIGN_ENTITLEMENTS')) {
    throw StateError(
      'Unexpected Xcode signing layout for Flutter $_supportedFlutter.',
    );
  }
  configured = configured.replaceAllMapped(
    appIdentifiers,
    (match) =>
        'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n'
        '\t\t\t\t${match.group(0)}',
  );
  // Flutter can suggest a locally remembered team on macOS; each app owner
  // selects signing explicitly, so do not carry that suggestion into this app.
  configured = configured.replaceAll(
    RegExp(r'^\s*DEVELOPMENT_TEAM = [^;\r\n]+;[\r\n]*', multiLine: true),
    '',
  );
  await project.writeAsString(configured);
  final scheme = File.fromUri(
    destination.uri.resolve(
      'ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme',
    ),
  );
  var schemeSource = _replaceExact(
    await scheme.readAsString(),
    RegExp(r'   version = "1\.3">'),
    '   version = "1.7">',
    'iOS scheme format version',
  );
  // Match the base's debug setting without copying native project identities.
  schemeSource = _replaceExact(
    schemeSource,
    RegExp(r'   </LaunchAction>'),
    '      <MetalAPIValidationSettings\n'
        '         isEnabled = "No">\n'
        '      </MetalAPIValidationSettings>\n'
        '   </LaunchAction>',
    'iOS launch action closing tag',
  );
  await scheme.writeAsString(schemeSource);
  await File.fromUri(
    destination.uri.resolve('ios/Runner/Runner.entitlements'),
  ).writeAsString('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>keychain-access-groups</key>
    <array/>
</dict>
</plist>
''');
  final plist = File.fromUri(destination.uri.resolve('ios/Runner/Info.plist'));
  var info = await plist.readAsString();
  for (final key in ['CFBundleDisplayName', 'CFBundleName']) {
    info = _replaceExact(
      info,
      RegExp('<key>$key</key>\\s*<string>[^<]*</string>'),
      '<key>$key</key>\n\t<string>${_xml(config.displayName)}</string>',
      'iOS $key',
    );
  }
  if (config.mediaEnabled) {
    final descriptions = config.mediaUsageDescriptions.entries
        .map(
          (entry) =>
              '\t<key>${entry.key}</key>\n'
              '\t<string>${_xml(entry.value)}</string>\n',
        )
        .join();
    info = _replaceExact(
      info,
      RegExp(r'</dict>\s*</plist>\s*$'),
      '$descriptions</dict>\n</plist>\n',
      'iOS root plist closing tags',
    );
  }
  await plist.writeAsString(info);
}

String _replaceExact(
  String source,
  RegExp pattern,
  String replacement,
  String label,
) {
  final matches = pattern.allMatches(source).toList();
  if (matches.length != 1) {
    throw StateError('Expected exactly one $label; found ${matches.length}.');
  }
  return source.replaceRange(
    matches.single.start,
    matches.single.end,
    replacement,
  );
}

String _xml(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

Future<void> _writeAppConfiguration(
  Directory destination,
  _ProjectConfig config,
) async {
  final file = File.fromUri(destination.uri.resolve('config/app.json'));
  await file.parent.create(recursive: true);
  await file.writeAsString(
    '${_encoder.convert({'APP_NAME': config.displayName, 'API_BASE_URL': config.apiBaseUrl, 'INTERNET_PROBE_URL': config.internetProbeUrl, 'INTERNET_PROBE_EXPECTED_STATUS_CODE': config.expectedProbeStatusCode, 'NETWORK_TIMEOUT_SECONDS': 20, 'UPLOAD_SEND_TIMEOUT_SECONDS': 5400, 'UPLOAD_RECEIVE_TIMEOUT_SECONDS': 60, 'ENABLE_NETWORK_LOGGING': false, 'ENABLE_INTERNET_STATUS_BANNER': true, 'ENABLE_APP_UPDATE': config.updatesEnabled, 'APP_UPDATE_TYPE': config.updateType, 'APP_UPDATE_ANDROID_ID': config.updateAndroidId, 'APP_UPDATE_IOS_ID': config.updateIosId, 'APP_UPDATE_STORE_COUNTRY': config.storeCountry, 'APP_UPDATE_TEST_VERSION': '', 'DEFAULT_LOCALE': config.defaultLocale})}\n',
  );
}

Future<void> _writeProjectReadme(
  Directory destination,
  _ProjectConfig config,
) async {
  await File.fromUri(destination.uri.resolve('README.md')).writeAsString('''
# ${config.projectName}

Independent Android/iOS Flutter application created from the reusable base.

## Run

Use FVM with Flutter $_supportedFlutter, from this project directory:

```sh
fvm flutter run --dart-define-from-file=config/app.json
```

App configuration lives in `config/app.json`. Supply that define file for every
run or build. It contains public client configuration; never place secrets in
Dart defines. An empty API URL leaves the backend unconfigured.

Ordinary requests use `NETWORK_TIMEOUT_SECONDS` (20 seconds). Multipart file
uploads use `UPLOAD_SEND_TIMEOUT_SECONDS` (5400 seconds) and
`UPLOAD_RECEIVE_TIMEOUT_SECONDS` (60 seconds), while the connection timeout
stays unchanged. Explicit request timeouts that differ from the ordinary
default are preserved. Upload APIs and processing remain app-specific.

Internet checks, the offline banner, saved language/theme selection, and app
updates are included. Languages are English (`en`), Indonesian (`id`), and
Chinese (`zh`). Store update checks are ${config.updatesEnabled ? 'enabled' : 'disabled'}.
Set the new app's published store target and `ENABLE_APP_UPDATE` when ready.
`APP_UPDATE_TYPE` accepts `optional` or `force`; a forced update requires an
accessible store release. `APP_UPDATE_TEST_VERSION` is for local verification
and should be empty for normal store checking.

iOS status-bar tap-to-top is enabled across pages and sheets. Settings includes
a saved interactive swipe-back option (off by default). Home supports pull to
refresh the connection and Android double-back to background the app.
Shared refresh indicators, nested-tab scroll/reselection helpers, and
`AppTabShell` are available for new features; the starter keeps a simple
Home-to-Settings navigation flow. The generated Android activity includes the
`app.lifecycle` method channel used by `AppDoubleBackExitScope`.

Shared media fields, image display/viewing, avatars, and selection presets are
included. Native camera/gallery/file selection is ${config.mediaEnabled ? 'enabled' : 'disabled'}.
Failed network images support automatic and connection-recovery retries. Their
fallback remains visible until a retry successfully decodes an image.
Tap retry is disabled by default. Set `enableTapRetry: true` on
`AppNetworkImage`, `AppImage`, or `AppAvatar` to opt in where needed.
Editable avatars always preserve `onEdit`.
${config.mediaEnabled ? 'The image_picker, file_selector, and video_player integrations and iOS photo library/camera/microphone descriptions are included. Review ios/Runner/Info.plist wording for the actual features before release. Android uses the system pickers without extra storage, camera, or microphone permissions.' : 'Media plugins and their platform adapter are omitted; the gallery shows unavailable selection controls. To opt in when creating another app, set mediaEnabled to true in the generator settings.'}
Uploads, storage APIs, advanced editing, and server-side validation belong to
this app. Generated media choices are source configuration, not runtime flags.

## Maintain

```sh
fvm flutter pub get
fvm flutter gen-l10n
fvm dart run build_runner build
fvm flutter analyze
```

The generator uses freshly generated native folders. Android application ID:
`${config.androidApplicationId}`. iOS bundle ID: `${config.iosBundleId}`.
Native signing, store registration, icons, Firebase/OAuth, deep links, and any
additional permissions are configured independently for this app. iOS builds
require macOS/Xcode. HTTPS is the default; HTTP development endpoints need
explicit native security configuration.

The shared iOS Runner scheme explicitly disables Metal API validation during
debug launches. Schemes duplicated from Runner inherit that setting; enable
it in Xcode when diagnosing Metal rendering issues.

Dependency resolution and analysis are separate from native builds and device
validation. The generator does not build an app or run tests. It does not
initialize Git. Source files belong to this project; future base fixes must be
copied deliberately.

## Third-party notices

The copied Flutter Base code retains its MIT notice in
`licenses/flutter-base-LICENSE.txt`. Flutter's notice is in
`licenses/flutter-LICENSE.txt`, and bundled font licenses remain in
`assets/fonts/Geist-OFL.txt` and `assets/fonts/NotoSansSC-OFL.txt`.
Retain these notices when distributing the corresponding material. These
notices describe the reused material; choose licensing for your own app code
separately. Dependencies retain their respective licenses.
''');
}

void _printSummary(
  _ProjectConfig config,
  _Template template,
  Directory destination,
  bool dryRun,
) {
  stdout.writeln(
    dryRun
        ? 'Dry run: destination unchanged; no generation subprocesses.'
        : 'Creating project:',
  );
  stdout.writeln('  Destination: ${destination.path}');
  stdout.writeln('  Dart package: ${config.projectName}');
  stdout.writeln('  Display name: ${config.displayName}');
  stdout.writeln('  Android application ID: ${config.androidApplicationId}');
  stdout.writeln('  iOS bundle ID: ${config.iosBundleId}');
  stdout.writeln('  Flutter: $_supportedFlutter (FVM), platforms: android,ios');
  stdout.writeln(
    '  Source files: ${template.filesFor(config).length}, plus configured pubspec',
  );
  stdout.writeln('  Default language: ${config.defaultLocale}');
  stdout.writeln(
    '  Media integration: ${config.mediaEnabled ? 'enabled (native pickers + iOS descriptions)' : 'disabled (shared widgets only; plugins omitted)'}',
  );
  stdout.writeln(
    '  App updates: ${config.updatesEnabled ? config.updateType : 'disabled'}',
  );
  stdout.writeln(
    '  Steps: verify SDK, flutter create --empty --no-pub, copy base,',
  );
  stdout.writeln(
    '         configure identity, pub get, gen-l10n, build_runner, analyze.',
  );
}

class _Fvm {
  _Fvm(this.executable);

  final String executable;

  bool get _needsShell =>
      Platform.isWindows &&
      (executable.toLowerCase().endsWith('.bat') ||
          executable.toLowerCase().endsWith('.cmd'));

  static _Fvm locate() {
    final environmentPath = Platform.environment.entries
        .where((entry) => entry.key.toLowerCase() == 'path')
        .map((entry) => entry.value)
        .firstOrNull;
    final directories = (environmentPath ?? '').split(
      Platform.isWindows ? ';' : ':',
    );
    final names = Platform.isWindows
        ? ['fvm.exe', 'fvm.com', 'fvm.cmd', 'fvm.bat']
        : ['fvm'];
    // Prefer a native executable, even if a shell wrapper appears earlier in PATH.
    for (final name in names) {
      for (var directory in directories) {
        if (directory.startsWith('"') && directory.endsWith('"')) {
          directory = directory.substring(1, directory.length - 1);
        }
        if (directory.isEmpty) {
          continue;
        }
        final candidate = File.fromUri(
          Directory(directory).absolute.uri.resolve(name),
        );
        if (candidate.existsSync()) {
          return _Fvm(candidate.path);
        }
      }
    }
    throw StateError(
      'FVM was not found on PATH. Install FVM and Flutter $_supportedFlutter first.',
    );
  }

  void _validateShellArguments(List<String> arguments) {
    if (!_needsShell) {
      return;
    }
    // cmd/bat wrappers require cmd.exe. For those only, reject metacharacters
    // whose expansion could defeat argument quoting. Native executables use
    // argument arrays directly and permit ordinary paths with spaces.
    if ([
      executable,
      ...arguments,
    ].any((value) => RegExp(r'[&|<>^%!"\r\n]').hasMatch(value))) {
      throw StateError(
        'This FVM installation uses a Windows shell wrapper. '
        'Use an FVM executable or paths without shell metacharacters.',
      );
    }
  }

  Future<void> checkVersion(Directory base) async {
    const arguments = ['flutter', '--version', '--machine'];
    _validateShellArguments(arguments);
    final result = await Process.run(
      executable,
      arguments,
      workingDirectory: base.path,
      runInShell: _needsShell,
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        arguments,
        '${result.stdout}\n${result.stderr}',
        result.exitCode,
      );
    }
    final output = result.stdout.toString();
    final start = output.indexOf('{');
    final end = output.lastIndexOf('}');
    final version = start >= 0 && end > start
        ? jsonDecode(output.substring(start, end + 1))
        : null;
    if (version is! Map<String, dynamic> ||
        version['frameworkVersion'] != _supportedFlutter) {
      throw StateError(
        'FVM must resolve Flutter $_supportedFlutter in the base project.',
      );
    }
  }

  Future<void> run(Directory workdir, List<String> arguments) async {
    _validateShellArguments(arguments);
    stdout.writeln(
      '\n[${workdir.path}] fvm ${arguments.map(jsonEncode).join(' ')}',
    );
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workdir.path,
      mode: ProcessStartMode.inheritStdio,
      runInShell: _needsShell,
    );
    final result = await process.exitCode;
    if (result != 0) {
      throw ProcessException(executable, arguments, 'Command failed.', result);
    }
  }
}

class _UsageError implements Exception {
  const _UsageError(this.message);
  final String message;
}
