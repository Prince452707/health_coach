import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/workout/active_workout_controller.dart';

class ActiveWorkoutScreen extends StatelessWidget {
  final String exercise;
  final int sets;

  const ActiveWorkoutScreen({Key? key, required this.exercise, this.sets = 3})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ActiveWorkoutController());

    // Start workout when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.startWorkout(exercise, sets);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Workout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: () => _showStopDialog(controller),
          ),
        ],
      ),
      body: Obx(() {
        if (!controller.isActive.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Exercise name
              Text(
                controller.currentExercise.value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Set counter
              Text(
                'Set ${controller.currentSet.value} of ${controller.totalSets.value}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 48),

              // Timer circle
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: CircularProgressIndicator(
                        value: controller.isResting.value
                            ? controller.timeRemaining.value / 30
                            : controller.timeRemaining.value / 45,
                        strokeWidth: 12,
                        backgroundColor: Colors.grey.shade200,
                        color: controller.isResting.value
                            ? Colors.blue
                            : Colors.orange,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          controller.timeRemaining.value.toString(),
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          controller.isResting.value ? 'REST' : 'WORK',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: controller.isResting.value
                                ? Colors.blue
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.pauseResume,
                    icon: Icon(
                      controller.isTimerActive ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(controller.isTimerActive ? 'Pause' : 'Resume'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: controller.skipPhase,
                    icon: const Icon(Icons.skip_next),
                    label: const Text('Skip'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showStopDialog(ActiveWorkoutController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Stop Workout?'),
        content: const Text('Are you sure you want to stop this workout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              controller.stopWorkout();
            },
            child: const Text('Stop', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
