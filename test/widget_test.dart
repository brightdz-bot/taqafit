import 'package:flutter_test/flutter_test.dart';
import 'package:taqafit/data/food_database.dart';
import 'package:taqafit/main.dart';
import 'package:taqafit/models/cardio_models.dart';
import 'package:taqafit/models/food_models.dart';
import 'package:taqafit/models/user_profile.dart';
import 'package:taqafit/services/database_service.dart';
import 'package:taqafit/services/nutrition_calculator.dart';
import 'package:taqafit/state/app_state.dart';

void main() {
  group('NutritionCalculator', () {
    test('calculates Mifflin-St Jeor BMR and TDEE accurately', () {
      final bmrMale = NutritionCalculator.calculateBmr(
        gender: Gender.male,
        weightKg: 80,
        heightCm: 180,
        age: 25,
      );
      // 10*80 + 6.25*180 - 5*25 + 5 = 800 + 1125 - 125 + 5 = 1805
      expect(bmrMale, closeTo(1805, 0.01));

      final tdee = NutritionCalculator.calculateTdee(
        bmr: bmrMale,
        activityLevel: ActivityLevel.moderate,
      );
      expect(tdee, closeTo(1805 * 1.55, 0.1));
    });

    test('computes macros and goal adjustment for cut and bulk', () {
      final base = UserProfile.defaultProfile().copyWith(
        gender: Gender.male,
        weightKg: 80,
        heightCm: 180,
        age: 25,
        activityLevel: ActivityLevel.moderate,
      );

      final cutTargets =
          NutritionCalculator.calculateTargets(base.copyWith(goal: FitnessGoal.cut));
      final bulkTargets = NutritionCalculator.calculateTargets(
          base.copyWith(goal: FitnessGoal.leanBulk));

      expect(bulkTargets.targetCalories, greaterThan(cutTargets.targetCalories));
      expect(cutTargets.proteinG, greaterThan(150));
      expect(cutTargets.carbsG, greaterThan(150));
      expect(cutTargets.fatG, greaterThan(45));
    });

    test('estimates running, walking, and bodybuilding calories burned', () {
      final runKcal = NutritionCalculator.estimateCardioCalories(
        type: CardioType.running,
        weightKg: 75,
        durationSeconds: 1800,
        distanceKm: 5.0,
      );
      // ~75 * 5 * 1.036 = 388.5 kcal
      expect(runKcal, closeTo(388.5, 1.0));

      final gymKcal = NutritionCalculator.estimateBodybuildingCalories(
        weightKg: 80,
        durationMinutes: 60,
        completedSets: 18,
      );
      expect(gymKcal, inInclusiveRange(350, 560));
    });
  });

  group('AppState & Backup', () {
    test('tracks food logs, steps, water, and round-trips JSON backup', () async {
      final state = AppState(databaseService: DatabaseService(forceInMemory: true));
      await state.initialize();

      final chicken = FoodDatabase.builtInFoods
          .firstWhere((f) => f.id == 'pro_chicken_breast');
      await state.addFoodLog(
        food: chicken,
        grams: 200,
        mealType: MealType.lunch,
      );

      final key = state.selectedDateKey;
      expect(state.caloriesEatenForDate(key), closeTo(330, 0.5));
      expect(state.proteinForDate(key), closeTo(62, 0.5));

      await state.addWater(500);
      await state.addDailySteps(2500);
      expect(state.waterMlForDate(key), 500);
      expect(state.totalStepsForDate(key), 2500);

      final backup = state.exportBackupJson();
      final restored =
          AppState(databaseService: DatabaseService(forceInMemory: true));
      await restored.initialize();
      await restored.importBackupJson(backup);

      expect(restored.caloriesEatenForDate(key), closeTo(330, 0.5));
      expect(restored.waterMlForDate(key), 500);
      expect(restored.totalStepsForDate(key), 2500);
    });
  });

  testWidgets('TaqaFit renders Arabic RTL dashboard and switches tabs',
      (tester) async {
    await tester.pumpWidget(
      TaqaFitApp(databaseService: DatabaseService(forceInMemory: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('طاقة فت'), findsOneWidget);
    expect(find.text('التغذية'), findsOneWidget);
    expect(find.text('الحديد'), findsOneWidget);
    expect(find.text('الجري'), findsOneWidget);
    expect(find.text('التقدم'), findsOneWidget);

    await tester.tap(find.text('التغذية'));
    await tester.pumpAndSettle();
    expect(find.text('سجل التغذية والأكل'), findsOneWidget);

    await tester.tap(find.text('الحديد'));
    await tester.pumpAndSettle();
    expect(find.text('كمال الأجسام والحديد'), findsOneWidget);

    await tester.tap(find.text('الجري'));
    await tester.pumpAndSettle();
    expect(find.text('الجري والمشي والكارديو'), findsOneWidget);

    await tester.tap(find.text('التقدم'));
    await tester.pumpAndSettle();
    expect(find.text('التقدم والملف الشخصي'), findsOneWidget);
  });
}
