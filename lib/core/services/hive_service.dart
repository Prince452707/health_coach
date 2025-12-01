import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:health_coach/data/models/user_profile.dart';
import 'package:health_coach/data/models/run_session.dart';
import 'package:health_coach/data/models/meal_log.dart';
import 'package:health_coach/data/models/workout_log.dart';
import 'package:health_coach/data/models/diet_plan.dart';
import 'package:health_coach/data/models/workout_plan.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.boxRuns);
    await Hive.openBox(AppConstants.boxMeals);
    await Hive.openBox(AppConstants.boxWorkouts);
    await Hive.openBox(AppConstants.boxBodyMetrics);
    await Hive.openBox(AppConstants.boxChatHistory);
    await Hive.openBox(AppConstants.boxUserProfile);
    await Hive.openBox(AppConstants.boxTips);
    await Hive.openBox(AppConstants.boxDietPlan);
    await Hive.openBox(AppConstants.boxWorkoutPlan);
    await Hive.openBox(AppConstants.boxUserStats);
    await Hive.openBox('hydration');
  }

  static int getHydrationLog() {
    final box = Hive.box('hydration');
    final today = DateTime.now().toIso8601String().split('T')[0];
    return box.get(today, defaultValue: 0);
  }

  // User Profile
  static Future<UserProfile> getUserProfile() async {
    final box = Hive.box(AppConstants.boxUserProfile);
    final data = box.get('profile');
    if (data != null) {
      return UserProfile.fromMap(Map<String, dynamic>.from(data));
    }
    return const UserProfile(
      name: 'Athlete',
      weightKg: 70.0,
      heightCm: 170.0,
      age: 30,
      gender: 'other',
      goal: 'general_fitness',
      targetCalories: 2000,
      onboardingCompleted: false,
      location: 'Unknown',
      country: 'Unknown',
    );
  }

  static Future<void> saveUserProfile(UserProfile profile) async {
    final box = Hive.box(AppConstants.boxUserProfile);
    await box.put('profile', profile.toMap());
  }

  // Runs
  static Future<List<RunSession>> getRuns() async {
    final box = Hive.box(AppConstants.boxRuns);
    return box.values
        .map((e) => RunSession.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<void> saveRun(RunSession run) async {
    final box = Hive.box(AppConstants.boxRuns);
    await box.put(run.id, run.toMap());
  }

  // Meals
  static Future<List<MealLog>> getMeals() async {
    final box = Hive.box(AppConstants.boxMeals);
    return box.values
        .map((e) => MealLog.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<void> saveMeal(MealLog meal) async {
    final box = Hive.box(AppConstants.boxMeals);
    await box.put(meal.id, meal.toMap());
  }

  // Workouts
  static Future<List<WorkoutLog>> getWorkouts() async {
    final box = Hive.box(AppConstants.boxWorkouts);
    return box.values
        .map((e) => WorkoutLog.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<void> saveWorkout(WorkoutLog workout) async {
    final box = Hive.box(AppConstants.boxWorkouts);
    await box.put(workout.id, workout.toMap());
  }

  // Plans
  static Future<DietPlan?> getDietPlan() async {
    final box = Hive.box(AppConstants.boxDietPlan);
    final data = box.get('current_plan');
    if (data != null) {
      return DietPlan.fromMap(Map<String, dynamic>.from(data));
    }
    return null;
  }

  static Future<void> saveDietPlan(DietPlan plan) async {
    final box = Hive.box(AppConstants.boxDietPlan);
    await box.put('current_plan', plan.toMap());
  }

  static Future<WorkoutPlan?> getWorkoutPlan() async {
    final box = Hive.box(AppConstants.boxWorkoutPlan);
    final data = box.get('current_plan');
    if (data != null) {
      return WorkoutPlan.fromMap(Map<String, dynamic>.from(data));
    }
    return null;
  }

  static Future<void> saveWorkoutPlan(WorkoutPlan plan) async {
    final box = Hive.box(AppConstants.boxWorkoutPlan);
    await box.put('current_plan', plan.toMap());
  }
}
