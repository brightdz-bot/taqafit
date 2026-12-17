import 'dart:math';

import '../models/cardio_models.dart';
import '../models/user_profile.dart';

class MacroTargets {
  final int bmr;
  final int tdee;
  final int targetCalories;
  final int proteinG;
  final int carbsG;
  final int fatG;

  const MacroTargets({
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });
}

class NutritionCalculator {
  /// Mifflin-St Jeor equation for Basal Metabolic Rate (BMR)
  static double calculateBmr({
    required Gender gender,
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    final base = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age);
    return gender == Gender.male ? base + 5.0 : base - 161.0;
  }

  /// Total Daily Energy Expenditure (TDEE)
  static double calculateTdee({
    required double bmr,
    required ActivityLevel activityLevel,
  }) {
    return bmr * activityLevel.multiplier;
  }

  /// Compute BMR, TDEE, goal target calories, and macro split for a user profile.
  static MacroTargets calculateTargets(UserProfile profile) {
    final bmr = calculateBmr(
      gender: profile.gender,
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      age: profile.age,
    );
    final tdee = calculateTdee(bmr: bmr, activityLevel: profile.activityLevel);
    final autoCalories = max(1200, (tdee + profile.goal.calorieDelta).round());
    final targetCalories = profile.customCalorieTarget ?? autoCalories;

    // Bodybuilding-friendly protein floor (~1.8-2.2 g/kg capped sensibly)
    final defaultProtein =
        ((targetCalories * profile.goal.proteinRatio) / 4.0).round();
    final defaultCarbs =
        ((targetCalories * profile.goal.carbsRatio) / 4.0).round();
    final defaultFat =
        ((targetCalories * profile.goal.fatRatio) / 9.0).round();

    return MacroTargets(
      bmr: bmr.round(),
      tdee: tdee.round(),
      targetCalories: targetCalories,
      proteinG: profile.customProteinG ?? defaultProtein,
      carbsG: profile.customCarbsG ?? defaultCarbs,
      fatG: profile.customFatG ?? defaultFat,
    );
  }

  /// Body Mass Index (BMI)
  static double calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  static String bmiCategoryAr(double bmi) {
    if (bmi < 18.5) return 'نقص في الوزن';
    if (bmi < 25.0) return 'وزن مثالي';
    if (bmi < 30.0) return 'زيادة في الوزن';
    return 'سمنة';
  }

  /// MET formula: Calories = MET * weightKg * durationHours
  static double calculateMetCalories({
    required double met,
    required double weightKg,
    required double durationMinutes,
  }) {
    if (durationMinutes <= 0 || weightKg <= 0) return 0;
    return met * weightKg * (durationMinutes / 60.0);
  }

  /// Estimate calories burned in a bodybuilding session based on duration,
  /// user weight, and total completed sets (higher intensity raises MET).
  static double estimateBodybuildingCalories({
    required double weightKg,
    required int durationMinutes,
    required int completedSets,
  }) {
    if (durationMinutes <= 0) return 0;
    final setsPerMinute = completedSets / max(1, durationMinutes);
    // Base resistance training MET: 4.5 (moderate) to 6.5 (intense hypertrophy)
    final met = (4.5 + (setsPerMinute * 2.5)).clamp(4.0, 6.8);
    return calculateMetCalories(
      met: met,
      weightKg: weightKg,
      durationMinutes: durationMinutes.toDouble(),
    );
  }

  /// Estimate calories burned in running/walking/cardio.
  /// When distance is known for walking/running, blends distance-based formula
  /// (running ~1.036 kcal/kg/km, walking ~0.72 kcal/kg/km) with MET duration.
  static double estimateCardioCalories({
    required CardioType type,
    required double weightKg,
    required int durationSeconds,
    double distanceKm = 0,
  }) {
    final durationMinutes = durationSeconds / 60.0;
    if (durationMinutes <= 0 || weightKg <= 0) return 0;

    if (distanceKm > 0.05 &&
        (type == CardioType.running || type == CardioType.jogging)) {
      return weightKg * distanceKm * 1.036;
    }
    if (distanceKm > 0.05 &&
        (type == CardioType.walking || type == CardioType.briskWalking)) {
      final factor = type == CardioType.briskWalking ? 0.78 : 0.68;
      return weightKg * distanceKm * factor;
    }
    return calculateMetCalories(
      met: type.met,
      weightKg: weightKg,
      durationMinutes: durationMinutes,
    );
  }

  /// Estimate calories burned from general daily steps (~0.04 kcal per step at 75 kg).
  static double caloriesFromSteps({
    required int steps,
    required double weightKg,
  }) {
    if (steps <= 0) return 0;
    return steps * 0.04 * (weightKg / 75.0);
  }

  /// Estimate distance in km from steps based on height (stride ≈ height * 0.415).
  static double distanceKmFromSteps({
    required int steps,
    required double heightCm,
  }) {
    if (steps <= 0) return 0;
    final strideMeters = (heightCm * 0.415) / 100.0;
    return (steps * strideMeters) / 1000.0;
  }

  /// Recommended daily water intake in ml based on weight & activity level.
  static int recommendedWaterMl({
    required double weightKg,
    required ActivityLevel activityLevel,
  }) {
    final base = weightKg * 35;
    final bonus = switch (activityLevel) {
      ActivityLevel.sedentary => 0,
      ActivityLevel.light => 250,
      ActivityLevel.moderate => 500,
      ActivityLevel.active => 750,
      ActivityLevel.veryActive => 1000,
    };
    return (((base + bonus) / 250).round() * 250).clamp(2000, 5500);
  }

  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
