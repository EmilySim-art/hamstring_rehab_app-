import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/record_repository.dart';
import 'providers/record_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/workout/workout_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.init();

  // 알림을 탭하면 오늘의 운동 화면으로 바로 이동한다.
  notificationService.onWorkoutNotificationTapped = () {
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const WorkoutScreen()),
    );
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(notificationService),
        ),
        ChangeNotifierProvider(
          create: (_) => RecordProvider(RecordRepository()),
        ),
      ],
      child: const RehabApp(),
    ),
  );
}
