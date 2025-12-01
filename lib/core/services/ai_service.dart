import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:health_coach/core/utils/constants.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/data/models/user_profile.dart';

class AIService {
  final GenerativeModel _model;

  AIService()
    : _model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: AppConstants.geminiApiKey,
      );

  Future<String> chat(String message, String category) async {
    try {
      final context = await _buildContext(category);
      final prompt =
          '''$context

USER: $message

INSTRUCTIONS:
- Be encouraging, concise (2-3 short paragraphs)
- Use real user data
- For health issues: recommend doctor
- Ask clarifying questions if needed''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No response received.';
    } catch (e) {
      return 'AI error: ${e.toString()}';
    }
  }

  Future<String> generateDietPlan(UserProfile profile) async {
    try {
      final prompt =
          '''You are an expert nutritionist creating a personalized diet plan.

USER PROFILE:
- Name: ${profile.name}
- Age: ${profile.age}
- Gender: ${profile.gender}
- Weight: ${profile.weightKg} kg
- Height: ${profile.heightCm} cm
- Goal: ${profile.goal}
- Target Calories: ${profile.targetCalories} kcal/day
- Location: ${profile.location}, ${profile.country}

TASK: Create a detailed 7-day diet plan with:
1. Meals based on LOCAL CUISINE from ${profile.location}, ${profile.country}
2. Specific food items with QUANTITIES in grams/ml
3. Calorie count for each meal
4. Total daily calories matching target
5. Consider local food availability and cultural preferences

Format as JSON:
{
  "plan_name": "...",
  "daily_plans": [
    {
      "day": 1,
      "meals": [
        {
          "meal_type": "breakfast",
          "items": ["item1 (quantity)", "item2 (quantity)"],
          "calories": 400,
          "time": "8:00 AM"
        }
      ],
      "total_calories": 2000
    }
  ],
  "tips": ["tip1", "tip2"]
}

Return ONLY valid JSON, no markdown or explanation.''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? '{}';
    } catch (e) {
      return '{"error": "${e.toString()}"}';
    }
  }

  Future<String> generateWorkoutPlan(UserProfile profile) async {
    try {
      final prompt =
          '''You are an expert fitness trainer creating a personalized workout plan.

USER PROFILE:
- Name: ${profile.name}
- Age: ${profile.age}
- Gender: ${profile.gender}
- Weight: ${profile.weightKg} kg
- Height: ${profile.heightCm} cm
- Goal: ${profile.goal}

TASK: Create a detailed 7-day workout plan with:
1. Exercises suitable for ${profile.goal}
2. Sets, reps, and duration for each exercise
3. Rest days
4. Warm-up and cool-down routines
5. Progressive difficulty

Format as JSON:
{
  "plan_name": "...",
  "weekly_plan": [
    {
      "day": 1,
      "day_name": "Monday",
      "focus": "Upper Body",
      "exercises": [
        {
          "name": "Push-ups",
          "sets": 3,
          "reps": 15,
          "rest_seconds": 60,
          "notes": "Keep back straight"
        }
      ],
      "total_duration_minutes": 45
    }
  ],
  "tips": ["tip1", "tip2"]
}

Return ONLY valid JSON. Do not use markdown code blocks. Do not include comments. Ensure all numeric fields (day, sets, reps, rest_seconds, total_duration_minutes) are numbers, not strings.''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? '{}';
    } catch (e) {
      return '{"error": "${e.toString()}"}';
    }
  }

  Future<String> getHydrationTip(int current, int goal) async {
    try {
      final prompt =
          '''You are a friendly health coach.
User just drank water. Current intake: $current glasses. Goal: $goal glasses.
Give a VERY SHORT (1 sentence) encouraging tip or fact about hydration.
Do not repeat "Good job" every time. Be varied.''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Stay hydrated!';
    } catch (e) {
      return 'Water is life! Keep drinking.';
    }
  }

  Future<String> _buildContext(String category) async {
    try {
      final profile = await HiveService.getUserProfile();
      final runs = await HiveService.getRuns();
      final meals = await HiveService.getMeals();
      final workouts = await HiveService.getWorkouts();
      final hydration = HiveService.getHydrationLog();

      final buffer = StringBuffer();
      buffer.writeln(
        'You are an expert AI fitness coach with full access to user data.\n',
      );
      buffer.writeln('=== USER PROFILE ===');
      buffer.writeln(
        'Name: ${profile.name} | Location: ${profile.location}, ${profile.country}',
      );
      buffer.writeln(
        'Weight: ${profile.weightKg} kg | Height: ${profile.heightCm} cm | Age: ${profile.age}',
      );
      buffer.writeln(
        'Goal: ${profile.goal} | Target: ${profile.targetCalories} kcal/day',
      );

      buffer.writeln('\n=== ACTIVITY DATA ===');
      buffer.writeln('Hydration Today: $hydration glasses');
      buffer.writeln('Last 30d: ${runs.length} runs');
      if (runs.isNotEmpty) {
        final dist = runs.fold(0.0, (s, r) => s + r.distanceKm);
        buffer.writeln('Total Distance: ${dist.toStringAsFixed(1)} km');
      }

      buffer.writeln('\nLast 7d: ${meals.length} meals');
      if (meals.isNotEmpty) {
        final cals = meals.fold(0, (s, m) => s + m.calories);
        buffer.writeln(
          'Avg Calories: ${(cals / 7).toStringAsFixed(0)} kcal/day',
        );
      }

      buffer.writeln('\nLast 14d: ${workouts.length} workouts');

      if (category == 'diet')
        buffer.writeln(
          '\nFOCUS: Nutrition & meal plans based on ${profile.location} cuisine',
        );
      if (category == 'exercise')
        buffer.writeln(
          '\nFOCUS: Workouts & strength training for ${profile.goal}',
        );
      if (category == 'running')
        buffer.writeln('\nFOCUS: Running pace & training');

      return buffer.toString();
    } catch (e) {
      return 'You are an expert AI fitness coach.';
    }
  }

  Future<Map<String, dynamic>> analyzeInjuryPhoto(
    Uint8List imageBytes,
    String description,
  ) async {
    try {
      final prompt =
          '''You are an expert sports medicine physician analyzing an injury photo.

USER DESCRIPTION: $description

INSTRUCTIONS:
1. Analyze the visible injury in the image
2. Assess severity: MINOR, MODERATE, or SEVERE
3. Provide immediate care recommendations
4. Suggest when to see a doctor
5. Estimate recovery time
6. Recommend exercises/stretches for recovery

IMPORTANT: This is NOT a medical diagnosis. Always recommend seeing a healthcare professional for serious injuries.

Respond in JSON format:
{
  "severity": "MINOR|MODERATE|SEVERE",
  "assessment": "Brief description of what you observe",
  "immediate_care": ["Step 1", "Step 2", ...],
  "see_doctor": true/false,
  "doctor_urgency": "IMMEDIATE|SOON|IF_WORSENS",
  "recovery_time": "Estimated time",
  "recovery_tips": ["Tip 1", "Tip 2", ...],
  "disclaimer": "Medical disclaimer"
}''';

      final response = await _model.generateContent([
        Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
      ]);

      final text = response.text ?? '{}';

      // Extract JSON from response (may have markdown code blocks)
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        // Simple JSON parsing (you might want to use dart:convert for production)
        return {
          'severity': _extractValue(jsonStr, 'severity') ?? 'MODERATE',
          'assessment':
              _extractValue(jsonStr, 'assessment') ?? 'Unable to analyze',
          'immediate_care': _extractArray(jsonStr, 'immediate_care'),
          'see_doctor':
              _extractValue(jsonStr, 'see_doctor')?.toLowerCase() == 'true',
          'doctor_urgency':
              _extractValue(jsonStr, 'doctor_urgency') ?? 'IF_WORSENS',
          'recovery_time': _extractValue(jsonStr, 'recovery_time') ?? 'Unknown',
          'recovery_tips': _extractArray(jsonStr, 'recovery_tips'),
          'disclaimer':
              _extractValue(jsonStr, 'disclaimer') ??
              'This is not a medical diagnosis. Consult a healthcare professional.',
        };
      }

      return {
        'severity': 'MODERATE',
        'assessment': text,
        'immediate_care': ['Rest', 'Ice', 'Compression', 'Elevation (RICE)'],
        'see_doctor': true,
        'doctor_urgency': 'SOON',
        'recovery_time': 'Consult a doctor',
        'recovery_tips': [
          'Rest the affected area',
          'Apply ice',
          'Seek medical advice',
        ],
        'disclaimer':
            'This is not a medical diagnosis. Consult a healthcare professional.',
      };
    } catch (e) {
      return {
        'severity': 'UNKNOWN',
        'assessment': 'Error analyzing image: ${e.toString()}',
        'immediate_care': ['Rest', 'Ice', 'Seek medical attention'],
        'see_doctor': true,
        'doctor_urgency': 'SOON',
        'recovery_time': 'Unknown',
        'recovery_tips': ['Consult a healthcare professional'],
        'disclaimer': 'Unable to analyze. Please see a doctor.',
      };
    }
  }

  String? _extractValue(String json, String key) {
    final regex = RegExp('"$key"\\s*:\\s*"([^"]*)"');
    final match = regex.firstMatch(json);
    return match?.group(1);
  }

  List<String> _extractArray(String json, String key) {
    final regex = RegExp('"$key"\\s*:\\s*\\[([^\\]]*)\\]');
    final match = regex.firstMatch(json);
    if (match == null) return [];

    final items = match.group(1)!.split(',');
    return items
        .map((e) => e.trim().replaceAll('"', ''))
        .where((e) => e.isNotEmpty)
        .toList();
  }
}
