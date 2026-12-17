import 'package:material_ui/material_ui.dart';

import '../models/food_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NutritionScreen extends StatelessWidget {
  final AppState appState;

  const NutritionScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final dateKey = appState.selectedDateKey;
    final logs = appState.foodLogsForDate(dateKey);
    final targets = appState.targets;
    final eaten = appState.caloriesEatenForDate(dateKey);
    final protein = appState.proteinForDate(dateKey);
    final carbs = appState.carbsForDate(dateKey);
    final fat = appState.fatForDate(dateKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل التغذية والأكل'),
        actions: [
          TextButton.icon(
            onPressed: () => _showCreateCustomFoodDialog(context),
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('أكلة مخصصة'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFoodPicker(context, MealType.lunch),
        backgroundColor: AppColors.primary,
        foregroundColor: const Color(0xFF032217),
        icon: const Icon(Icons.add),
        label: const Text(
          'إضافة طعام',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          // Top Macros & Calories Summary
          TaqaCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'إجمالي اليوم',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${eaten.round()} / ${targets.targetCalories} سعرة',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniMacroPill(
                        'بروتين',
                        '${protein.round()}/${targets.proteinG}غ',
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniMacroPill(
                        'كارب',
                        '${carbs.round()}/${targets.carbsG}غ',
                        AppColors.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniMacroPill(
                        'دهون',
                        '${fat.round()}/${targets.fatG}غ',
                        AppColors.accentRose,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Meal Groups
          ...MealType.values.map((mealType) {
            final mealEntries =
                logs.where((e) => e.mealType == mealType).toList();
            final mealKcal =
                mealEntries.fold(0.0, (sum, e) => sum + e.calories);
            final mealProtein =
                mealEntries.fold(0.0, (sum, e) => sum + e.protein);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaqaCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _mealIcon(mealType),
                          color: _mealColor(mealType),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mealType.labelAr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              if (mealEntries.isNotEmpty)
                                Text(
                                  '${mealKcal.round()} سعرة • ${mealProtein.round()} غ بروتين',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openFoodPicker(context, mealType),
                          icon: const Icon(Icons.add_circle,
                              color: AppColors.primary),
                          tooltip: 'إضافة لـ ${mealType.labelAr}',
                        ),
                      ],
                    ),
                    if (mealEntries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'لا توجد أطعمة مسجلة في هذه الوجبة بعد.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      )
                    else ...[
                      const Divider(height: 16),
                      ...mealEntries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.foodNameAr,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${entry.grams.round()} غ  •  ب:${entry.protein.round()}غ  ك:${entry.carbs.round()}غ  د:${entry.fat.round()}غ',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${entry.calories.round()} سعرة',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AppColors.textMuted),
                                onPressed: () =>
                                    appState.deleteFoodLog(entry.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  IconData _mealIcon(MealType type) => switch (type) {
        MealType.breakfast => Icons.wb_sunny_outlined,
        MealType.lunch => Icons.lunch_dining_outlined,
        MealType.dinner => Icons.nights_stay_outlined,
        MealType.snack => Icons.bolt_outlined,
      };

  Color _mealColor(MealType type) => switch (type) {
        MealType.breakfast => AppColors.accentAmber,
        MealType.lunch => AppColors.primary,
        MealType.dinner => AppColors.accentPurple,
        MealType.snack => AppColors.accentCyan,
      };

  void _openFoodPicker(BuildContext context, MealType initialMeal) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FoodPickerSheet(
        appState: appState,
        initialMeal: initialMeal,
      ),
    );
  }

  void _showCreateCustomFoodDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();
    final proCtrl = TextEditingController();
    final carbCtrl = TextEditingController();
    final fatCtrl = TextEditingController();
    final servingCtrl = TextEditingController(text: '100');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('إضافة أكلة جديدة (لكل 100 غ)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم الأكلة',
                  hintText: 'مثال: شوفان بالحليب والموز',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'السعرات الحرارية (لكل 100 غ)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: proCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'بروتين (غ)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: carbCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'كارب (غ)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: fatCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'دهون (غ)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: servingCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الوزن الافتراضي للحصة (غ)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final kcal = double.tryParse(kcalCtrl.text) ?? 0;
              if (name.isEmpty || kcal <= 0) return;

              final serving = double.tryParse(servingCtrl.text) ?? 100;
              final item = FoodItem(
                id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                nameAr: name,
                subtitleAr: 'أكلة مخصصة',
                category: FoodCategory.custom,
                caloriesPer100g: kcal,
                proteinPer100g: double.tryParse(proCtrl.text) ?? 0,
                carbsPer100g: double.tryParse(carbCtrl.text) ?? 0,
                fatPer100g: double.tryParse(fatCtrl.text) ?? 0,
                defaultServingG: serving,
                defaultServingLabelAr: '${serving.round()} غ',
                isCustom: true,
              );
              await appState.addCustomFood(item);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('حفظ الأكلة'),
          ),
        ],
      ),
    );
  }
}

class _MiniMacroPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniMacroPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodPickerSheet extends StatefulWidget {
  final AppState appState;
  final MealType initialMeal;

  const _FoodPickerSheet({
    required this.appState,
    required this.initialMeal,
  });

  @override
  State<_FoodPickerSheet> createState() => _FoodPickerSheetState();
}

class _FoodPickerSheetState extends State<_FoodPickerSheet> {
  final _searchCtrl = TextEditingController();
  late MealType _selectedMeal;
  FoodCategory? _selectedCategory;
  FoodItem? _selectedFood;
  double _grams = 100;

  @override
  void initState() {
    super.initState();
    _selectedMeal = widget.initialMeal;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final foods = widget.appState.allFoods.where((f) {
      if (_selectedCategory != null && f.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return f.nameAr.toLowerCase().contains(query) ||
          (f.subtitleAr?.toLowerCase().contains(query) ?? false);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.55,
      expand: false,
      builder: (context, scrollCtrl) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'اختر طعاماً',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  DropdownButton<MealType>(
                    value: _selectedMeal,
                    dropdownColor: AppColors.surfaceElevated,
                    underline: const SizedBox.shrink(),
                    items: MealType.values
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.labelAr,
                                  style: const TextStyle(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedMeal = val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_selectedFood == null) ...[
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن كسكس، دجاج، شوفان، بيض، تمر...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: const Text('الكل'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                      ),
                      ...FoodCategory.values.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text(cat.labelAr),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    controller: scrollCtrl,
                    itemCount: foods.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final food = foods[index];
                      return TaqaCard(
                        onTap: () {
                          setState(() {
                            _selectedFood = food;
                            _grams = food.defaultServingG;
                          });
                        },
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food.nameAr,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (food.subtitleAr != null)
                                    Text(
                                      food.subtitleAr!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'لكل 100غ: ب ${food.proteinPer100g.round()}غ • ك ${food.carbsPer100g.round()}غ • د ${food.fatPer100g.round()}غ',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${food.caloriesPer100g.round()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Text(
                                  'سعرة / 100غ',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ] else
                Expanded(child: _buildPortionSelector(_selectedFood!)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPortionSelector(FoodItem food) {
    final kcal = food.caloriesForGrams(_grams);
    final pro = food.proteinForGrams(_grams);
    final carb = food.carbsForGrams(_grams);
    final fat = food.fatForGrams(_grams);

    return ListView(
      children: [
        TaqaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food.nameAr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'الحصة الافتراضية: ${food.defaultServingLabelAr}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _selectedFood = null),
                    child: const Text('تغيير'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '${kcal.round()} سعرة حرارية',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MiniMacroPill(
                        'بروتين', '${pro.toStringAsFixed(1)} غ', AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniMacroPill('كارب',
                        '${carb.toStringAsFixed(1)} غ', AppColors.accentAmber),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniMacroPill(
                        'دهون', '${fat.toStringAsFixed(1)} غ', AppColors.accentRose),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الكمية بالغرام',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    '${_grams.round()} غ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _grams.clamp(10, 600),
                min: 10,
                max: 600,
                divisions: 118,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _grams = (v / 5).round() * 5),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _quickGramChip('50 غ', 50),
                  _quickGramChip('100 غ', 100),
                  _quickGramChip('حصة (${food.defaultServingG.round()}غ)',
                      food.defaultServingG),
                  _quickGramChip('حصتان (${(food.defaultServingG * 2).round()}غ)',
                      food.defaultServingG * 2),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            await widget.appState.addFoodLog(
              food: food,
              grams: _grams,
              mealType: _selectedMeal,
            );
            if (!mounted) return;
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'تمت إضافة ${food.nameAr} (${kcal.round()} سعرة) إلى ${_selectedMeal.labelAr}',
                ),
              ),
            );
          },
          icon: const Icon(Icons.check),
          label: Text('إضافة إلى ${_selectedMeal.labelAr}'),
        ),
      ],
    );
  }

  Widget _quickGramChip(String label, double grams) {
    final selected = (_grams - grams).abs() < 2;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _grams = grams.clamp(10, 600)),
    );
  }
}
