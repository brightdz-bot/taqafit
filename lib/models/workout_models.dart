import 'dart:convert';

enum MuscleGroup {
  chest('الصدر'),
  back('الظهر'),
  shoulders('الأكتاف'),
  arms('الذراعين'),
  legs('الأرجل'),
  core('البطن والكور');

  final String labelAr;
  const MuscleGroup(this.labelAr);
}

class ExerciseTemplate {
  final String id;
  final String nameAr;
  final String nameEn;
  final MuscleGroup muscleGroup;
  final String equipmentAr;
  final double met;

  const ExerciseTemplate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.muscleGroup,
    required this.equipmentAr,
    this.met = 5.5,
  });
}

class WorkoutSet {
  final double weightKg;
  final int reps;
  final bool completed;

  const WorkoutSet({
    required this.weightKg,
    required this.reps,
    this.completed = true,
  });

  double get volume => weightKg * reps;

  WorkoutSet copyWith({double? weightKg, int? reps, bool? completed}) =>
      WorkoutSet(
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toMap() => {
        'weightKg': weightKg,
        'reps': reps,
        'completed': completed,
      };

  factory WorkoutSet.fromMap(Map<String, dynamic> map) => WorkoutSet(
        weightKg: (map['weightKg'] as num).toDouble(),
        reps: (map['reps'] as num).toInt(),
        completed: (map['completed'] as bool?) ?? true,
      );
}

class WorkoutExerciseLog {
  final String exerciseId;
  final String exerciseNameAr;
  final MuscleGroup muscleGroup;
  final List<WorkoutSet> sets;

  const WorkoutExerciseLog({
    required this.exerciseId,
    required this.exerciseNameAr,
    required this.muscleGroup,
    required this.sets,
  });

  double get totalVolume => sets
      .where((s) => s.completed)
      .fold(0.0, (sum, s) => sum + s.volume);

  double get maxWeight => sets
      .where((s) => s.completed)
      .fold(0.0, (best, s) => s.weightKg > best ? s.weightKg : best);

  Map<String, dynamic> toMap() => {
        'exerciseId': exerciseId,
        'exerciseNameAr': exerciseNameAr,
        'muscleGroup': muscleGroup.name,
        'sets': sets.map((s) => s.toMap()).toList(),
      };

  factory WorkoutExerciseLog.fromMap(Map<String, dynamic> map) =>
      WorkoutExerciseLog(
        exerciseId: map['exerciseId'] as String,
        exerciseNameAr: map['exerciseNameAr'] as String,
        muscleGroup: MuscleGroup.values.firstWhere(
          (m) => m.name == map['muscleGroup'],
          orElse: () => MuscleGroup.chest,
        ),
        sets: (map['sets'] as List<dynamic>? ?? [])
            .map((e) => WorkoutSet.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

class WorkoutSession {
  final String id;
  final String dateKey;
  final String titleAr;
  final int durationMinutes;
  final double caloriesBurned;
  final List<WorkoutExerciseLog> exercises;
  final DateTime completedAt;

  const WorkoutSession({
    required this.id,
    required this.dateKey,
    required this.titleAr,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.exercises,
    required this.completedAt,
  });

  double get totalVolume =>
      exercises.fold(0.0, (sum, ex) => sum + ex.totalVolume);

  int get totalCompletedSets => exercises.fold(
      0, (sum, ex) => sum + ex.sets.where((s) => s.completed).length);

  Map<String, dynamic> toMap() => {
        'id': id,
        'dateKey': dateKey,
        'titleAr': titleAr,
        'durationMinutes': durationMinutes,
        'caloriesBurned': caloriesBurned,
        'exercisesJson': jsonEncode(exercises.map((e) => e.toMap()).toList()),
        'completedAt': completedAt.toIso8601String(),
      };

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    final decoded = map['exercisesJson'] is String
        ? jsonDecode(map['exercisesJson'] as String) as List<dynamic>
        : (map['exercises'] as List<dynamic>? ?? []);
    return WorkoutSession(
      id: map['id'] as String,
      dateKey: map['dateKey'] as String,
      titleAr: map['titleAr'] as String,
      durationMinutes: (map['durationMinutes'] as num).toInt(),
      caloriesBurned: (map['caloriesBurned'] as num).toDouble(),
      exercises: decoded
          .map((e) => WorkoutExerciseLog.fromMap(e as Map<String, dynamic>))
          .toList(),
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class WorkoutRoutineTemplate {
  final String id;
  final String nameAr;
  final String subtitleAr;
  final List<String> exerciseIds;

  const WorkoutRoutineTemplate({
    required this.id,
    required this.nameAr,
    required this.subtitleAr,
    required this.exerciseIds,
  });
}
