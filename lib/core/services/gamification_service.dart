import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:health_coach/data/models/user_stats.dart';

class GamificationService extends GetxService {
  final stats = const UserStats().obs;

  static const int xpPerRunKm = 50;
  static const int xpPerWorkoutMin = 10;
  static const int xpPerMeal = 20;

  @override
  void onInit() {
    super.onInit();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final box = await Hive.openBox(AppConstants.boxUserStats);
    final data = box.get('stats');
    if (data != null) {
      stats.value = UserStats.fromMap(Map<String, dynamic>.from(data));
    }
  }

  Future<void> _saveStats() async {
    final box = await Hive.openBox(AppConstants.boxUserStats);
    await box.put('stats', stats.value.toMap());
  }

  Future<void> addXp(int amount) async {
    final currentXp = stats.value.xp + amount;
    final newLevel = _calculateLevel(currentXp);

    final leveledUp = newLevel > stats.value.level;

    stats.value = stats.value.copyWith(xp: currentXp, level: newLevel);

    await _saveStats();

    if (leveledUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _safeShowSnackbar('Level Up! 🎉', 'You reached Level $newLevel!');
      });
    }
  }

  int _calculateLevel(int xp) {
    // Simple formula: Level = sqrt(XP) * 0.1 (adjusted for scale)
    // Level 1: 0-99
    // Level 2: 100
    // Level 10: 10000
    if (xp < 100) return 1;
    return (sqrt(xp) * 0.1).floor() + 1;
  }

  Future<void> logRun(double distanceKm) async {
    final xp = (distanceKm * xpPerRunKm).round();
    stats.value = stats.value.copyWith(totalRuns: stats.value.totalRuns + 1);
    await addXp(xp);
    _checkBadges();
  }

  Future<void> logWorkout(int minutes) async {
    final xp = minutes * xpPerWorkoutMin;
    stats.value = stats.value.copyWith(
      totalWorkouts: stats.value.totalWorkouts + 1,
    );
    await addXp(xp);
    _checkBadges();
  }

  Future<void> logMeal() async {
    stats.value = stats.value.copyWith(totalMeals: stats.value.totalMeals + 1);
    await addXp(xpPerMeal);
    _checkBadges();
  }

  void _checkBadges() {
    final s = stats.value;
    final newBadges = List<String>.from(s.badges);

    if (s.totalRuns >= 1 && !newBadges.contains('first_run')) {
      newBadges.add('first_run');
      _notifyBadge('First Steps', 'Completed your first run!');
    }
    if (s.totalRuns >= 10 && !newBadges.contains('runner_10')) {
      newBadges.add('runner_10');
      _notifyBadge('Road Runner', 'Completed 10 runs!');
    }
    if (s.totalWorkouts >= 5 && !newBadges.contains('gym_rat_5')) {
      newBadges.add('gym_rat_5');
      _notifyBadge('Gym Rat', 'Completed 5 workouts!');
    }
    if (s.level >= 5 && !newBadges.contains('level_5')) {
      newBadges.add('level_5');
      _notifyBadge('Rising Star', 'Reached Level 5!');
    }

    if (newBadges.length != s.badges.length) {
      stats.value = s.copyWith(badges: newBadges);
      _saveStats();
    }
  }

  void _notifyBadge(String title, String desc) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _safeShowSnackbar('New Badge Unlocked! 🏆', '$title: $desc');
    });
  }

  void _safeShowSnackbar(String title, String message) {
    if (Get.overlayContext != null) {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
      );
    } else {
      debugPrint('Snackbar: $title - $message');
    }
  }

  double get progressToNextLevel {
    // This is a rough approximation for the progress bar
    // Ideally we'd have a precise table or formula
    return (stats.value.xp % 1000) / 1000.0;
  }
}
