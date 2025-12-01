import 'dart:convert';
import 'package:equatable/equatable.dart';

class UserStats extends Equatable {
  final int xp;
  final int level;
  final List<String> badges;
  final int totalWorkouts;
  final int totalRuns;
  final int totalMeals;

  const UserStats({
    this.xp = 0,
    this.level = 1,
    this.badges = const [],
    this.totalWorkouts = 0,
    this.totalRuns = 0,
    this.totalMeals = 0,
  });

  UserStats copyWith({
    int? xp,
    int? level,
    List<String>? badges,
    int? totalWorkouts,
    int? totalRuns,
    int? totalMeals,
  }) {
    return UserStats(
      xp: xp ?? this.xp,
      level: level ?? this.level,
      badges: badges ?? this.badges,
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      totalRuns: totalRuns ?? this.totalRuns,
      totalMeals: totalMeals ?? this.totalMeals,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'xp': xp,
      'level': level,
      'badges': badges,
      'totalWorkouts': totalWorkouts,
      'totalRuns': totalRuns,
      'totalMeals': totalMeals,
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      xp: map['xp']?.toInt() ?? 0,
      level: map['level']?.toInt() ?? 1,
      badges: List<String>.from(map['badges'] ?? []),
      totalWorkouts: map['totalWorkouts']?.toInt() ?? 0,
      totalRuns: map['totalRuns']?.toInt() ?? 0,
      totalMeals: map['totalMeals']?.toInt() ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserStats.fromJson(String source) =>
      UserStats.fromMap(json.decode(source));

  @override
  List<Object> get props => [
    xp,
    level,
    badges,
    totalWorkouts,
    totalRuns,
    totalMeals,
  ];
}
