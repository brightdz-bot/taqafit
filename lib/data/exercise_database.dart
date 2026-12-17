import '../models/workout_models.dart';

class ExerciseDatabase {
  static const List<ExerciseTemplate> exercises = [
    // الصدر
    ExerciseTemplate(
      id: 'chest_bench_press',
      nameAr: 'ضغط صدر مستوي بالبار',
      nameEn: 'Barbell Bench Press',
      muscleGroup: MuscleGroup.chest,
      equipmentAr: 'بار ومقعد',
      met: 6.0,
    ),
    ExerciseTemplate(
      id: 'chest_incline_db',
      nameAr: 'ضغط صدر علوي بالدمبل',
      nameEn: 'Incline Dumbbell Press',
      muscleGroup: MuscleGroup.chest,
      equipmentAr: 'دمبل',
      met: 5.8,
    ),
    ExerciseTemplate(
      id: 'chest_cable_fly',
      nameAr: 'تفتيح صدر بالكابل',
      nameEn: 'Cable Chest Fly',
      muscleGroup: MuscleGroup.chest,
      equipmentAr: 'كابل',
      met: 4.8,
    ),
    ExerciseTemplate(
      id: 'chest_dips',
      nameAr: 'تغطيس متوازي للصدر',
      nameEn: 'Chest Dips',
      muscleGroup: MuscleGroup.chest,
      equipmentAr: 'متوازي',
      met: 6.2,
    ),
    ExerciseTemplate(
      id: 'chest_pushups',
      nameAr: 'تمارين الضغط (بوش أب)',
      nameEn: 'Push-Ups',
      muscleGroup: MuscleGroup.chest,
      equipmentAr: 'وزن الجسم',
      met: 5.5,
    ),

    // الظهر
    ExerciseTemplate(
      id: 'back_pullups',
      nameAr: 'عقلة (سحب لأعلى)',
      nameEn: 'Pull-Ups',
      muscleGroup: MuscleGroup.back,
      equipmentAr: 'عقلة',
      met: 6.5,
    ),
    ExerciseTemplate(
      id: 'back_lat_pulldown',
      nameAr: 'سحب علوي واسع للظهر',
      nameEn: 'Lat Pulldown',
      muscleGroup: MuscleGroup.back,
      equipmentAr: 'جهاز سحب',
      met: 5.2,
    ),
    ExerciseTemplate(
      id: 'back_barbell_row',
      nameAr: 'تجديف بالبار',
      nameEn: 'Barbell Bent-Over Row',
      muscleGroup: MuscleGroup.back,
      equipmentAr: 'بار',
      met: 6.2,
    ),
    ExerciseTemplate(
      id: 'back_seated_row',
      nameAr: 'تجديف أرضي بالكابل',
      nameEn: 'Seated Cable Row',
      muscleGroup: MuscleGroup.back,
      equipmentAr: 'كابل',
      met: 5.4,
    ),
    ExerciseTemplate(
      id: 'back_deadlift',
      nameAr: 'الرفعة الميتة (ديدلفت)',
      nameEn: 'Deadlift',
      muscleGroup: MuscleGroup.back,
      equipmentAr: 'بار',
      met: 6.8,
    ),

    // الأكتاف
    ExerciseTemplate(
      id: 'sh_ohp',
      nameAr: 'ضغط أكتاف علوي بالبار / الدمبل',
      nameEn: 'Overhead Shoulder Press',
      muscleGroup: MuscleGroup.shoulders,
      equipmentAr: 'بار أو دمبل',
      met: 5.8,
    ),
    ExerciseTemplate(
      id: 'sh_lateral_raise',
      nameAr: 'رفرفة جانبية للكتف بالدمبل',
      nameEn: 'Dumbbell Lateral Raise',
      muscleGroup: MuscleGroup.shoulders,
      equipmentAr: 'دمبل',
      met: 4.5,
    ),
    ExerciseTemplate(
      id: 'sh_face_pull',
      nameAr: 'سحب للوجه (كتف خلفي)',
      nameEn: 'Face Pull',
      muscleGroup: MuscleGroup.shoulders,
      equipmentAr: 'حبل كابل',
      met: 4.6,
    ),
    ExerciseTemplate(
      id: 'sh_rear_delt',
      nameAr: 'رفرفة خلفية للكتف',
      nameEn: 'Rear Delt Fly',
      muscleGroup: MuscleGroup.shoulders,
      equipmentAr: 'دمبل أو جهاز',
      met: 4.5,
    ),

    // الذراعين
    ExerciseTemplate(
      id: 'arm_barbell_curl',
      nameAr: 'بايسيبس بالبار',
      nameEn: 'Barbell Bicep Curl',
      muscleGroup: MuscleGroup.arms,
      equipmentAr: 'بار',
      met: 4.8,
    ),
    ExerciseTemplate(
      id: 'arm_hammer_curl',
      nameAr: 'بايسيبس مطرقة (هامر)',
      nameEn: 'Hammer Curl',
      muscleGroup: MuscleGroup.arms,
      equipmentAr: 'دمبل',
      met: 4.6,
    ),
    ExerciseTemplate(
      id: 'arm_tricep_pushdown',
      nameAr: 'ترايسيبس بالكابل (حبل)',
      nameEn: 'Tricep Rope Pushdown',
      muscleGroup: MuscleGroup.arms,
      equipmentAr: 'كابل',
      met: 4.8,
    ),
    ExerciseTemplate(
      id: 'arm_skullcrusher',
      nameAr: 'ترايسيبس بالبار الزجزاج (نائم)',
      nameEn: 'EZ-Bar Skullcrusher',
      muscleGroup: MuscleGroup.arms,
      equipmentAr: 'بار زجزاج',
      met: 5.0,
    ),

    // الأرجل
    ExerciseTemplate(
      id: 'leg_squat',
      nameAr: 'سكوات خلفي بالبار',
      nameEn: 'Barbell Back Squat',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'بار',
      met: 6.8,
    ),
    ExerciseTemplate(
      id: 'leg_press',
      nameAr: 'دفع أرجل بالجهاز (Leg Press)',
      nameEn: 'Leg Press',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'جهاز',
      met: 6.0,
    ),
    ExerciseTemplate(
      id: 'leg_rdl',
      nameAr: 'رفعة رومانية للخلفيات (RDL)',
      nameEn: 'Romanian Deadlift',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'بار أو دمبل',
      met: 6.2,
    ),
    ExerciseTemplate(
      id: 'leg_extension',
      nameAr: 'رفرفة أمامية للفخذ',
      nameEn: 'Leg Extension',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'جهاز',
      met: 5.0,
    ),
    ExerciseTemplate(
      id: 'leg_curl',
      nameAr: 'ثني أرجل خلفي',
      nameEn: 'Leg Curl',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'جهاز',
      met: 5.0,
    ),
    ExerciseTemplate(
      id: 'leg_calf_raise',
      nameAr: 'تمرين السمانة (البطة)',
      nameEn: 'Standing Calf Raise',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'جهاز أو دمبل',
      met: 4.5,
    ),
    ExerciseTemplate(
      id: 'leg_lunges',
      nameAr: 'طعن أمامي بالدمبل (لانجز)',
      nameEn: 'Walking Lunges',
      muscleGroup: MuscleGroup.legs,
      equipmentAr: 'دمبل',
      met: 6.2,
    ),

    // البطن والكور
    ExerciseTemplate(
      id: 'core_plank',
      nameAr: 'بلانك (ثبات البطن)',
      nameEn: 'Plank',
      muscleGroup: MuscleGroup.core,
      equipmentAr: 'وزن الجسم',
      met: 4.5,
    ),
    ExerciseTemplate(
      id: 'core_leg_raise',
      nameAr: 'رفع أرجل معلق للبطن السفلي',
      nameEn: 'Hanging Leg Raise',
      muscleGroup: MuscleGroup.core,
      equipmentAr: 'عقلة',
      met: 5.5,
    ),
    ExerciseTemplate(
      id: 'core_cable_crunch',
      nameAr: 'طحن البطن بالكابل',
      nameEn: 'Cable Crunch',
      muscleGroup: MuscleGroup.core,
      equipmentAr: 'كابل',
      met: 5.0,
    ),
  ];

