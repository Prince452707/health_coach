import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:health_coach/features/run/run_controller.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final RunController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(RunController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => Stack(
          children: [
            FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: controller.currentPosition.value,
                initialZoom: 16,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.health_coach',
                  maxNativeZoom: 19,
                  maxZoom: 19,
                ),
                // Heatmap: colored polylines based on speed
                if (controller.coloredPolylines.isNotEmpty)
                  PolylineLayer(
                    polylines: controller.coloredPolylines.toList(),
                  ),
                // Fallback: single polyline if no heatmap
                if (controller.coloredPolylines.isEmpty &&
                    controller.points.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: controller.points.toList(),
                        color: Colors.orange,
                        strokeWidth: 5,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: controller.currentPosition.value,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.run_circle,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Treadmill Mode Overlay
            if (controller.isTreadmillMode.value)
              Container(
                color: Colors.black87,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.directions_run,
                        size: 80,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${controller.steps.value}',
                        style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'STEPS',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.white70,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Stats Card
            Positioned(
              top: 50,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Distance: ${controller.distance.value.toStringAsFixed(2)} km',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Pace: ${controller.pace.value}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Duration: ${_formatDuration(controller.duration.value)} | Calories: ${controller.calories.value} kcal',
                      ),
                      if (controller.isPaused.value)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'PAUSED',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      // Interval Mode Display
                      if (controller.isIntervalMode.value &&
                          controller.isTracking.value)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                controller.intervalPhase.value == 'Run'
                                    ? Icons.directions_run
                                    : Icons.directions_walk,
                                color: controller.intervalPhase.value == 'Run'
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${controller.intervalPhase.value}: ${controller.intervalTimeRemaining.value}s',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Ghost Runner Display
                      if (controller.ghostDistance.value > 0 &&
                          controller.isTracking.value)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Ghost: ${(controller.distance.value - controller.ghostDistance.value).toStringAsFixed(2)} km ${controller.distance.value >= controller.ghostDistance.value ? "ahead" : "behind"}',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  controller.distance.value >=
                                      controller.ghostDistance.value
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // Mode Toggle (top-right)
            if (!controller.isTracking.value)
              Positioned(
                top: 50,
                right: 16,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        const Text('Mode', style: TextStyle(fontSize: 12)),
                        // Interval Toggle
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Int', style: TextStyle(fontSize: 10)),
                            Switch(
                              value: controller.isIntervalMode.value,
                              onChanged: (val) =>
                                  controller.isIntervalMode.value = val,
                            ),
                          ],
                        ),
                        // Treadmill Toggle
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Tread', style: TextStyle(fontSize: 10)),
                            Switch(
                              value: controller.isTreadmillMode.value,
                              onChanged: (val) =>
                                  controller.isTreadmillMode.value = val,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Obx(
        () => FloatingActionButton.extended(
          onPressed: controller.isTracking.value
              ? (controller.isPaused.value
                    ? controller.startRun
                    : controller.togglePause)
              : controller.startRun,
          label: Text(
            controller.isTracking.value
                ? (controller.isPaused.value ? 'Resume' : 'Pause')
                : 'Start Run',
          ),
          icon: Icon(
            controller.isTracking.value
                ? (controller.isPaused.value ? Icons.play_arrow : Icons.pause)
                : Icons.directions_run,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: Obx(
        () => controller.isTracking.value
            ? Container(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: controller.stopRun,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Stop Run'),
                ),
              )
            : const SizedBox(),
      ),
    );
  }

  String _formatDuration(Duration d) =>
      '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
