import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/onboarding/onboarding_controller.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => IndexedStack(
            index: controller.currentStep.value,
            children: [
              _buildWelcomeStep(),
              _buildBasicInfoStep(),
              _buildGoalsStep(),
              _buildGeneratingStep(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber, Colors.orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.fitness_center, size: 100, color: Colors.white),
          const SizedBox(height: 30),
          const Text(
            'Welcome to\nAI Fitness Coach',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Get personalized diet and workout plans based on your location and goals',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
          ),
          const SizedBox(height: 60),
          ElevatedButton(
            onPressed: controller.nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text('Get Started', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Information',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tell us about yourself',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 30),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
            ),
            onChanged: (v) => controller.name.value = v,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.cake),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      controller.age.value = int.tryParse(v) ?? 25,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(
                  () => DropdownButtonFormField<String>(
                    value: controller.gender.value,
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: Icon(Icons.people),
                    ),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      controller.weight.value = double.tryParse(v) ?? 70.0,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Height (cm)',
                    prefixIcon: Icon(Icons.height),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      controller.height.value = double.tryParse(v) ?? 170.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(
            () => ListTile(
              leading: const Icon(Icons.location_on, color: Colors.orange),
              title: const Text('Your Location'),
              subtitle: Text(
                controller.isLoadingLocation.value
                    ? 'Detecting...'
                    : '${controller.location.value}, ${controller.country.value}',
              ),
              trailing: controller.isLoadingLocation.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle, color: Colors.green),
            ),
          ),
          const SizedBox(height: 30),
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: controller.previousStep,
                  child: const Text('Back'),
                ),
                ElevatedButton(
                  onPressed: controller.name.value.isEmpty
                      ? null
                      : controller.nextStep,
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Fitness Goals',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'What do you want to achieve?',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 30),
          Column(
            children: [
              _goalCard(
                'Weight Loss',
                'weight_loss',
                Icons.trending_down,
                'Burn fat and lose weight',
              ),
              const SizedBox(height: 12),
              _goalCard(
                'Muscle Gain',
                'muscle_gain',
                Icons.fitness_center,
                'Build muscle and strength',
              ),
              const SizedBox(height: 12),
              _goalCard(
                'General Fitness',
                'general_fitness',
                Icons.favorite,
                'Stay healthy and active',
              ),
              const SizedBox(height: 12),
              _goalCard(
                'Endurance',
                'endurance',
                Icons.directions_run,
                'Improve stamina and cardio',
              ),
            ],
          ),
          const SizedBox(height: 30),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Target Daily Calories',
              prefixIcon: Icon(Icons.local_fire_department),
              suffixText: 'kcal',
            ),
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                controller.targetCalories.value = int.tryParse(v) ?? 2000,
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: controller.previousStep,
                child: const Text('Back'),
              ),
              ElevatedButton(
                onPressed: controller.completeOnboarding,
                child: const Text('Complete Setup'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goalCard(String title, String value, IconData icon, String subtitle) {
    return Obx(
      () => Card(
        color: controller.goal.value == value ? Colors.orange.shade50 : null,
        child: ListTile(
          leading: Icon(
            icon,
            color: controller.goal.value == value ? Colors.orange : Colors.grey,
            size: 32,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: controller.goal.value == value
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: controller.goal.value == value
              ? const Icon(Icons.check_circle, color: Colors.orange)
              : null,
          onTap: () => controller.goal.value = value,
        ),
      ),
    );
  }

  Widget _buildGeneratingStep() {
    return Obx(
      () => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.amber, Colors.orange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (controller.isGeneratingPlans.value) ...[
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 30),
                const Text(
                  'Creating Your Personal Plans...',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'AI is generating:\n• Custom diet plan with local cuisine\n• Personalized workout routine\n• Tailored recommendations',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
