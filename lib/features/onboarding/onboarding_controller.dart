import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/services/ai_service.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/services/location_service.dart';
import 'package:health_coach/data/models/diet_plan.dart';
import 'package:health_coach/data/models/user_profile.dart';
import 'package:health_coach/data/models/workout_plan.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';
import 'package:health_coach/features/dashboard/dashboard_screen.dart';
import 'package:health_coach/features/profile/profile_controller.dart';

class OnboardingController extends GetxController {
  final currentStep = 0.obs;
  final name = ''.obs;
  final age = 25.obs;
  final gender = 'male'.obs;
  final weight = 70.0.obs;
  final height = 170.0.obs;
  final goal = 'general_fitness'.obs;
  final targetCalories = 2000.obs;
  final location = 'Detecting...'.obs;
  final country = ''.obs;
  final isLoadingLocation = true.obs;
  final isGeneratingPlans = false.obs;

  final _aiService = AIService();

  @override
  void onInit() {
    super.onInit();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        final place = await LocationService.getLocationName(position);
        location.value = place['city'] ?? 'Unknown';
        country.value = place['country'] ?? 'Unknown';
      } else {
        location.value = 'Unknown';
        country.value = 'Unknown';
      }
    } catch (e) {
      location.value = 'Unknown';
      country.value = 'Unknown';
    } finally {
      isLoadingLocation.value = false;
    }
  }

  void nextStep() {
    if (currentStep.value < 3) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  Future<void> completeOnboarding() async {
    try {
      isGeneratingPlans.value = true;

      final profile = UserProfile(
        name: name.value,
        weightKg: weight.value,
        heightCm: height.value,
        age: age.value,
        gender: gender.value,
        goal: goal.value,
        targetCalories: targetCalories.value,
        onboardingCompleted: true,
        location: location.value,
        country: country.value,
      );

      await HiveService.saveUserProfile(profile);

      // Generate diet plan
      final dietPlanJson = await _aiService.generateDietPlan(profile);
      final dietPlan = DietPlan.fromJson(dietPlanJson);
      await HiveService.saveDietPlan(dietPlan);

      // Generate workout plan
      final workoutPlanJson = await _aiService.generateWorkoutPlan(profile);
      final workoutPlan = WorkoutPlan.fromJson(workoutPlanJson);
      await HiveService.saveWorkoutPlan(workoutPlan);

      Get.snackbar(
        'Success',
        'Your personalized plans are ready!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.put(DashboardController());
      Get.put(ProfileController());
      Get.off(() => const DashboardScreen());
    } catch (e) {
      Get.snackbar('Error', 'Failed to complete onboarding: $e');
    } finally {
      isGeneratingPlans.value = false;
    }
  }
}
