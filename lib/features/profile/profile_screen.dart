import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/profile/profile_controller.dart';
import 'package:health_coach/features/injury/injury_report_screen.dart';
import 'package:health_coach/core/services/auth_service.dart';
import 'package:health_coach/features/auth/login_screen.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (controller.gameService != null)
              Obx(() {
                final stats = controller.gameService!.stats.value;
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Level ${stats.level}',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text('${stats.xp} XP'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: controller.gameService!.progressToNextLevel,
                          backgroundColor: Colors.grey[300],
                          color: Colors.amber,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 16),
                        if (stats.badges.isNotEmpty) ...[
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Badges',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: stats.badges.map((badge) {
                              return Chip(
                                avatar: const Icon(
                                  Icons.emoji_events,
                                  color: Colors.amber,
                                ),
                                label: Text(
                                  badge.replaceAll('_', ' ').toUpperCase(),
                                ),
                                backgroundColor: Colors.amber.withOpacity(0.1),
                              );
                            }).toList(),
                          ),
                        ] else
                          const Text('No badges yet. Start working out!'),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Name'),
              controller: TextEditingController(text: controller.name.value)
                ..selection = TextSelection.collapsed(
                  offset: controller.name.value.length,
                ),
              onChanged: (v) => controller.name.value = v,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: TextInputType.number,
              controller:
                  TextEditingController(
                      text: controller.weight.value.toString(),
                    )
                    ..selection = TextSelection.collapsed(
                      offset: controller.weight.value.toString().length,
                    ),
              onChanged: (v) =>
                  controller.weight.value = double.tryParse(v) ?? 70.0,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              keyboardType: TextInputType.number,
              controller:
                  TextEditingController(
                      text: controller.height.value.toString(),
                    )
                    ..selection = TextSelection.collapsed(
                      offset: controller.height.value.toString().length,
                    ),
              onChanged: (v) =>
                  controller.height.value = double.tryParse(v) ?? 170.0,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
              controller:
                  TextEditingController(text: controller.age.value.toString())
                    ..selection = TextSelection.collapsed(
                      offset: controller.age.value.toString().length,
                    ),
              onChanged: (v) => controller.age.value = int.tryParse(v) ?? 30,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: controller.gender.value,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: ['male', 'female', 'other']
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (v) => controller.gender.value = v!,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: controller.goal.value,
              decoration: const InputDecoration(labelText: 'Goal'),
              items:
                  [
                        'weight_loss',
                        'muscle_gain',
                        'strength',
                        'general_fitness',
                        'endurance',
                      ]
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.replaceAll('_', ' ').toUpperCase()),
                        ),
                      )
                      .toList(),
              onChanged: (v) => controller.goal.value = v!,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Target Calories/day',
              ),
              keyboardType: TextInputType.number,
              controller:
                  TextEditingController(
                      text: controller.targetCalories.value.toString(),
                    )
                    ..selection = TextSelection.collapsed(
                      offset: controller.targetCalories.value.toString().length,
                    ),
              onChanged: (v) =>
                  controller.targetCalories.value = int.tryParse(v) ?? 2000,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Location'),
              subtitle: Text(controller.location.value),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),

            // Report Injury Button
            ElevatedButton.icon(
              onPressed: () => Get.to(() => const InjuryReportScreen()),
              icon: const Icon(Icons.medical_services),
              label: const Text('Report Injury'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Notification Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Hydration Reminders'),
              subtitle: const Text('Hourly reminders to drink water'),
              value: controller.hydrationNotifications.value,
              onChanged: controller.toggleHydrationNotifications,
              secondary: const Icon(Icons.water_drop),
            ),
            SwitchListTile(
              title: const Text('Meal Reminders'),
              subtitle: const Text(
                'Reminders for breakfast, lunch, and dinner',
              ),
              value: controller.mealNotifications.value,
              onChanged: controller.toggleMealNotifications,
              secondary: const Icon(Icons.restaurant),
            ),
            SwitchListTile(
              title: const Text('Workout Reminders'),
              subtitle: const Text('Daily reminder to exercise'),
              value: controller.workoutNotifications.value,
              onChanged: controller.toggleWorkoutNotifications,
              secondary: const Icon(Icons.fitness_center),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: controller.saveProfile,
              child: const Text('Save Profile'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final authService = Get.find<AuthService>();
                await authService.signOut();
                Get.offAll(() => const LoginScreen());
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
