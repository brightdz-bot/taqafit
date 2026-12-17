import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cardio_models.dart';
import '../models/food_models.dart';
import '../models/user_profile.dart';
import '../models/workout_models.dart';

class DailyMetric {
  final String dateKey;
  final int waterMl;
  final int steps;

  const DailyMetric({
    required this.dateKey,
    this.waterMl = 0,
    this.steps = 0,
  });

  Map<String, dynamic> toMap() => {
        'dateKey': dateKey,
        'waterMl': waterMl,
        'steps': steps,
      };

  factory DailyMetric.fromMap(Map<String, dynamic> map) => DailyMetric(
        dateKey: map['dateKey'] as String,
        waterMl: (map['waterMl'] as num?)?.toInt() ?? 0,
        steps: (map['steps'] as num?)?.toInt() ?? 0,
      );
}

class TaqaDatabaseData {
  final UserProfile profile;
  final bool onboardingCompleted;
  final List<FoodItem> customFoods;
  final List<FoodLogEntry> foodLogs;
  final List<WorkoutSession> workouts;
  final List<CardioSession> cardioSessions;
  final List<WeightEntry> weightEntries;
  final Map<String, DailyMetric> dailyMetrics;

  const TaqaDatabaseData({
    required this.profile,
    required this.onboardingCompleted,
    required this.customFoods,
    required this.foodLogs,
    required this.workouts,
    required this.cardioSessions,
    required this.weightEntries,
    required this.dailyMetrics,
  });
}

/// Offline-first persistence backed by native SQLite (`sqflite`) on Android/iOS,
/// with an automatic SharedPreferences fallback on Web or in widget tests.
class DatabaseService {
  static const _dbName = 'taqafit_v1.db';
  static const _prefOnboarding = 'taqafit_onboarding_done';
  static const _prefProfile = 'taqafit_profile_json';
  static const _prefWebBackup = 'taqafit_web_store_json';

  final bool forceInMemory;
  Database? _db;
  TaqaDatabaseData? _memoryStore;

  DatabaseService({this.forceInMemory = false});

  bool get _useSqlite => !forceInMemory && !kIsWeb;

