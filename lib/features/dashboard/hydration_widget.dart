import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/dashboard/hydration_controller.dart';

class HydrationWidget extends StatelessWidget {
  const HydrationWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HydrationController());

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.water_drop, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Hydration',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: controller.removeWater,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Colors.grey,
                  ),
                  Column(
                    children: [
                      Text(
                        '${controller.waterIntake.value} / ${controller.dailyGoal}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text(
                        'glasses',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: controller.addWater,
                    icon: const Icon(Icons.add_circle_outline),
                    color: Colors.blue,
                    iconSize: 32,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => LinearProgressIndicator(
                value: (controller.waterIntake.value / controller.dailyGoal)
                    .clamp(0.0, 1.0),
                backgroundColor: Colors.blue.shade50,
                color: Colors.blue,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
