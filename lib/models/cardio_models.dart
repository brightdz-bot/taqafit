enum CardioType {
  walking('مشي عادي', 3.5, 4.8, 1300),
  briskWalking('مشي سريع', 4.8, 6.2, 1350),
  jogging('هرولة خفيفة', 7.5, 8.0, 1150),
  running('جري متوسط/سريع', 10.5, 10.5, 1050),
  cycling('دراجة هوائية', 7.8, 18.0, 0),
  jumpRope('قفز الحبل', 11.5, 0.0, 120);

  final String labelAr;
  final double met;
  final double typicalSpeedKmh;
  final int stepsPerKmOrMin; // steps per km for walking/running, or per min for jumpRope

  const CardioType(
    this.labelAr,
    this.met,
    this.typicalSpeedKmh,
    this.stepsPerKmOrMin,
  );
}

class CardioSession {
  final String id;
  final String dateKey;
  final CardioType type;
  final int durationSeconds;
  final double distanceKm;
  final int steps;
  final double caloriesBurned;
  final DateTime completedAt;

  const CardioSession({
    required this.id,
    required this.dateKey,
    required this.type,
    required this.durationSeconds,
    required this.distanceKm,
    required this.steps,
    required this.caloriesBurned,
    required this.completedAt,
  });

  double get durationMinutes => durationSeconds / 60.0;

  double get speedKmh =>
      durationSeconds > 0 ? distanceKm / (durationSeconds / 3600.0) : 0.0;

  /// Pace in minutes per kilometer (min/km)
  double get paceMinPerKm =>
      distanceKm > 0.01 ? durationMinutes / distanceKm : 0.0;

  String get formattedPace {
    if (distanceKm <= 0.01 || durationSeconds <= 0) return '--:--';
    final totalSecPerKm = (durationSeconds / distanceKm).round();
    final mins = totalSecPerKm ~/ 60;
    final secs = totalSecPerKm % 60;
    return '$mins:${secs.toString().padLeft(2, '0')} د/كم';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'dateKey': dateKey,
        'type': type.name,
        'durationSeconds': durationSeconds,
        'distanceKm': distanceKm,
        'steps': steps,
        'caloriesBurned': caloriesBurned,
        'completedAt': completedAt.toIso8601String(),
      };

  factory CardioSession.fromMap(Map<String, dynamic> map) => CardioSession(
        id: map['id'] as String,
        dateKey: map['dateKey'] as String,
        type: CardioType.values.firstWhere(
          (t) => t.name == map['type'],
          orElse: () => CardioType.running,
        ),
        durationSeconds: (map['durationSeconds'] as num).toInt(),
        distanceKm: (map['distanceKm'] as num).toDouble(),
        steps: (map['steps'] as num).toInt(),
        caloriesBurned: (map['caloriesBurned'] as num).toDouble(),
        completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class WeightEntry {
  final String id;
  final String dateKey;
  final double weightKg;
  final String? note;

  const WeightEntry({
    required this.id,
    required this.dateKey,
    required this.weightKg,
    this.note,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'dateKey': dateKey,
        'weightKg': weightKg,
        'note': note,
      };

  factory WeightEntry.fromMap(Map<String, dynamic> map) => WeightEntry(
        id: map['id'] as String,
        dateKey: map['dateKey'] as String,
        weightKg: (map['weightKg'] as num).toDouble(),
        note: map['note'] as String?,
      );
}