  static const List<WorkoutRoutineTemplate> templates = [
    WorkoutRoutineTemplate(
      id: 'tpl_push',
      nameAr: 'يوم الدفع (Push)',
      subtitleAr: 'صدر • أكتاف أمامية وجانبية • ترايسيبس',
      exerciseIds: [
        'chest_bench_press',
        'chest_incline_db',
        'chest_cable_fly',
        'sh_ohp',
        'sh_lateral_raise',
        'arm_tricep_pushdown',
      ],
    ),
    WorkoutRoutineTemplate(
      id: 'tpl_pull',
      nameAr: 'يوم السحب (Pull)',
      subtitleAr: 'ظهر • كتف خلفي • بايسيبس',
      exerciseIds: [
        'back_pullups',
        'back_barbell_row',
        'back_lat_pulldown',
        'back_seated_row',
        'sh_face_pull',
        'arm_barbell_curl',
        'arm_hammer_curl',
      ],
    ),
    WorkoutRoutineTemplate(
      id: 'tpl_legs',
      nameAr: 'يوم الأرجل (Legs)',
      subtitleAr: 'أماميات • خلفيات • سمانة • بطن',
      exerciseIds: [
        'leg_squat',
        'leg_press',
        'leg_rdl',
        'leg_extension',
        'leg_curl',
        'leg_calf_raise',
        'core_leg_raise',
      ],
    ),
    WorkoutRoutineTemplate(
      id: 'tpl_fullbody',
      nameAr: 'تمرين كامل الجسم (Full Body)',
      subtitleAr: 'مثالي للمبتدئين أو 3 أيام أسبوعياً',
      exerciseIds: [
        'leg_squat',
        'chest_bench_press',
        'back_barbell_row',
        'sh_ohp',
        'arm_barbell_curl',
        'core_plank',
      ],
    ),
  ];

  static ExerciseTemplate? findById(String id) {
    for (final ex in exercises) {
      if (ex.id == id) return ex;
    }
    return null;
  }
}
