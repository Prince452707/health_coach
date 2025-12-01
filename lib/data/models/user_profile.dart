import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String name;
  final double weightKg;
  final double heightCm;
  final int age;
  final String gender;
  final String goal;
  final int targetCalories;
  final bool onboardingCompleted;
  final String location;
  final String country;

  const UserProfile({
    required this.name,
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.gender,
    required this.goal,
    required this.targetCalories,
    required this.onboardingCompleted,
    required this.location,
    required this.country,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? 'Athlete',
      weightKg: (map['weight_kg'] ?? 70.0).toDouble(),
      heightCm: (map['height_cm'] ?? 170.0).toDouble(),
      age: map['age'] ?? 30,
      gender: map['gender'] ?? 'other',
      goal: map['goal'] ?? 'general_fitness',
      targetCalories: map['target_calories'] ?? 2000,
      onboardingCompleted: map['onboarding_completed'] ?? false,
      location: map['location'] ?? 'Unknown',
      country: map['country'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'age': age,
      'gender': gender,
      'goal': goal,
      'target_calories': targetCalories,
      'onboarding_completed': onboardingCompleted,
      'location': location,
      'country': country,
    };
  }

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? heightCm,
    int? age,
    String? gender,
    String? goal,
    int? targetCalories,
    bool? onboardingCompleted,
    String? location,
    String? country,
  }) {
    return UserProfile(
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      targetCalories: targetCalories ?? this.targetCalories,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      location: location ?? this.location,
      country: country ?? this.country,
    );
  }

  @override
  List<Object?> get props => [
    name,
    weightKg,
    heightCm,
    age,
    gender,
    goal,
    targetCalories,
    onboardingCompleted,
    location,
    country,
  ];
}
