enum Gender {
  male,
  female;

  String get labelAr => this == Gender.male ? 'ذكر' : 'أنثى';
}

enum ActivityLevel {
  sedentary(1.2, 'خامل', 'عمل مكتبي وقليل الحركة'),
  light(1.375, 'نشاط خفيف', 'مشي أو تمرين 1-3 أيام بالأسبوع'),
  moderate(1.55, 'نشاط متوسط', 'تمرين 3-5 أيام بالأسبوع'),
  active(1.725, 'نشاط عالٍ', 'تمرين قوي 6-7 أيام بالأسبوع'),
  veryActive(1.9, 'رياضي محترف', 'تمارين شاقة أو فترتان يومياً');

  final double multiplier;
  final String labelAr;
  final String descriptionAr;

  const ActivityLevel(this.multiplier, this.labelAr, this.descriptionAr);
}

enum FitnessGoal {
  aggressiveCut(-500, 'تنشيف سريع', 'خسارة دهون أسرع (-500 سعرة)', 0.35, 0.40, 0.25),
  cut(-300, 'تنشيف متوازن', 'حرق دهون مع الحفاظ على العضل (-300 سعرة)', 0.35, 0.40, 0.25),
  maintain(0, 'ثبات الوزن', 'الحفاظ على الوزن واللياقة الحالية', 0.30, 0.45, 0.25),
  leanBulk(250, 'تضخيم نظيف', 'بناء عضلي بأقل دهون (+250 سعرة)', 0.30, 0.48, 0.22),
  bulk(450, 'تضخيم سريع', 'زيادة الوزن والكتلة العضلية (+450 سعرة)', 0.28, 0.50, 0.22);

  final int calorieDelta;
  final String labelAr;
  final String descriptionAr;
  final double proteinRatio;
  final double carbsRatio;
  final double fatRatio;

  const FitnessGoal(
    this.calorieDelta,
    this.labelAr,
    this.descriptionAr,
    this.proteinRatio,
    this.carbsRatio,
    this.fatRatio,
  );
}

class UserProfile {
  final String name;
  final Gender gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final double targetWeightKg;
  final ActivityLevel activityLevel;
  final FitnessGoal goal;
  final int dailyStepsGoal;
  final int dailyWaterMlGoal;
  final int? customCalorieTarget;
  final int? customProteinG;
  final int? customCarbsG;
  final int? customFatG;

  const UserProfile({
    required this.name,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.activityLevel,
    required this.goal,
    this.dailyStepsGoal = 10000,
    this.dailyWaterMlGoal = 3000,
    this.customCalorieTarget,
    this.customProteinG,
    this.customCarbsG,
    this.customFatG,
  });

  factory UserProfile.defaultProfile() => const UserProfile(
        name: 'بطل طاقة فت',
        gender: Gender.male,
        age: 26,
        heightCm: 176,
        weightKg: 76,
        targetWeightKg: 74,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.cut,
        dailyStepsGoal: 10000,
        dailyWaterMlGoal: 3000,
      );

  UserProfile copyWith({
    String? name,
    Gender? gender,
    int? age,
    double? heightCm,
    double? weightKg,
    double? targetWeightKg,
    ActivityLevel? activityLevel,
    FitnessGoal? goal,
    int? dailyStepsGoal,
    int? dailyWaterMlGoal,
    int? customCalorieTarget,
    int? customProteinG,
    int? customCarbsG,
    int? customFatG,
    bool clearCustomTargets = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      dailyStepsGoal: dailyStepsGoal ?? this.dailyStepsGoal,
      dailyWaterMlGoal: dailyWaterMlGoal ?? this.dailyWaterMlGoal,
      customCalorieTarget: clearCustomTargets
          ? null
          : (customCalorieTarget ?? this.customCalorieTarget),
      customProteinG:
          clearCustomTargets ? null : (customProteinG ?? this.customProteinG),
      customCarbsG:
          clearCustomTargets ? null : (customCarbsG ?? this.customCarbsG),
      customFatG: clearCustomTargets ? null : (customFatG ?? this.customFatG),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'gender': gender.name,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'targetWeightKg': targetWeightKg,
        'activityLevel': activityLevel.name,
        'goal': goal.name,
        'dailyStepsGoal': dailyStepsGoal,
        'dailyWaterMlGoal': dailyWaterMlGoal,
        'customCalorieTarget': customCalorieTarget,
        'customProteinG': customProteinG,
        'customCarbsG': customCarbsG,
        'customFatG': customFatG,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: (map['name'] as String?) ?? 'بطل طاقة فت',
      gender: Gender.values.firstWhere(
        (g) => g.name == map['gender'],
        orElse: () => Gender.male,
      ),
      age: (map['age'] as num?)?.toInt() ?? 26,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 176,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 76,
      targetWeightKg: (map['targetWeightKg'] as num?)?.toDouble() ?? 74,
      activityLevel: ActivityLevel.values.firstWhere(
        (a) => a.name == map['activityLevel'],
        orElse: () => ActivityLevel.moderate,
      ),
      goal: FitnessGoal.values.firstWhere(
        (g) => g.name == map['goal'],
        orElse: () => FitnessGoal.cut,
      ),
      dailyStepsGoal: (map['dailyStepsGoal'] as num?)?.toInt() ?? 10000,
      dailyWaterMlGoal: (map['dailyWaterMlGoal'] as num?)?.toInt() ?? 3000,
      customCalorieTarget: (map['customCalorieTarget'] as num?)?.toInt(),
      customProteinG: (map['customProteinG'] as num?)?.toInt(),
      customCarbsG: (map['customCarbsG'] as num?)?.toInt(),
      customFatG: (map['customFatG'] as num?)?.toInt(),
    );
  }
}
