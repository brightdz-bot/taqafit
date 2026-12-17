enum MealType {
  breakfast('الفطور'),
  lunch('الغداء'),
  dinner('العشاء'),
  snack('سناك / قبل وبعد التمرين');

  final String labelAr;
  const MealType(this.labelAr);
}

enum FoodCategory {
  algerianArab('أكلات عربية وجزائرية'),
  protein('بروتين وكمال أجسام'),
  carbs('كربوهيدرات وحبوب'),
  fruitsVeg('فواكه وخضار'),
  fatsDairy('دهون صحية وألبان'),
  supplements('مكملات ومشروبات'),
  custom('أكلاتي الخاصة');

  final String labelAr;
  const FoodCategory(this.labelAr);
}

class FoodItem {
  final String id;
  final String nameAr;
  final String? subtitleAr;
  final FoodCategory category;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double defaultServingG;
  final String defaultServingLabelAr;
  final bool isCustom;

  const FoodItem({
    required this.id,
    required this.nameAr,
    this.subtitleAr,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.defaultServingG = 100,
    this.defaultServingLabelAr = '100 غ',
    this.isCustom = false,
  });

  double caloriesForGrams(double grams) => (caloriesPer100g * grams) / 100.0;
  double proteinForGrams(double grams) => (proteinPer100g * grams) / 100.0;
  double carbsForGrams(double grams) => (carbsPer100g * grams) / 100.0;
  double fatForGrams(double grams) => (fatPer100g * grams) / 100.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'nameAr': nameAr,
        'subtitleAr': subtitleAr,
        'category': category.name,
        'caloriesPer100g': caloriesPer100g,
        'proteinPer100g': proteinPer100g,
        'carbsPer100g': carbsPer100g,
        'fatPer100g': fatPer100g,
        'defaultServingG': defaultServingG,
        'defaultServingLabelAr': defaultServingLabelAr,
        'isCustom': isCustom ? 1 : 0,
      };

  factory FoodItem.fromMap(Map<String, dynamic> map) => FoodItem(
        id: map['id'] as String,
        nameAr: map['nameAr'] as String,
        subtitleAr: map['subtitleAr'] as String?,
        category: FoodCategory.values.firstWhere(
          (c) => c.name == map['category'],
          orElse: () => FoodCategory.custom,
        ),
        caloriesPer100g: (map['caloriesPer100g'] as num).toDouble(),
        proteinPer100g: (map['proteinPer100g'] as num).toDouble(),
        carbsPer100g: (map['carbsPer100g'] as num).toDouble(),
        fatPer100g: (map['fatPer100g'] as num).toDouble(),
        defaultServingG: (map['defaultServingG'] as num?)?.toDouble() ?? 100,
        defaultServingLabelAr:
            (map['defaultServingLabelAr'] as String?) ?? '100 غ',
        isCustom: (map['isCustom'] == 1 || map['isCustom'] == true),
      );
}

class FoodLogEntry {
  final String id;
  final String dateKey; // yyyy-MM-dd
  final MealType mealType;
  final String foodNameAr;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final DateTime loggedAt;

  const FoodLogEntry({
    required this.id,
    required this.dateKey,
    required this.mealType,
    required this.foodNameAr,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.loggedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'dateKey': dateKey,
        'mealType': mealType.name,
        'foodNameAr': foodNameAr,
        'grams': grams,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'loggedAt': loggedAt.toIso8601String(),
      };

  factory FoodLogEntry.fromMap(Map<String, dynamic> map) => FoodLogEntry(
        id: map['id'] as String,
        dateKey: map['dateKey'] as String,
        mealType: MealType.values.firstWhere(
          (m) => m.name == map['mealType'],
          orElse: () => MealType.lunch,
        ),
        foodNameAr: map['foodNameAr'] as String,
        grams: (map['grams'] as num).toDouble(),
        calories: (map['calories'] as num).toDouble(),
        protein: (map['protein'] as num).toDouble(),
        carbs: (map['carbs'] as num).toDouble(),
        fat: (map['fat'] as num).toDouble(),
        loggedAt: DateTime.tryParse(map['loggedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
