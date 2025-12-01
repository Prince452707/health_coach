import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:health_coach/core/services/gamification_service.dart';
import 'package:health_coach/data/models/user_profile.dart';
import 'package:health_coach/data/models/meal_log.dart';
import 'package:health_coach/data/models/workout_log.dart';

class DashboardController extends GetxController {
  final stats = <String, dynamic>{}.obs;
  final isLoading = true.obs;
  final profile = Rx<UserProfile?>(null);
  final dailyTip = ''.obs;
  final hasDietPlan = false.obs;
  final hasWorkoutPlan = false.obs;

  GamificationService? gameService;

  @override
  void onInit() {
    super.onInit();
    try {
      gameService = Get.find<GamificationService>();
    } catch (_) {}
    loadData();
    loadProfile();
    loadDailyTip();
    checkPlans();
  }

  Future<void> checkPlans() async {
    final dietPlan = await HiveService.getDietPlan();
    final workoutPlan = await HiveService.getWorkoutPlan();
    hasDietPlan.value = dietPlan != null;
    hasWorkoutPlan.value = workoutPlan != null;
  }

  Future<void> loadProfile() async {
    try {
      profile.value = await HiveService.getUserProfile();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile: $e');
    }
  }

  Future<void> loadDailyTip() async {
    try {
      final box = Hive.box(AppConstants.boxTips);
      final tipData = box.get('daily');
      if (tipData == null) {
        dailyTip.value = "Let's make today count!";
        return;
      }
      final date = DateTime.tryParse(tipData['date'] ?? '');
      if (date == null || date.day != DateTime.now().day) {
        dailyTip.value = "Loading fresh tip...";
      } else {
        dailyTip.value = tipData['text'] ?? "Let's make today count!";
      }
    } catch (e) {
      dailyTip.value = "Stay strong today!";
    }
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;

      final runs = await HiveService.getRuns();
      final meals = await HiveService.getMeals();
      final workouts = await HiveService.getWorkouts();
      final profileData = await HiveService.getUserProfile();

      // Filter for last 7 days
      final now = DateTime.now();
      final cutoff = now.subtract(const Duration(days: 7));

      final recentRuns = runs.where((r) => r.date.isAfter(cutoff)).toList();
      final recentMeals = meals.where((m) => m.date.isAfter(cutoff)).toList();
      final recentWorkouts = workouts
          .where((w) => w.date.isAfter(cutoff))
          .toList();

      final dist = recentRuns.fold(0.0, (s, r) => s + r.distanceKm);
      final cals = recentMeals.fold(0, (s, m) => s + m.calories);

      stats.value = {
        'runs': recentRuns.length,
        'distance': dist,
        'workouts': recentWorkouts.length,
        'meals': recentMeals.length,
        'avg_cals': recentMeals.isEmpty ? 0 : cals ~/ 7,
        'target': profileData.targetCalories,
        'weight': profileData.weightKg,
      };
    } catch (e) {
      Get.snackbar('Error', 'Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

class MealController extends GetxController {
  final description = ''.obs;
  final calories = 0.obs;
  final mealType = 'lunch'.obs;
  final isLoading = false.obs;

  Future<void> saveMeal() async {
    if (description.value.isEmpty) {
      Get.snackbar('Error', 'Please enter food description');
      return;
    }

    try {
      isLoading.value = true;
      final meal = MealLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        mealType: mealType.value,
        description: description.value,
        calories: calories.value,
        date: DateTime.now(),
      );
      await HiveService.saveMeal(meal);

      // Gamification
      try {
        final gameService = Get.find<GamificationService>();
        await gameService.logMeal();
      } catch (_) {}

      Get.back();
      Get.snackbar(
        'Success',
        'Meal logged!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadData();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save meal: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void reset() {
    description.value = '';
    calories.value = 0;
    mealType.value = 'lunch';
  }
}

class WorkoutController extends GetxController {
  final workoutType = ''.obs;
  final durationMinutes = 0.obs;
  final isLoading = false.obs;

  Future<void> saveWorkout() async {
    if (workoutType.value.isEmpty) {
      Get.snackbar('Error', 'Please enter workout type');
      return;
    }

    try {
      isLoading.value = true;
      final workout = WorkoutLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: workoutType.value,
        durationMinutes: durationMinutes.value,
        date: DateTime.now(),
      );
      await HiveService.saveWorkout(workout);

      // Gamification
      try {
        final gameService = Get.find<GamificationService>();
        await gameService.logWorkout(durationMinutes.value);
      } catch (_) {}

      Get.back();
      Get.snackbar(
        'Success',
        'Workout logged!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadData();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save workout: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void reset() {
    workoutType.value = '';
    durationMinutes.value = 0;
  }
}
