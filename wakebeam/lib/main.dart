import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/alarm/data/models/alarm_model.dart';
import 'features/alarm/data/repositories/alarm_repository.dart';
import 'core/services/notification_service.dart';
import 'core/constants/storage_keys.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(AlarmModelAdapter());
  await AlarmRepository.init();
  final settings = await Hive.openBox(StorageKeys.settingsBox);

  // Initialize Notifications
  await NotificationService.instance.initialize();

  runApp(WakebeamApp(
    showWelcome: settings.get('has_seen_welcome') != true,
    onWelcomeComplete: () => settings.put('has_seen_welcome', true),
  ));
}
