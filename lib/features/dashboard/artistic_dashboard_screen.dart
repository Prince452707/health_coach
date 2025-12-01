import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/theme/app_colors.dart';
import 'package:health_coach/core/widgets/flux_background.dart';
import 'package:health_coach/core/widgets/orbit_navigation.dart';
import 'package:health_coach/core/widgets/vitality_orb.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';
import 'package:health_coach/features/chat/ai_chat_screen.dart';
import 'package:health_coach/features/history/history_screen.dart';
import 'package:health_coach/features/run/map_screen.dart';

class ArtisticDashboardScreen extends GetView<DashboardController> {
  const ArtisticDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FluxBackground(
      child: Stack(
        children: [
        
          Positioned(
            top: 40,
            left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    controller.profile.value?.name.toUpperCase() ?? 'ATHLETE',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 4.0,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'KINETIC\nVOID',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    height: 0.85,
                  ),
                ),
              ],
            ),
          ),

          // 2. The Vitality Orb (Center)
          Align(
            alignment: Alignment.center,
            child: Obx(() {
              final stats = controller.stats;
              // Normalize values for the orb (0.0 to 1.0)
              final runs = (stats['runs'] ?? 0) / 10.0;
              final cals = (stats['avg_cals'] ?? 0) / 3000.0;
              final workouts = (stats['workouts'] ?? 0) / 5.0;

              return Hero(
                tag: 'vitality_orb',
                child: VitalityOrb(
                  healthProgress: runs.clamp(0.0, 1.0),
                  energyProgress: cals.clamp(0.0, 1.0),
                  balanceProgress: workouts.clamp(0.0, 1.0),
                ),
              );
            }),
          ),

          // 3. Minimalist Stats (Bottom Left)
          Positioned(
            bottom: 120,
            left: 24,
            child: Obx(() {
              final stats = controller.stats;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMinimalStat(
                    context,
                    'RUNS',
                    '${stats['runs'] ?? 0}',
                    AppColors.cyanLuminescence,
                  ),
                  const SizedBox(height: 24),
                  _buildMinimalStat(
                    context,
                    'KCAL',
                    '${stats['avg_cals'] ?? 0}',
                    AppColors.electricLime,
                  ),
                  const SizedBox(height: 24),
                  _buildMinimalStat(
                    context,
                    'DIST',
                    '${(stats['distance'] ?? 0.0).toStringAsFixed(1)}km',
                    AppColors.hotPinkEnergy,
                  ),
                ],
              );
            }),
          ),

          // 4. Daily Insight (Top Right - Vertical)
          Positioned(
            top: 140,
            right: 24,
            child: RotatedBox(
              quarterTurns: 1,
              child: Obx(
                () => Text(
                  controller.dailyTip.value.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.textSecondary.withOpacity(0.5),
                    fontSize: 10,
                    letterSpacing: 2.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),

          // 5. Orbit Navigation (Bottom Right)
          Positioned(
            bottom: 0,
            right: 0,
            child: OrbitNavigation(
              currentIndex: 0,
              onItemSelected: (index) {
                if (index == 1) Get.to(() => const MapScreen());
                if (index == 2)
                  Get.to(() => const AIChatScreen(category: 'general'));
                if (index == 3) Get.to(() => const HistoryScreen());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalStat(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 2.0,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }
}
