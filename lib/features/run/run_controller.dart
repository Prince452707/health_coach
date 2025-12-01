import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/core/services/location_service.dart';
import 'package:health_coach/core/services/gamification_service.dart';
import 'package:health_coach/data/models/run_session.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';
import 'package:pedometer/pedometer.dart';

class RunController extends GetxController {
  final mapController = MapController();
  final points = <LatLng>[].obs;
  final distance = 0.0.obs;
  final speed = 0.0.obs;
  final pace = '0:00'.obs;
  final calories = 0.obs;
  final duration = const Duration().obs;
  final isTracking = false.obs;
  final isPaused = false.obs;
  final currentPosition = const LatLng(28.6139, 77.2090).obs;
  final weight = 70.0.obs;

  // Treadmill Mode
  final isTreadmillMode = false.obs;
  final steps = 0.obs;
  late Stream<StepCount> _stepCountStream;
  late Stream<PedestrianStatus> _pedestrianStatusStream;
  int _initialSteps = 0;
  // Average stride length in meters (can be refined based on height/gender)
  final double _strideLength = 0.762;

  // Advanced Features
  final splits = <String>[].obs;
  final coloredPolylines = <Polyline>[].obs;

  // Ghost Runner
  final ghostDistance = 0.0.obs;
  final ghostPace = const Duration(minutes: 6).obs; // Target 6:00 min/km
  final ghostPosition = Rxn<LatLng>();

  // Interval Training
  final isIntervalMode = false.obs;
  final intervalPhase = 'Run'.obs; // Run or Walk
  final intervalTimeRemaining = 0.obs;
  static const int runInterval = 180; // 3 min
  static const int walkInterval = 60; // 1 min

  // Accumulate distance in meters to avoid precision loss
  double _totalDistanceMeters = 0;
  int _lastKmReported = 0;

  StreamSubscription<Position>? _stream;
  Timer? _timer, _uiTimer, _pauseTimer;
  final FlutterTts _tts = FlutterTts();

  @override
  void onInit() {
    super.onInit();
    _init();
    _initPedometer();
  }

  @override
  void onClose() {
    _stream?.cancel();
    _timer?.cancel();
    _uiTimer?.cancel();
    _pauseTimer?.cancel();
    super.onClose();
  }

  Future<void> _init() async {
    try {
      final profile = await HiveService.getUserProfile();
      weight.value = profile.weightKg;

      final pos = await LocationService.getCurrentPosition();
      if (pos != null) {
        currentPosition.value = LatLng(pos.latitude, pos.longitude);
        mapController.move(currentPosition.value, 16);
      }
    } catch (e) {
      if (Get.overlayContext != null) {
        Get.snackbar('Error', 'Initialization failed: $e');
      }
    }
  }

  void _initPedometer() {
    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _pedestrianStatusStream.listen(
      (status) {},
      onError: (error) => print('Pedometer Error: $error'),
    );

    _stepCountStream = Pedometer.stepCountStream;
    _stepCountStream.listen((event) {
      if (isTracking.value && isTreadmillMode.value && !isPaused.value) {
        if (_initialSteps == 0) _initialSteps = event.steps;
        steps.value = event.steps - _initialSteps;

        // Calculate distance based on steps
        final newDistanceMeters = steps.value * _strideLength;
        distance.value = newDistanceMeters / 1000;

        // Calculate speed (approximate based on stride and time)
        if (duration.value.inSeconds > 0) {
          final speedMps = newDistanceMeters / duration.value.inSeconds;
          speed.value = speedMps * 3.6; // Convert to km/h
        }
      }
    }, onError: (error) => print('Pedometer Error: $error'));
  }

