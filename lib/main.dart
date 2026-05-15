import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:localization/localization.dart';

import 'config/app_config.dart';
import 'services/whisper_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize app-specific services
  await WhisperService.instance.initialize();

  final config = AppConfig();

  // bootstrap() will initialize core services (AppInfoService, etc.)
  await bootstrap(config: config, supportedLocales: SupportedLanguages.locales);
}
