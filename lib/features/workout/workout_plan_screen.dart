import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/theme/app_colors.dart';
import 'package:health_coach/core/widgets/glass_card.dart';
import 'package:health_coach/core/widgets/gradient_button.dart';
import 'package:health_coach/core/services/ai_service.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/features/workout/active_workout_screen.dart';
import 'package:health_coach/data/models/workout_plan.dart';
import 'package:health_coach/data/models/workout_log.dart';
import 'package:health_coach/core/services/gamification_service.dart';

class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  WorkoutPlan? workoutPlan;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    setState(() => isLoading = true);
    workoutPlan = await HiveService.getWorkoutPlan();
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
      final planJson = await aiService.generateWorkoutPlan(profile);
      final newPlan = WorkoutPlan.fromJson(planJson);

      await HiveService.saveWorkoutPlan(newPlan);

      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      await _loadPlan();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout plan regenerated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to regenerate plan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _logExercise(ExerciseItem exercise) async {
    try {
      // Estimate duration: (sets * reps * 4s per rep + sets * rest) / 60
      final durationSeconds =
          (exercise.sets * exercise.reps * 4) +
          (exercise.sets * exercise.restSeconds);
      final durationMin = (durationSeconds / 60).ceil();
      final finalDuration = durationMin > 0 ? durationMin : 5; // Min 5 mins

      final log = WorkoutLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: exercise.name,
        durationMinutes: finalDuration,
        date: DateTime.now(),
      );

      await HiveService.saveWorkout(log);

      if (Get.isRegistered<GamificationService>()) {
        await Get.find<GamificationService>().logWorkout(finalDuration);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged ${exercise.name} ($finalDuration min)'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to log exercise')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Workout Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _regeneratePlan,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : workoutPlan == null
          ? _buildEmptyState()
          : _buildPlanContent(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.secondaryGradient),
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
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'No workout plan yet',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Generate your personalized AI-powered workout plan',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                GradientButton(
                  text: 'Generate Plan',
                  icon: Icons.auto_awesome,
                  gradient: AppColors.primaryGradient,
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
    final plan = workoutPlan!;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(gradient: AppColors.secondaryGradient),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Workout Plan',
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
              ...plan.weeklyPlan.map((dayPlan) => _buildDayPlan(dayPlan)),
              const SizedBox(height: 100),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildDayPlan(DailyWorkoutPlan dayPlan) {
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
                gradient: AppColors.secondaryGradient,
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
              dayPlan.dayName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              '${dayPlan.focus} • ${dayPlan.totalDurationMinutes} min',
              style: TextStyle(color: Get.theme.colorScheme.onSurfaceVariant),
            ),
            children: [
              if (dayPlan.exercises.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.successGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.beach_access, color: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rest Day',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Recovery is important!',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...dayPlan.exercises.map(
                  (exercise) => _buildExerciseItem(exercise),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseItem(ExerciseItem exercise) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.fitness_center,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise.sets} sets × ${exercise.reps} reps',
                    style: TextStyle(
                      color: Get.theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  if (exercise.restSeconds > 0)
                    Text(
                      'Rest: ${exercise.restSeconds}s',
                      style: TextStyle(
                        color: Get.theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  if (exercise.notes.isNotEmpty)
                    Text(
                      exercise.notes,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                        color: Get.theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.green, size: 20),
              ),
              onPressed: () => _logExercise(exercise),
              tooltip: 'Quick Log',
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: () {
                Get.to(
                  () => ActiveWorkoutScreen(
                    exercise: exercise.name,
                    sets: exercise.sets,
                  ),
                );
              },
              tooltip: 'Start Workout',
            ),
          ],
        ),
      ),
    );
  }
}