  Future<void> startRun() async {
    isTracking.value = true;
    isPaused.value = false;
    points.clear();
    distance.value = 0;
    _totalDistanceMeters = 0;
    _lastKmReported = 0;
    duration.value = Duration.zero;
    steps.value = 0;
    _initialSteps = 0;

    if (isTreadmillMode.value) {
      final granted = await LocationService.requestActivityPermission();
      if (!granted) {
        Get.snackbar(
          'Permission Denied',
          'Activity recognition permission is required for Treadmill Mode.',
        );
        isTracking.value = false;
        return;
      }
    }

    // Reset Advanced Features
    splits.clear();
    coloredPolylines.clear();
    ghostDistance.value = 0;
    ghostPosition.value = null;

    if (isIntervalMode.value) {
      intervalPhase.value = 'Run';
      intervalTimeRemaining.value = runInterval;
      _tts.speak('Starting Interval Run. Run for 3 minutes.');
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPaused.value) {
        duration.value = duration.value + const Duration(seconds: 1);

        // Ghost Runner Logic
        final ghostSpeedKmPerSec = 1 / ghostPace.value.inSeconds;
        ghostDistance.value += ghostSpeedKmPerSec;

        // Interval Logic
        if (isIntervalMode.value) {
          if (intervalTimeRemaining.value > 0) {
            intervalTimeRemaining.value--;
          } else {
            _switchIntervalPhase();
          }
        }
      }
    });

    _uiTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      pace.value = _calcPace(distance.value, duration.value);
      calories.value = (distance.value * weight.value * 0.75).round();

      // Check for splits (every 1km)
      final currentKm = distance.value.floor();
      if (currentKm > _lastKmReported && currentKm > 0) {
        _lastKmReported = currentKm;
        final splitTime = _calcPace(1.0, duration.value);
        splits.add(splitTime);
        _tts.speak('Kilometer $currentKm complete. Pace: $splitTime');
      }
    });

    if (!isTreadmillMode.value) {
      _stream = LocationService.getPositionStream().listen((pos) {
        final newPos = LatLng(pos.latitude, pos.longitude);

        if (points.isNotEmpty && !isPaused.value) {
          final d = const Distance().as(
            LengthUnit.Kilometer,
            points.last,
            newPos,
          );
          _totalDistanceMeters += d * 1000;
          distance.value = _totalDistanceMeters / 1000;

          if (pos.speed > 0) {
            speed.value = pos.speed * 3.6;
          }

          if (speed.value < 0.5) {
            _pauseTimer ??= Timer(const Duration(seconds: 30), () {
              if (speed.value < 0.5) isPaused.value = true;
            });
          } else {
            _pauseTimer?.cancel();
            _pauseTimer = null;
          }

          // Heatmap Logic: Add segment with color based on speed
          if (points.isNotEmpty) {
            final color = _getSpeedColor(speed.value);
            coloredPolylines.add(
              Polyline(
                points: [points.last, newPos],
                color: color,
                strokeWidth: 5,
              ),
            );
          }
        }

        points.add(newPos);
        currentPosition.value = newPos;

        if (points.length % 10 == 0 || points.length == 1) {
          mapController.move(newPos, 16);
        }
      });
    }
  }

  void _switchIntervalPhase() {
    if (intervalPhase.value == 'Run') {
      intervalPhase.value = 'Walk';
      intervalTimeRemaining.value = walkInterval;
      _tts.speak('Walk for 1 minute.');
    } else {
      intervalPhase.value = 'Run';
      intervalTimeRemaining.value = runInterval;
      _tts.speak('Run for 3 minutes.');
    }
  }

  Color _getSpeedColor(double speedKmH) {
    if (speedKmH >= 12) return Colors.green;
    if (speedKmH >= 8) return Colors.yellow;
    return Colors.red;
  }

  void togglePause() {
    isPaused.value = !isPaused.value;
  }

  Future<void> stopRun() async {
    try {
      _stream?.cancel();
      _timer?.cancel();
      _uiTimer?.cancel();
      _pauseTimer?.cancel();

      final run = RunSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        distanceKm: distance.value,
        pace: pace.value,
        calories: calories.value,
        duration: _formatDuration(duration.value),
        date: DateTime.now(),
        splits: splits.toList(),
      );

      if (isTreadmillMode.value) {
        // For treadmill, we might want to note it in the session or handle differently
        // But for now, saving as a normal run is fine
      }

      await HiveService.saveRun(run);

      // Gamification
      try {
        final gameService = Get.find<GamificationService>();
        await gameService.logRun(distance.value);
      } catch (_) {}

      if (Get.overlayContext != null) {
        Get.dialog(
          AlertDialog(
            title: const Text('Run Saved!'),
            content: Text(
              'Distance: ${distance.value.toStringAsFixed(2)} km\nPace: ${pace.value}\nCalories: ${calories.value}',
            ),
            actions: [
              TextButton(onPressed: () => Get.back(), child: const Text('OK')),
            ],
          ),
        );
      }

      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadData();
      }
    } catch (e) {
      if (Get.overlayContext != null) {
        Get.snackbar('Error', 'Failed to save run: $e');
      }
    }
  }

  String _calcPace(double d, Duration dur) {
    if (d == 0) return '0:00';
    final minPerKm = dur.inSeconds / 60 / d;
    return '${minPerKm.floor()}:${((minPerKm % 1) * 60).round().toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration d) =>
      '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