  Future<Database> _getDb() async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE custom_foods (
            id TEXT PRIMARY KEY,
            nameAr TEXT NOT NULL,
            subtitleAr TEXT,
            category TEXT NOT NULL,
            caloriesPer100g REAL NOT NULL,
            proteinPer100g REAL NOT NULL,
            carbsPer100g REAL NOT NULL,
            fatPer100g REAL NOT NULL,
            defaultServingG REAL NOT NULL,
            defaultServingLabelAr TEXT NOT NULL,
            isCustom INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE food_logs (
            id TEXT PRIMARY KEY,
            dateKey TEXT NOT NULL,
            mealType TEXT NOT NULL,
            foodNameAr TEXT NOT NULL,
            grams REAL NOT NULL,
            calories REAL NOT NULL,
            protein REAL NOT NULL,
            carbs REAL NOT NULL,
            fat REAL NOT NULL,
            loggedAt TEXT NOT NULL
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_food_logs_date ON food_logs(dateKey)');
        await db.execute('''
          CREATE TABLE workout_sessions (
            id TEXT PRIMARY KEY,
            dateKey TEXT NOT NULL,
            titleAr TEXT NOT NULL,
            durationMinutes INTEGER NOT NULL,
            caloriesBurned REAL NOT NULL,
            exercisesJson TEXT NOT NULL,
            completedAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE cardio_sessions (
            id TEXT PRIMARY KEY,
            dateKey TEXT NOT NULL,
            type TEXT NOT NULL,
            durationSeconds INTEGER NOT NULL,
            distanceKm REAL NOT NULL,
            steps INTEGER NOT NULL,
            caloriesBurned REAL NOT NULL,
            completedAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE weight_entries (
            id TEXT PRIMARY KEY,
            dateKey TEXT NOT NULL,
            weightKg REAL NOT NULL,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE daily_metrics (
            dateKey TEXT PRIMARY KEY,
            waterMl INTEGER NOT NULL,
            steps INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<TaqaDatabaseData> loadAll() async {
    if (forceInMemory) {
      return _memoryStore ??= TaqaDatabaseData(
        profile: UserProfile.defaultProfile(),
        onboardingCompleted: true,
        customFoods: [],
        foodLogs: [],
        workouts: [],
        cardioSessions: [],
        weightEntries: [],
        dailyMetrics: {},
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool(_prefOnboarding) ?? false;
    final profileRaw = prefs.getString(_prefProfile);
    final profile = profileRaw != null
        ? UserProfile.fromMap(jsonDecode(profileRaw) as Map<String, dynamic>)
        : UserProfile.defaultProfile();

    if (!_useSqlite) {
      final rawStore = prefs.getString(_prefWebBackup);
      if (rawStore != null) {
        try {
          final parsed = jsonDecode(rawStore) as Map<String, dynamic>;
          return _parseBackupPayload(parsed,
              fallbackOnboarding: onboardingDone);
        } catch (_) {
          // Fall through to empty state
        }
      }
      return TaqaDatabaseData(
        profile: profile,
        onboardingCompleted: onboardingDone,
        customFoods: [],
        foodLogs: [],
        workouts: [],
        cardioSessions: [],
        weightEntries: [],
        dailyMetrics: {},
      );
    }

    final db = await _getDb();
    final customFoodsRows = await db.query('custom_foods');
    final foodLogsRows =
        await db.query('food_logs', orderBy: 'loggedAt DESC');
    final workoutsRows =
        await db.query('workout_sessions', orderBy: 'completedAt DESC');
    final cardioRows =
        await db.query('cardio_sessions', orderBy: 'completedAt DESC');
    final weightRows =
        await db.query('weight_entries', orderBy: 'dateKey ASC');
    final metricsRows = await db.query('daily_metrics');

    final metricsMap = <String, DailyMetric>{};
    for (final row in metricsRows) {
      final m = DailyMetric.fromMap(row);
      metricsMap[m.dateKey] = m;
    }

    return TaqaDatabaseData(
      profile: profile,
      onboardingCompleted: onboardingDone,
      customFoods: customFoodsRows.map(FoodItem.fromMap).toList(),
      foodLogs: foodLogsRows.map(FoodLogEntry.fromMap).toList(),
      workouts: workoutsRows.map(WorkoutSession.fromMap).toList(),
      cardioSessions: cardioRows.map(CardioSession.fromMap).toList(),
      weightEntries: weightRows.map(WeightEntry.fromMap).toList(),
      dailyMetrics: metricsMap,
    );
  }

  Future<void> saveProfile(UserProfile profile,
      {bool? onboardingCompleted}) async {
    if (forceInMemory) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefProfile, jsonEncode(profile.toMap()));
    if (onboardingCompleted != null) {
      await prefs.setBool(_prefOnboarding, onboardingCompleted);
    }
  }

  Future<void> insertCustomFood(FoodItem item) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('custom_foods', item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertFoodLog(FoodLogEntry entry) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('food_logs', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteFoodLog(String id) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.delete('food_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertWorkout(WorkoutSession session) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('workout_sessions', session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteWorkout(String id) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.delete('workout_sessions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertCardio(CardioSession session) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('cardio_sessions', session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteCardio(String id) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.delete('cardio_sessions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertWeight(WeightEntry entry) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('weight_entries', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteWeight(String id) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.delete('weight_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> upsertDailyMetric(DailyMetric metric) async {
    if (!_useSqlite) return;
    final db = await _getDb();
    await db.insert('daily_metrics', metric.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> persistWebSnapshot(TaqaDatabaseData data) async {
    if (forceInMemory || _useSqlite) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefWebBackup, exportJson(data));
    await prefs.setString(_prefProfile, jsonEncode(data.profile.toMap()));
    await prefs.setBool(_prefOnboarding, data.onboardingCompleted);
  }

  String exportJson(TaqaDatabaseData data) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'TaqaFit',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': data.profile.toMap(),
      'customFoods': data.customFoods.map((e) => e.toMap()).toList(),
      'foodLogs': data.foodLogs.map((e) => e.toMap()).toList(),
      'workouts': data.workouts.map((e) => e.toMap()).toList(),
      'cardioSessions': data.cardioSessions.map((e) => e.toMap()).toList(),
      'weightEntries': data.weightEntries.map((e) => e.toMap()).toList(),
      'dailyMetrics': data.dailyMetrics.values.map((e) => e.toMap()).toList(),
    });
  }

  Future<TaqaDatabaseData> importJson(String jsonString) async {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final data = _parseBackupPayload(decoded, fallbackOnboarding: true);

    await saveProfile(data.profile, onboardingCompleted: true);

    if (_useSqlite) {
      final db = await _getDb();
      await db.transaction((txn) async {
        for (final table in [
          'custom_foods',
          'food_logs',
          'workout_sessions',
          'cardio_sessions',
          'weight_entries',
          'daily_metrics',
        ]) {
          await txn.delete(table);
        }
        for (final f in data.customFoods) {
          await txn.insert('custom_foods', f.toMap());
        }
        for (final l in data.foodLogs) {
          await txn.insert('food_logs', l.toMap());
        }
        for (final w in data.workouts) {
          await txn.insert('workout_sessions', w.toMap());
        }
        for (final c in data.cardioSessions) {
          await txn.insert('cardio_sessions', c.toMap());
        }
        for (final wt in data.weightEntries) {
          await txn.insert('weight_entries', wt.toMap());
        }
        for (final dm in data.dailyMetrics.values) {
          await txn.insert('daily_metrics', dm.toMap());
        }
      });
    } else if (!forceInMemory) {
      await persistWebSnapshot(data);
    } else {
      _memoryStore = data;
    }

    return data;
  }

  TaqaDatabaseData _parseBackupPayload(
    Map<String, dynamic> map, {
    required bool fallbackOnboarding,
  }) {
    final metrics = <String, DailyMetric>{};
    for (final raw in (map['dailyMetrics'] as List<dynamic>? ?? [])) {
      final m = DailyMetric.fromMap(raw as Map<String, dynamic>);
      metrics[m.dateKey] = m;
    }
    return TaqaDatabaseData(
      profile: map['profile'] is Map<String, dynamic>
          ? UserProfile.fromMap(map['profile'] as Map<String, dynamic>)
          : UserProfile.defaultProfile(),
      onboardingCompleted: fallbackOnboarding,
      customFoods: (map['customFoods'] as List<dynamic>? ?? [])
          .map((e) => FoodItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      foodLogs: (map['foodLogs'] as List<dynamic>? ?? [])
          .map((e) => FoodLogEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      workouts: (map['workouts'] as List<dynamic>? ?? [])
          .map((e) => WorkoutSession.fromMap(e as Map<String, dynamic>))
          .toList(),
      cardioSessions: (map['cardioSessions'] as List<dynamic>? ?? [])
          .map((e) => CardioSession.fromMap(e as Map<String, dynamic>))
          .toList(),
      weightEntries: (map['weightEntries'] as List<dynamic>? ?? [])
          .map((e) => WeightEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      dailyMetrics: metrics,
    );
  }
}
