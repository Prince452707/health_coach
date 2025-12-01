import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/theme/app_colors.dart';
import 'package:health_coach/core/widgets/glass_card.dart';
import 'package:health_coach/core/widgets/rich_stat_card.dart';
import 'package:health_coach/core/widgets/floating_nav_bar.dart';

import 'package:health_coach/features/chat/ai_chat_screen.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';
import 'package:health_coach/features/diet/diet_plan_screen.dart';
import 'package:health_coach/features/history/history_screen.dart';
import 'package:health_coach/features/profile/profile_screen.dart';
import 'package:health_coach/features/run/map_screen.dart';
import 'package:health_coach/features/workout/workout_plan_screen.dart';
import 'package:health_coach/features/dashboard/hydration_widget.dart';
import 'package:health_coach/features/dashboard/widgets/activity_chart.dart';
import 'package:health_coach/features/dashboard/widgets/calories_chart.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: [
          
          Positioned(
            top: -100,
            right: -100,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.15),
              ),
            ),
          ),

          // Main Content
          Obx(
            () => RefreshIndicator(
              onRefresh: controller.loadData,
              color: AppColors.primary,
              backgroundColor: AppColors.darkSurface,
              child: CustomScrollView(
                slivers: [
                  _buildCustomAppBar(),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 20),
                        _buildStatsGrid(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Quick Actions'),
                        const SizedBox(height: 16),
                        _buildQuickActions(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Hydration'),
                        const SizedBox(height: 16),
                        const HydrationWidget(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Activity'),
                        const SizedBox(height: 16),
                        const ActivityChart(),
                        const SizedBox(height: 24),
                        const CaloriesChart(),
                        const SizedBox(height: 24),
                        _buildDailyTip(),
                        const SizedBox(height: 120), // Space for Floating Dock
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Navigation Dock
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FloatingNavBar(
              currentIndex: 0,
              onTap: (index) {
                if (index == 1) Get.to(() => const MapScreen());
                if (index == 2)
                  Get.to(() => const AIChatScreen(category: 'general'));
                if (index == 3) Get.to(() => const HistoryScreen());
              },
              icons: const [
                Icons.grid_view_rounded,
                Icons.directions_run_rounded,
                Icons.auto_awesome_rounded,
                Icons.history_rounded,
              ],
              labels: const ['Home', 'Run', 'AI Coach', 'History'],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.darkBackground.withOpacity(0.8),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Get.to(() => const ProfileScreen()),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.darkSurface,
                    child: Text(
                      controller.profile.value?.name.isNotEmpty == true
                          ? controller.profile.value!.name[0].toUpperCase()
                          : 'A',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Good Morning,',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.darkTextSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      controller.profile.value?.name ?? 'Athlete',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (controller.gameService != null)
                      Obx(
                        () => Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Lvl ${controller.gameService!.stats.value.level} • ${controller.gameService!.stats.value.xp} XP',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              GlassCard(
                borderRadius: 12,
                padding: const EdgeInsets.all(10),
                onTap: () {}, // Notification action
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: AppColors.darkTextSecondary,
      ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = controller.stats;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.95, // Taller cards
      children: [
        RichStatCard(
          title: 'Runs',
          value: '${stats['runs'] ?? 0}',
          icon: Icons.directions_run_rounded,
          gradient: AppColors.primaryGradient,
          type: StatType.progress,
          progress: 0.7, // Mock progress for visual
        ),
        RichStatCard(
          title: 'Distance',
          value: '${(stats['distance'] ?? 0.0).toStringAsFixed(1)} km',
          icon: Icons.map_rounded,
          gradient: AppColors.secondaryGradient,
          type: StatType.sparkline,
          dataPoints: const [0, 2, 1, 4, 2, 5, 3], // Mock data
        ),
        RichStatCard(
          title: 'Workouts',
          value: '${stats['workouts'] ?? 0}',
          icon: Icons.fitness_center_rounded,
          gradient: AppColors.accentGradient,
          type: StatType.standard,
        ),
        RichStatCard(
          title: 'Calories',
          value: '${stats['avg_cals'] ?? 0}',
          subtitle: 'kcal/day',
          icon: Icons.local_fire_department_rounded,
          gradient: AppColors.errorGradient,
          type: StatType.progress,
          progress: 0.45,
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            'Diet Plan',
            Icons.restaurant_menu_rounded,
            AppColors.primaryGradient,
            () => Get.to(() => const DietPlanScreen()),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard(
            'Workout',
            Icons.fitness_center_rounded,
            AppColors.secondaryGradient,
            () => Get.to(() => const WorkoutPlanScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Gradient gradient,
    VoidCallback onTap,
  ) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: gradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTip() {
    return GlassCard(
      onTap: () => Get.to(() => const AIChatScreen(category: 'general')),
      gradient: LinearGradient(
        colors: [
          AppColors.primary.withOpacity(0.1),
          AppColors.secondary.withOpacity(0.1),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppColors.accent,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY INSIGHT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.dailyTip.value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white30,
            size: 16,
          ),
        ],
      ),
    );
  }
}
