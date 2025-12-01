import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/theme/app_colors.dart';
import 'package:health_coach/core/widgets/glass_card.dart';
import 'package:health_coach/core/widgets/gradient_button.dart';
import 'package:health_coach/core/services/ai_service.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/data/models/diet_plan.dart';
import 'package:health_coach/data/models/meal_log.dart';
import 'package:health_coach/core/services/gamification_service.dart';

class DietPlanScreen extends StatefulWidget {
  const DietPlanScreen({Key? key}) : super(key: key);

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  DietPlan? dietPlan;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    setState(() => isLoading = true);
    dietPlan = await HiveService.getDietPlan();
    setState(() => isLoading = false);
  }

  Future<void> _regeneratePlan() async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final profile = await HiveService.getUserProfile();
      final aiService = AIService();
      final planJson = await aiService.generateDietPlan(profile);
      final newPlan = DietPlan.fromJson(planJson);

      await HiveService.saveDietPlan(newPlan);

      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        Get.snackbar(
          'Success',
          'Diet plan regenerated!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      await _loadPlan();
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        Get.snackbar('Error', 'Failed to regenerate plan: $e');
      }
    }
  }

  Future<void> _logMeal(MealItem meal) async {
    try {
      final log = MealLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        mealType: meal.mealType,
        description: meal.items.join(', '),
        calories: meal.calories,
        date: DateTime.now(),
      );

      await HiveService.saveMeal(log);

      // Gamification
      if (Get.isRegistered<GamificationService>()) {
        Get.find<GamificationService>().logMeal();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Meal Logged! 🍎\nAdded ${meal.calories} kcal'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to log meal')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Diet Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _regeneratePlan,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dietPlan == null
          ? _buildEmptyState()
          : _buildPlanContent(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.primaryGradient),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'No diet plan yet',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Generate your personalized AI-powered diet plan',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                GradientButton(
                  text: 'Generate Plan',
                  icon: Icons.auto_awesome,
                  gradient: AppColors.secondaryGradient,
                  onPressed: _regeneratePlan,
                  width: 200,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanContent() {
    final plan = dietPlan!;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(gradient: AppColors.primaryGradient),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Diet Plan',
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      plan.planName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (plan.tips.isNotEmpty) ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.lightbulb,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Tips',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...plan.tips.map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(fontSize: 16)),
                              Expanded(child: Text(tip)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              ...plan.dailyPlans.map((dayPlan) => _buildDayPlan(dayPlan)),
              const SizedBox(height: 100),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildDayPlan(DailyDietPlan dayPlan) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            childrenPadding: const EdgeInsets.only(bottom: 16),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'D${dayPlan.day}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            title: Text(
              'Day ${dayPlan.day}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              'Total: ${dayPlan.totalCalories} kcal',
              style: TextStyle(color: Get.theme.colorScheme.onSurfaceVariant),
            ),
            children: dayPlan.meals
                .map((meal) => _buildMealItem(meal))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMealItem(MealItem meal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: _getMealGradient(meal.mealType),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getMealIcon(meal.mealType),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.mealType.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meal.calories} kcal',
                        style: TextStyle(
                          color: Get.theme.colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...meal.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 6),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          color: Get.theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (meal.time.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Get.theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    meal.time,
                    style: TextStyle(
                      fontSize: 13,
                      color: Get.theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _logMeal(meal),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Log Meal'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Get.theme.colorScheme.primary,
                  side: BorderSide(color: Get.theme.colorScheme.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMealIcon(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }

  Gradient _getMealGradient(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return AppColors.primaryGradient;
      case 'lunch':
        return AppColors.secondaryGradient;
      case 'dinner':
        return AppColors.purpleGradient;
      case 'snack':
        return AppColors.successGradient;
      default:
        return AppColors.accentGradient;
    }
  }
}
