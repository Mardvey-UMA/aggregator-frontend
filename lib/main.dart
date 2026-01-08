import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics/analytics_service.dart';
import 'app.dart';
import 'config/app_config.dart';
import 'core/utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize app configuration
  await AppConfig.initialize();

  // Create provider container to initialize analytics
  final container = ProviderContainer();

  try {
    // Initialize analytics service
    await container.read(analyticsInitializationProvider.future);
    AppLogger.info('Analytics initialized successfully');
  } catch (e, stackTrace) {
    AppLogger.error('Failed to initialize analytics', e, stackTrace);
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const NewsFeedApp(),
    ),
  );
}
