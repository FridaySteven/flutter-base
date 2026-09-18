import 'package:flutter/widgets.dart';

import 'app/base_app.dart';
import 'app/di/service_locator.dart';
import 'core/config/app_config.dart';
import 'core/media/app_media_picker_factory.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  await configureDependencies(config);
  // Cache interrupted Android selections without opening a picker or prompting.
  await createAppMediaPicker().initialize();
  runApp(const BaseApp());
}
