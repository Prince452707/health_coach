import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class MealLog extends Equatable {
  final String id;
  final String mealType;
  final String description;
  final int calories;
  final DateTime date;

  const MealLog({
    required this.id,
    required this.mealType,
    required this.description,
    required this.calories,
    required this.date,
  });

  factory MealLog.fromMap(Map<String, dynamic> map) {
    return MealLog(
      id: map['id'] ?? '',
      mealType: map['meal_type'] ?? 'lunch',
      description: map['description'] ?? '',
      calories: int.tryParse(map['calories']?.toString() ?? '0') ?? 0,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'meal_type': mealType,
      'description': description,
      'calories': calories,
      'date': DateFormat('yyyy-MM-dd').format(date),
    };
  }

  @override
  List<Object?> get props => [id, mealType, description, calories, date];
}
