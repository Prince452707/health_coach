import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';

class CaloriesChart extends GetView<DashboardController> {
  const CaloriesChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.deepOrange),
                SizedBox(width: 8),
                Text(
                  'Calorie Tracking',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Obx(() {
                final avgCals = controller.stats['avg_cals'] ?? 0;
                final target = controller.stats['target'] ?? 2000;
                final percentage = (avgCals / target * 100).clamp(0, 100);

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Pie chart
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 50,
                          sections: [
                            PieChartSectionData(
                              value: avgCals.toDouble(),
                              title: '${avgCals}',
                              color: Colors.orange,
                              radius: 60,
                              titleStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: (target - avgCals).toDouble().clamp(
                                0,
                                target.toDouble(),
                              ),
                              title: '${target - avgCals}',
                              color: Colors.grey.shade300,
                              radius: 60,
                              titleStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Legend
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLegend('Consumed', Colors.orange, avgCals),
                        const SizedBox(height: 8),
                        _buildLegend(
                          'Remaining',
                          Colors.grey.shade300,
                          target - avgCals,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${percentage.toStringAsFixed(0)}% of goal',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color, int value) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text('$label: $value kcal'),
      ],
    );
  }
}
