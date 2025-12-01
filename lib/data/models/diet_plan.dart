import 'dart:convert';
import 'package:equatable/equatable.dart';

class DietPlan extends Equatable {
  final String planName;
  final List<DailyDietPlan> dailyPlans;
  final List<String> tips;

  const DietPlan({
    required this.planName,
    required this.dailyPlans,
    required this.tips,
  });

  factory DietPlan.fromJson(String jsonStr) {
    try {
      final cleanJson = jsonStr
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final map = json.decode(cleanJson);
      return DietPlan.fromMap(map);
    } catch (e) {
      return const DietPlan(
        planName: 'Error parsing plan',
        dailyPlans: [],
        tips: [],
      );
    }
  }

  factory DietPlan.fromMap(Map<String, dynamic> map) {
    return DietPlan(
      planName: map['plan_name'] ?? 'My Diet Plan',
      dailyPlans: (map['daily_plans'] as List? ?? [])
          .map((e) => DailyDietPlan.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      tips: List<String>.from(map['tips'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plan_name': planName,
      'daily_plans': dailyPlans.map((e) => e.toMap()).toList(),
      'tips': tips,
    };
  }

  @override
  List<Object?> get props => [planName, dailyPlans, tips];
}

class DailyDietPlan extends Equatable {
  final int day;
  final List<MealItem> meals;
  final int totalCalories;

  const DailyDietPlan({
    required this.day,
    required this.meals,
    required this.totalCalories,
  });

  factory DailyDietPlan.fromMap(Map<String, dynamic> map) {
    return DailyDietPlan(
      day: map['day'] ?? 1,
      meals: (map['meals'] as List? ?? [])
          .map((e) => MealItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalCalories: map['total_calories'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'meals': meals.map((e) => e.toMap()).toList(),
      'total_calories': totalCalories,
    };
  }

  @override
  List<Object?> get props => [day, meals, totalCalories];
}

class MealItem extends Equatable {
  final String mealType;
  final List<String> items;
  final int calories;
  final String time;

  const MealItem({
    required this.mealType,
    required this.items,
    required this.calories,
    required this.time,
  });

  factory MealItem.fromMap(Map<String, dynamic> map) {
    return MealItem(
      mealType: map['meal_type'] ?? 'meal',
      items: List<String>.from(map['items'] ?? []),
      calories: map['calories'] ?? 0,
      time: map['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'meal_type': mealType,
      'items': items,
      'calories': calories,
      'time': time,
    };
  }

  @override
  List<Object?> get props => [mealType, items, calories, time];
}
