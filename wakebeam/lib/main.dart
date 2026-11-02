import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/alarm/data/models/alarm_model.dart';
import 'features/alarm/data/repositories/alarm_repository.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(AlarmModelAdapter());
  await AlarmRepository.init();

  // Initialize Notifications
  await NotificationService.instance.initialize();

  runApp(const WakebeamApp());
}
