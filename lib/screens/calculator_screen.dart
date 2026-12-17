import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  final AppState appState;

  const CalculatorScreen({super.key, required this.appState});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late Gender _gender;
  late int _age;
  late double _heightCm;
  late double _weightKg;
  late ActivityLevel _activity;
  late FitnessGoal _goal;

  @override
  void initState() {
    super.initState();
    final p = widget.appState.profile;
    _gender = p.gender;
    _age = p.age;
    _heightCm = p.heightCm;
    _weightKg = p.weightKg;
    _activity = p.activityLevel;
    _goal = p.goal;
  }

  @override
  Widget build(BuildContext context) {
    final tempProfile = widget.appState.profile.copyWith(
      gender: _gender,
      age: _age,
      heightCm: _heightCm,
      weightKg: _weightKg,
      activityLevel: _activity,
      goal: _goal,
      clearCustomTargets: true,
    );
    final result = NutritionCalculator.calculateTargets(tempProfile);
    final bmi = NutritionCalculator.calculateBmi(
      weightKg: _weightKg,
      heightCm: _heightCm,
    );
    final waterMl = NutritionCalculator.recommendedWaterMl(
      weightKg: _weightKg,
      activityLevel: _activity,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة السعرات والماكروز')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Live Results Banner
          TaqaCard(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderColor: AppColors.primary.withValues(alpha: 0.45),
            child: Column(
              children: [
                const Text(
                  'احتياجك اليومي المستهدف',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.targetCalories} سعرة',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _CalcStat('BMR', '${result.bmr}'),
                    _CalcStat('TDEE', '${result.tdee}'),
                    _CalcStat('BMI', '${bmi.toStringAsFixed(1)} (${NutritionCalculator.bmiCategoryAr(bmi)})'),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: MetricBadge(
                        icon: Icons.egg_alt_outlined,
                        label: 'بروتين',
                        value: '${result.proteinG} غ',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MetricBadge(
                        icon: Icons.rice_bowl_outlined,
                        label: 'كارب',
                        value: '${result.carbsG} غ',
                        color: AppColors.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MetricBadge(
                        icon: Icons.water_drop_outlined,
                        label: 'دهون',
                        value: '${result.fatG} غ',
                        color: AppColors.accentRose,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Gender
          Row(
            children: Gender.values.map((g) {
              final sel = _gender == g;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: g == Gender.male ? 8 : 0),
                  child: ChoiceChip(
                    selected: sel,
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(g.labelAr, textAlign: TextAlign.center),
                    ),
                    onSelected: (_) => setState(() => _gender = g),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          TaqaCard(
            child: Column(
              children: [
                _CompactSlider(
                  label: 'العمر',
                  valText: '$_age سنة',
                  value: _age.toDouble(),
                  min: 14,
                  max: 80,
                  onChanged: (v) => setState(() => _age = v.round()),
                ),
                _CompactSlider(
                  label: 'الطول',
                  valText: '${_heightCm.round()} سم',
                  value: _heightCm,
                  min: 135,
                  max: 215,
                  onChanged: (v) => setState(() => _heightCm = v.roundToDouble()),
                ),
                _CompactSlider(
                  label: 'الوزن',
                  valText: '${_weightKg.toStringAsFixed(1)} كغ',
                  value: _weightKg,
                  min: 35,
                  max: 160,
                  onChanged: (v) =>
                      setState(() => _weightKg = (v * 2).round() / 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          const Text('الهدف الرياضي',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FitnessGoal.values.map((g) {
              return ChoiceChip(
                selected: _goal == g,
                label: Text(g.labelAr),
                onSelected: (_) => setState(() => _goal = g),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          const Text('مستوى النشاط',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          ...ActivityLevel.values.map((a) {
            final selected = _activity == a;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaqaCard(
                onTap: () => setState(() => _activity = a),
                color: selected
                    ? AppColors.accentCyan.withValues(alpha: 0.14)
                    : AppColors.surface,
                borderColor: selected ? AppColors.accentCyan : AppColors.border,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected
                          ? AppColors.accentCyan
                          : AppColors.textMuted,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.labelAr,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text(a.descriptionAr,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: () async {
              await widget.appState.updateProfile(
                tempProfile.copyWith(dailyWaterMlGoal: waterMl),
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'تم اعتماد هدف ${result.targetCalories} سعرة يومياً في ملفك الشخصي',
                  ),
                ),
              );
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check),
            label: const Text('اعتماد هذه الأهداف في ملفي'),
          ),
        ],
      ),
    );
  }
}

class _CalcStat extends StatelessWidget {
  final String title;
  final String value;
  const _CalcStat(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      ],
    );
  }
}

class _CompactSlider extends StatelessWidget {
  final String label;
  final String valText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _CompactSlider({
    required this.label,
    required this.valText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(valText,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
