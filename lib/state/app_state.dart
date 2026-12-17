import 'package:flutter/foundation.dart';

import '../data/food_database.dart';
import '../models/cardio_models.dart';
import '../models/food_models.dart';
import '../models/user_profile.dart';
import '../models/workout_models.dart';
import '../services/database_service.dart';
import '../services/nutrition_calculator.dart';

class AppState extends ChangeNotifier {
  final DatabaseService _db;

  bool _isLoaded = false;
  bool _onboardingCompleted = false;
  UserProfile _profile = UserProfile.defaultProfile();
  DateTime _selectedDate = DateTime.now();

  List<FoodItem> _customFoods = [];
  List<FoodLogEntry> _foodLogs = [];
  List<WorkoutSession> _workouts = [];
  List<CardioSession> _cardioSessions = [];
  List<WeightEntry> _weightEntries = [];
  Map<String, DailyMetric> _dailyMetrics = {};

  AppState({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService();

  bool get isLoaded => _isLoaded;
  bool get onboardingCompleted => _onboardingCompleted;
  UserProfile get profile => _profile;
  DateTime get selectedDate => _selectedDate;
  String get selectedDateKey => NutritionCalculator.formatDateKey(_selectedDate);
  String get todayKey => NutritionCalculator.formatDateKey(DateTime.now());

  List<FoodItem> get allFoods => [..._customFoods, ...FoodDatabase.builtInFoods];
  List<FoodItem> get customFoods => List.unmodifiable(_customFoods);
  List<FoodLogEntry> get allFoodLogs => List.unmodifiable(_foodLogs);
  List<WorkoutSession> get workouts => List.unmodifiable(_workouts);
  List<CardioSession> get cardioSessions => List.unmodifiable(_cardioSessions);
  List<WeightEntry> get weightEntries => List.unmodifiable(_weightEntries);

  MacroTargets get targets => NutritionCalculator.calculateTargets(_profile);

  Future<void> initialize() async {
    final data = await _db.loadAll();
    _profile = data.profile;
    _onboardingCompleted = data.onboardingCompleted;
    _customFoods = List.of(data.customFoods);
    _foodLogs = List.of(data.foodLogs);
    _workouts = List.of(data.workouts);
    _cardioSessions = List.of(data.cardioSessions);
    _weightEntries = List.of(data.weightEntries);
    _dailyMetrics = Map.of(data.dailyMetrics);
    _isLoaded = true;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void shiftSelectedDate(int days) {
    setSelectedDate(_selectedDate.add(Duration(days: days)));
  }

  // --- Daily Aggregations ---

  List<FoodLogEntry> foodLogsForDate(String dateKey) =>
      _foodLogs.where((e) => e.dateKey == dateKey).toList();

  List<WorkoutSession> workoutsForDate(String dateKey) =>
      _workouts.where((e) => e.dateKey == dateKey).toList();

  List<CardioSession> cardioForDate(String dateKey) =>
      _cardioSessions.where((e) => e.dateKey == dateKey).toList();

  DailyMetric metricForDate(String dateKey) =>
      _dailyMetrics[dateKey] ?? DailyMetric(dateKey: dateKey);

  double caloriesEatenForDate(String dateKey) =>
      foodLogsForDate(dateKey).fold(0.0, (sum, e) => sum + e.calories);

  double proteinForDate(String dateKey) =>
      foodLogsForDate(dateKey).fold(0.0, (sum, e) => sum + e.protein);

  double carbsForDate(String dateKey) =>
      foodLogsForDate(dateKey).fold(0.0, (sum, e) => sum + e.carbs);

  double fatForDate(String dateKey) =>
      foodLogsForDate(dateKey).fold(0.0, (sum, e) => sum + e.fat);

  double workoutCaloriesForDate(String dateKey) =>
      workoutsForDate(dateKey).fold(0.0, (sum, w) => sum + w.caloriesBurned);

  double cardioCaloriesForDate(String dateKey) =>
      cardioForDate(dateKey).fold(0.0, (sum, c) => sum + c.caloriesBurned);

  int totalStepsForDate(String dateKey) {
    final manualSteps = metricForDate(dateKey).steps;
    final cardioSteps =
        cardioForDate(dateKey).fold(0, (sum, c) => sum + c.steps);
    return manualSteps + cardioSteps;
  }

  double stepCaloriesForDate(String dateKey) {
    // Only count calories from non-cardio steps to avoid double counting
    final manualSteps = metricForDate(dateKey).steps;
    return NutritionCalculator.caloriesFromSteps(
      steps: manualSteps,
      weightKg: _profile.weightKg,
    );
  }

  double totalBurnedForDate(String dateKey) =>
      workoutCaloriesForDate(dateKey) +
      cardioCaloriesForDate(dateKey) +
      stepCaloriesForDate(dateKey);

  double netCaloriesForDate(String dateKey) =>
      caloriesEatenForDate(dateKey) - totalBurnedForDate(dateKey);

  double remainingCaloriesForDate(String dateKey) =>
      targets.targetCalories - caloriesEatenForDate(dateKey) + totalBurnedForDate(dateKey);

  int waterMlForDate(String dateKey) => metricForDate(dateKey).waterMl;

  /// Personal record (max lifted weight) per exercise ID across all workouts.
  Map<String, double> get personalRecords {
    final prs = <String, double>{};
    for (final session in _workouts) {
      for (final ex in session.exercises) {
        final maxW = ex.maxWeight;
        if (maxW > (prs[ex.exerciseId] ?? 0)) {
          prs[ex.exerciseId] = maxW;
        }
      }
    }
    return prs;
  }

  /// Active streak: consecutive days (including today or yesterday) with any logged food/workout/cardio.
  int get activeStreakDays {
    final activeDates = <String>{
      ..._foodLogs.map((e) => e.dateKey),
      ..._workouts.map((e) => e.dateKey),
      ..._cardioSessions.map((e) => e.dateKey),
    };
    if (activeDates.isEmpty) return 0;

    var cursor = DateTime.now();
    if (!activeDates.contains(NutritionCalculator.formatDateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (activeDates.contains(NutritionCalculator.formatDateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // --- Mutations ---

  Future<void> completeOnboarding(UserProfile profile) async {
    _profile = profile;
    _onboardingCompleted = true;
    await _db.saveProfile(profile, onboardingCompleted: true);

    if (_weightEntries.isEmpty) {
      final entry = WeightEntry(
        id: 'wt_${DateTime.now().millisecondsSinceEpoch}',
        dateKey: todayKey,
        weightKg: profile.weightKg,
        note: 'الوزن الابتدائي',
      );
      _weightEntries.add(entry);
      await _db.insertWeight(entry);
    }
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _db.saveProfile(profile);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addCustomFood(FoodItem item) async {
    _customFoods.insert(0, item);
    await _db.insertCustomFood(item);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addFoodLog({
    required FoodItem food,
    required double grams,
    required MealType mealType,
    String? dateKey,
  }) async {
    final entry = FoodLogEntry(
      id: 'fl_${DateTime.now().microsecondsSinceEpoch}',
      dateKey: dateKey ?? selectedDateKey,
      mealType: mealType,
      foodNameAr: food.nameAr,
      grams: grams,
      calories: food.caloriesForGrams(grams),
      protein: food.proteinForGrams(grams),
      carbs: food.carbsForGrams(grams),
      fat: food.fatForGrams(grams),
      loggedAt: DateTime.now(),
    );
    _foodLogs.insert(0, entry);
    await _db.insertFoodLog(entry);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> deleteFoodLog(String id) async {
    _foodLogs.removeWhere((e) => e.id == id);
    await _db.deleteFoodLog(id);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addWorkout(WorkoutSession session) async {
    _workouts.insert(0, session);
    await _db.insertWorkout(session);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    _workouts.removeWhere((e) => e.id == id);
    await _db.deleteWorkout(id);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addCardioSession(CardioSession session) async {
    _cardioSessions.insert(0, session);
    await _db.insertCardio(session);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> deleteCardioSession(String id) async {
    _cardioSessions.removeWhere((e) => e.id == id);
    await _db.deleteCardio(id);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addWater(int deltaMl, {String? dateKey}) async {
    final key = dateKey ?? selectedDateKey;
    final current = metricForDate(key);
    final updated = DailyMetric(
      dateKey: key,
      waterMl: (current.waterMl + deltaMl).clamp(0, 10000),
      steps: current.steps,
    );
    _dailyMetrics[key] = updated;
    await _db.upsertDailyMetric(updated);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> addDailySteps(int deltaSteps, {String? dateKey}) async {
    final key = dateKey ?? selectedDateKey;
    final current = metricForDate(key);
    final updated = DailyMetric(
      dateKey: key,
      waterMl: current.waterMl,
      steps: (current.steps + deltaSteps).clamp(0, 150000),
    );
    _dailyMetrics[key] = updated;
    await _db.upsertDailyMetric(updated);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> setManualSteps(int steps, {String? dateKey}) async {
    final key = dateKey ?? selectedDateKey;
    final current = metricForDate(key);
    final updated = DailyMetric(
      dateKey: key,
      waterMl: current.waterMl,
      steps: steps.clamp(0, 150000),
    );
    _dailyMetrics[key] = updated;
    await _db.upsertDailyMetric(updated);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> logWeight(double weightKg, {String? note, String? dateKey}) async {
    final key = dateKey ?? todayKey;
    final entry = WeightEntry(
      id: 'wt_${DateTime.now().microsecondsSinceEpoch}',
      dateKey: key,
      weightKg: weightKg,
      note: note,
    );
    _weightEntries.add(entry);
    _weightEntries.sort((a, b) => a.dateKey.compareTo(b.dateKey));
    _profile = _profile.copyWith(weightKg: weightKg);
    await _db.insertWeight(entry);
    await _db.saveProfile(_profile);
    await _syncWebSnapshot();
    notifyListeners();
  }

  Future<void> deleteWeight(String id) async {
    _weightEntries.removeWhere((e) => e.id == id);
    await _db.deleteWeight(id);
    await _syncWebSnapshot();
    notifyListeners();
  }

  String exportBackupJson() {
    return _db.exportJson(_snapshot());
  }

  Future<void> importBackupJson(String jsonString) async {
    final data = await _db.importJson(jsonString);
    _profile = data.profile;
    _onboardingCompleted = true;
    _customFoods = List.of(data.customFoods);
    _foodLogs = List.of(data.foodLogs);
    _workouts = List.of(data.workouts);
    _cardioSessions = List.of(data.cardioSessions);
    _weightEntries = List.of(data.weightEntries);
    _dailyMetrics = Map.of(data.dailyMetrics);
    notifyListeners();
  }

  TaqaDatabaseData _snapshot() => TaqaDatabaseData(
        profile: _profile,
        onboardingCompleted: _onboardingCompleted,
        customFoods: _customFoods,
        foodLogs: _foodLogs,
        workouts: _workouts,
        cardioSessions: _cardioSessions,
        weightEntries: _weightEntries,
        dailyMetrics: _dailyMetrics,
      );

  Future<void> _syncWebSnapshot() async {
    await _db.persistWebSnapshot(_snapshot());
  }
}
