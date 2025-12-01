import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:health_coach/core/services/ai_service.dart';

class HydrationController extends GetxController {
  final waterIntake = 0.obs;
  final dailyGoal = 8; // glasses
  final _aiService = Get.put(AIService());

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  Future<void> _loadData() async {
    final box = await Hive.openBox('hydration');
    final today = DateTime.now().toIso8601String().split('T')[0];
    waterIntake.value = box.get(today, defaultValue: 0);
  }

  Future<void> addWater() async {
    waterIntake.value++;
    await _saveData();

    if (waterIntake.value == dailyGoal) {
      _safeShowSnackbar('Hydrated! 💧', 'You reached your daily water goal!');
    } else if (waterIntake.value % 2 == 0) {
      // Trigger AI tip every 2 glasses
      _showAiTip();
    }
  }

  Future<void> _showAiTip() async {
    try {
      final tip = await _aiService.getHydrationTip(
        waterIntake.value,
        dailyGoal,
      );
      _safeShowSnackbar(
        'Hydration Tip 💧',
        tip,
        duration: const Duration(seconds: 4),
      );
    } catch (_) {}
  }

  void _safeShowSnackbar(String title, String message, {Duration? duration}) {
    if (Get.overlayContext != null) {
      Get.snackbar(
        title,
        message,
        duration: duration ?? const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.primaryContainer,
        colorText: Get.theme.colorScheme.onPrimaryContainer,
      );
    }
  }

  Future<void> removeWater() async {
    if (waterIntake.value > 0) {
      waterIntake.value--;
      await _saveData();
    }
  }

  Future<void> _saveData() async {
    final box = await Hive.openBox('hydration');
    final today = DateTime.now().toIso8601String().split('T')[0];
    await box.put(today, waterIntake.value);
  }
}
