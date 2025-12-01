import 'package:flutter/material.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/data/models/meal_log.dart';
import 'package:health_coach/data/models/run_session.dart';
import 'package:health_coach/data/models/workout_log.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<RunSession> runs = [];
  List<MealLog> meals = [];
  List<WorkoutLog> workouts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    runs = await HiveService.getRuns();
    meals = await HiveService.getMeals();
    workouts = await HiveService.getWorkouts();
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('History'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_run), text: 'Runs'),
              Tab(icon: Icon(Icons.restaurant), text: 'Meals'),
              Tab(icon: Icon(Icons.fitness_center), text: 'Workouts'),
            ],
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildRunsList(),
                  _buildMealsList(),
                  _buildWorkoutsList(),
                ],
              ),
      ),
    );
  }

  Widget _buildRunsList() {
    if (runs.isEmpty) {
      return const Center(child: Text('No runs recorded yet'));
    }
    return ListView.builder(
      itemCount: runs.length,
      itemBuilder: (_, i) {
        final run = runs[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.directions_run, color: Colors.orange),
            title: Text('${run.distanceKm.toStringAsFixed(2)} km'),
            subtitle: Text(
              'Pace: ${run.pace} | ${run.calories} kcal\n${run.date.toString().split('.')[0]}',
            ),
            trailing: Text(run.duration),
          ),
        );
      },
    );
  }

  Widget _buildMealsList() {
    if (meals.isEmpty) {
      return const Center(child: Text('No meals recorded yet'));
    }
    return ListView.builder(
      itemCount: meals.length,
      itemBuilder: (_, i) {
        final meal = meals[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.restaurant, color: Colors.green),
            title: Text(meal.description),
            subtitle: Text(
              '${meal.mealType.toUpperCase()} | ${meal.calories} kcal\n${meal.date.toString().split('.')[0]}',
            ),
          ),
        );
      },
    );
  }

  Widget _buildWorkoutsList() {
    if (workouts.isEmpty) {
      return const Center(child: Text('No workouts recorded yet'));
    }
    return ListView.builder(
      itemCount: workouts.length,
      itemBuilder: (_, i) {
        final workout = workouts[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.fitness_center, color: Colors.blue),
            title: Text(workout.type),
            subtitle: Text(
              '${workout.durationMinutes} minutes\n${workout.date.toString().split('.')[0]}',
            ),
          ),
        );
      },
    );
  }
}
