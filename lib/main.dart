import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'package:sanctum/core/services/hive_service.dart';
import 'package:sanctum/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await HiveService.init();
  await NotificationService().initialize();

  runApp(const ProviderScope(child: App()));
}
