// Profile controller handling user profile and notification settings
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/services/gamification_service.dart';
import 'package:health_coach/core/services/notification_service.dart';
import 'package:health_coach/data/models/user_profile.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';

class ProfileController extends GetxController {
  // User profile fields
  final name = 'Athlete'.obs;
  final weight = 70.0.obs;
  final height = 170.0.obs;
  final age = 30.obs;
  final gender = 'other'.obs;
  final goal = 'general_fitness'.obs;
  final targetCalories = 2000.obs;
  final location = 'Unknown'.obs;

  // Notification toggles
  final hydrationNotifications = true.obs;
  final mealNotifications = true.obs;
  final workoutNotifications = true.obs;

  GamificationService? gameService;

  @override
  void onInit() {
    super.onInit();
    try {
      gameService = Get.find<GamificationService>();
    } catch (_) {}
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final data = await HiveService.getUserProfile();
      name.value = data.name;
      weight.value = data.weightKg;
      height.value = data.heightCm;
      age.value = data.age;
      gender.value = data.gender;
      goal.value = data.goal;
      targetCalories.value = data.targetCalories;
      location.value = '${data.location}, ${data.country}';
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile: $e');
    }
  }

  Future<void> saveProfile() async {
    try {
      final currentProfile = await HiveService.getUserProfile();
      final newProfile = currentProfile.copyWith(
        name: name.value,
        weightKg: weight.value,
        heightCm: height.value,
        age: age.value,
        gender: gender.value,
        goal: goal.value,
        targetCalories: targetCalories.value,
      );
      await HiveService.saveUserProfile(newProfile);

      // Small delay to ensure UI context is ready
      await Future.delayed(const Duration(milliseconds: 100));

      Get.snackbar(
        'Success',
        'Profile saved!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Refresh dashboard if it is registered
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadProfile();
      }
    } catch (e) {
      await Future.delayed(const Duration(milliseconds: 100));
      Get.snackbar('Error', 'Failed to save profile: $e');
    }
  }

  // Notification toggle helpers
  Future<void> toggleHydrationNotifications(bool enabled) async {
    hydrationNotifications.value = enabled;
    if (enabled) {
      await NotificationService.scheduleHydrationReminders();
    } else {
      await NotificationService.cancelNotification(0);
    }
  }

  Future<void> toggleMealNotifications(bool enabled) async {
    mealNotifications.value = enabled;
    if (enabled) {
      await NotificationService.scheduleMealReminders();
    } else {
      await NotificationService.cancelNotification(1);
      await NotificationService.cancelNotification(2);
      await NotificationService.cancelNotification(3);
    }
  }

  Future<void> toggleWorkoutNotifications(bool enabled) async {
    workoutNotifications.value = enabled;
    if (enabled) {
      await NotificationService.scheduleWorkoutReminder();
    } else {
      await NotificationService.cancelNotification(4);
    }
  }
}
