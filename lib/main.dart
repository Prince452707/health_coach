import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workmanager/workmanager.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/services/gamification_service.dart';
import 'package:health_coach/core/theme/app_theme.dart';
import 'package:health_coach/core/services/notification_service.dart';
import 'package:health_coach/features/onboarding/splash_screen.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.boxTips);

    try {
      return true;
    } catch (e) {
      return false;
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await HiveService.init();

  await NotificationService.init();
  await NotificationService.requestPermissions();

  await NotificationService.scheduleHydrationReminders();
  await NotificationService.scheduleMealReminders();
  await NotificationService.scheduleWorkoutReminder();

  Workmanager().initialize(callbackDispatcher);
  Workmanager().registerPeriodicTask(
    'daily-tip',
    'daily-tip',
    frequency: const Duration(hours: 24),
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AI Fitness Coach',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      initialBinding: BindingsBuilder(() {
        Get.put(GamificationService());
      }),
      home: const SplashScreen(),
    );
  }
}
