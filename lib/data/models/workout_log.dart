import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class WorkoutLog extends Equatable {
  final String id;
  final String type;
  final int durationMinutes;
  final DateTime date;

  const WorkoutLog({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.date,
  });

  factory WorkoutLog.fromMap(Map<String, dynamic> map) {
    return WorkoutLog(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      durationMinutes:
          int.tryParse(map['duration_minutes']?.toString() ?? '0') ?? 0,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'duration_minutes': durationMinutes,
      'date': DateFormat('yyyy-MM-dd').format(date),
    };
  }

  @override
  List<Object?> get props => [id, type, durationMinutes, date];
}
