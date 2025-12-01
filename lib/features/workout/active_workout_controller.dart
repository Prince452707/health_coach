import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/services/gamification_service.dart';
import 'package:health_coach/data/models/workout_log.dart';

class ActiveWorkoutController extends GetxController {
  final currentExercise = ''.obs;
  final currentSet = 1.obs;
  final totalSets = 3.obs;
  final isResting = false.obs;
  final timeRemaining = 0.obs;
  final isActive = false.obs;

  Timer? _timer;
  final FlutterTts _tts = FlutterTts();

  static const int workDuration = 45; // seconds
  static const int restDuration = 30; // seconds

  // Public getter to check if timer is active
  bool get isTimerActive => _timer?.isActive ?? false;

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
  }

  void startWorkout(String exercise, int sets) {
    currentExercise.value = exercise;
    totalSets.value = sets;
    currentSet.value = 1;
    isActive.value = true;
    _startWorkPhase();
  }

  void _startWorkPhase() {
    isResting.value = false;
    timeRemaining.value = workDuration;
    _speak('Start ${currentExercise.value}, set ${currentSet.value}');
    _startTimer();
  }

  void _startRestPhase() {
    isResting.value = true;
    timeRemaining.value = restDuration;
    _speak('Rest for $restDuration seconds');
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeRemaining.value > 0) {
        timeRemaining.value--;

        // Countdown announcements
        if (timeRemaining.value == 10) {
          _speak('10 seconds remaining');
        } else if (timeRemaining.value == 3) {
          _speak('3, 2, 1');
        }
      } else {
        timer.cancel();
        _onPhaseComplete();
      }
    });
  }

  void _onPhaseComplete() {
    if (isResting.value) {
      // Rest complete, move to next set or finish
      if (currentSet.value < totalSets.value) {
        currentSet.value++;
        _startWorkPhase();
      } else {
        _finishWorkout();
      }
    } else {
      // Work complete, start rest
      _startRestPhase();
    }
  }

  Future<void> _finishWorkout() async {
    isActive.value = false;
    _speak('Workout complete! Great job!');
    Get.back();

    try {
      // Calculate approx duration in minutes
      final durationMin =
          ((totalSets.value * (workDuration + restDuration)) / 60).ceil();

      final log = WorkoutLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: currentExercise.value,
        durationMinutes: durationMin,
        date: DateTime.now(),
      );

      await HiveService.saveWorkout(log);

      if (Get.isRegistered<GamificationService>()) {
        await Get.find<GamificationService>().logWorkout(durationMin);
      }
    } catch (e) {
      // ignore
    }

    if (Get.overlayContext != null) {
      Get.snackbar(
        'Workout Complete! 💪',
        'You finished ${totalSets.value} sets of ${currentExercise.value}',
        duration: const Duration(seconds: 3),
        backgroundColor: Get.theme.colorScheme.primaryContainer,
        colorText: Get.theme.colorScheme.onPrimaryContainer,
      );
    }
  }

  void skipPhase() {
    _timer?.cancel();
    _onPhaseComplete();
  }

  void pauseResume() {
    if (_timer?.isActive ?? false) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  void stopWorkout() {
    _timer?.cancel();
    isActive.value = false;
    Get.back();
  }

  Future<void> _speak(String text) async {
    try {
      await _tts.speak(text);
    } catch (e) {
      // TTS might not be available on all devices
    }
  }
}
