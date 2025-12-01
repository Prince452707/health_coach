import 'dart:convert';
import 'package:equatable/equatable.dart';

class WorkoutPlan extends Equatable {
  final String planName;
  final List<DailyWorkoutPlan> weeklyPlan;
  final List<String> tips;

  const WorkoutPlan({
    required this.planName,
    required this.weeklyPlan,
    required this.tips,
  });

  factory WorkoutPlan.fromJson(String jsonStr) {
    try {
      // Remove common markdown wrappers and any surrounding text
      String cleaned = jsonStr
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      // Find the first '{' and the last '}' to isolate the JSON object
      int start = cleaned.indexOf('{');
      int end = cleaned.lastIndexOf('}');
      if (start != -1 && end != -1 && end > start) {
        cleaned = cleaned.substring(start, end + 1);
      }
      final map = json.decode(cleaned);
      return WorkoutPlan.fromMap(map);
    } catch (e) {
      // Return a default error plan if parsing fails
      return WorkoutPlan(
        planName: 'Error parsing plan: $e',
        weeklyPlan: const [],
        tips: const [],
      );
    }
  }

  factory WorkoutPlan.fromMap(Map<String, dynamic> map) {
    return WorkoutPlan(
      planName: map['plan_name'] ?? 'My Workout Plan',
      weeklyPlan: (map['weekly_plan'] as List? ?? [])
          .map((e) => DailyWorkoutPlan.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      tips: List<String>.from(map['tips'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plan_name': planName,
      'weekly_plan': weeklyPlan.map((e) => e.toMap()).toList(),
      'tips': tips,
    };
  }

  @override
  List<Object?> get props => [planName, weeklyPlan, tips];
}

class DailyWorkoutPlan extends Equatable {
  final int day;
  final String dayName;
  final String focus;
  final List<ExerciseItem> exercises;
  final int totalDurationMinutes;

  const DailyWorkoutPlan({
    required this.day,
    required this.dayName,
    required this.focus,
    required this.exercises,
    required this.totalDurationMinutes,
  });

  factory DailyWorkoutPlan.fromMap(Map<String, dynamic> map) {
    return DailyWorkoutPlan(
      day: int.tryParse(map['day'].toString()) ?? 1,
      dayName: map['day_name']?.toString() ?? 'Day 1',
      focus: map['focus']?.toString() ?? 'General',
      exercises: (map['exercises'] as List? ?? [])
          .map((e) => ExerciseItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalDurationMinutes:
          int.tryParse(map['total_duration_minutes'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'day_name': dayName,
      'focus': focus,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'total_duration_minutes': totalDurationMinutes,
    };
  }

  @override
  List<Object?> get props => [
    day,
    dayName,
    focus,
    exercises,
    totalDurationMinutes,
  ];
}

class ExerciseItem extends Equatable {
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String notes;

  const ExerciseItem({
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.notes,
  });

  factory ExerciseItem.fromMap(Map<String, dynamic> map) {
    return ExerciseItem(
      name: map['name']?.toString() ?? 'Exercise',
      sets: int.tryParse(map['sets'].toString()) ?? 0,
      reps: int.tryParse(map['reps'].toString()) ?? 0,
      restSeconds: int.tryParse(map['rest_seconds'].toString()) ?? 0,
      notes: map['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
      'rest_seconds': restSeconds,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [name, sets, reps, restSeconds, notes];
}
