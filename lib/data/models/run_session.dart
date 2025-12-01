import 'package:equatable/equatable.dart';

class RunSession extends Equatable {
  final String id;
  final double distanceKm;
  final String pace;
  final int calories;
  final String duration;
  final DateTime date;
  final List<String> splits;

  const RunSession({
    required this.id,
    required this.distanceKm,
    required this.pace,
    required this.calories,
    required this.duration,
    required this.date,
    this.splits = const [],
  });

  factory RunSession.fromMap(Map<String, dynamic> map) {
    return RunSession(
      id: map['id'] ?? '',
      distanceKm:
          double.tryParse(map['distance_unit1']?.toString() ?? '0') ?? 0.0,
      pace: map['pace'] ?? '0:00',
      calories: int.tryParse(map['calories']?.toString() ?? '0') ?? 0,
      duration: map['duration'] ?? '0:00:00',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      splits: List<String>.from(map['splits'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'distance_unit1': distanceKm.toStringAsFixed(2),
      'pace': pace,
      'calories': calories.toString(),
      'duration': duration,
      'date': date.toIso8601String(),
      'splits': splits,
    };
  }

  @override
  List<Object?> get props => [
    id,
    distanceKm,
    pace,
    calories,
    duration,
    date,
    splits,
  ];
}
