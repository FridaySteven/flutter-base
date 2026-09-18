import 'app_media_picker.dart';
import 'platform/platform_app_media_picker.dart';

final AppMediaPicker _picker = PlatformAppMediaPicker();

AppMediaPicker createAppMediaPicker() => _picker;
