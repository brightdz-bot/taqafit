import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState appState;

  const OnboardingScreen({super.key, required this.appState});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController(text: '');
  int _step = 0;

  Gender _gender = Gender.male;
  int _age = 25;
  double _heightCm = 175;
  double _weightKg = 75;
  double _targetWeightKg = 72;
  ActivityLevel _activity = ActivityLevel.moderate;
  FitnessGoal _goal = FitnessGoal.cut;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  UserProfile _buildProfile() {
    final name = _nameCtrl.text.trim().isEmpty
        ? 'بطل طاقة فت'
        : _nameCtrl.text.trim();
    return UserProfile(
      name: name,
      gender: _gender,
      age: _age,
      heightCm: _heightCm,
      weightKg: _weightKg,
      targetWeightKg: _targetWeightKg,
      activityLevel: _activity,
      goal: _goal,
      dailyStepsGoal: 10000,
      dailyWaterMlGoal: NutritionCalculator.recommendedWaterMl(
        weightKg: _weightKg,
        activityLevel: _activity,
      ),
    );
  }

  Future<void> _finish() async {
    await widget.appState.completeOnboarding(_buildProfile());
  }

  @override
  Widget build(BuildContext context) {
    final previewProfile = _buildProfile();
    final previewTargets = NutritionCalculator.calculateTargets(previewProfile);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator bar
              Row(
                children: List.generate(3, (index) {
                  final active = index <= _step;
                  return Expanded(
                    child: Container(
                      height: 5,
                      margin: EdgeInsets.only(left: index < 2 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: switch (_step) {
                    0 => _buildStepBodyStats(),
                    1 => _buildStepGoalAndActivity(),
                    _ => _buildStepSummary(previewProfile, previewTargets),
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_step > 0) ...[
                    OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('السابق'),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _step < 2
                          ? () => setState(() => _step++)
                          : _finish,
                      child: Text(
                        _step < 2 ? 'التالي' : 'ابدأ رحلتك في طاقة فت',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBodyStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/app_icon.jpg',
              width: 82,
              height: 82,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 82,
                height: 82,
                color: AppColors.primary.withValues(alpha: 0.15),
                child: const Icon(Icons.bolt, color: AppColors.primary, size: 42),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'أهلاً بك في طاقة فت',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'رفيقك لحساب السعرات الحرارية، كمال الأجسام، الجري والمشي',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'الاسم (اختياري)',
            hintText: 'مثال: أمين',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'الجنس',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: Gender.values.map((g) {
            final selected = _gender == g;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: g == Gender.male ? 8 : 0),
                child: TaqaCard(
                  onTap: () => setState(() => _gender = g),
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : AppColors.surface,
                  borderColor: selected ? AppColors.primary : AppColors.border,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        g == Gender.male ? Icons.male : Icons.female,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        g.labelAr,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        _SliderField(
          label: 'العمر',
          valueLabel: '$_age سنة',
          value: _age.toDouble(),
          min: 14,
          max: 80,
          onChanged: (v) => setState(() => _age = v.round()),
        ),
        _SliderField(
          label: 'الطول',
          valueLabel: '${_heightCm.round()} سم',
          value: _heightCm,
          min: 135,
          max: 215,
          onChanged: (v) => setState(() => _heightCm = v.roundToDouble()),
        ),
        _SliderField(
          label: 'الوزن الحالي',
          valueLabel: '${_weightKg.toStringAsFixed(1)} كغ',
          value: _weightKg,
          min: 35,
          max: 160,
          onChanged: (v) => setState(() => _weightKg = (v * 2).round() / 2),
        ),
        _SliderField(
          label: 'الوزن المستهدف',
          valueLabel: '${_targetWeightKg.toStringAsFixed(1)} كغ',
          value: _targetWeightKg,
          min: 35,
          max: 160,
          onChanged: (v) =>
              setState(() => _targetWeightKg = (v * 2).round() / 2),
        ),
      ],
    );
  }

  Widget _buildStepGoalAndActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ما هو هدفك الرياضي؟',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        const Text(
          'سنضبط لك السعرات الحرارية ونسب البروتين والكربوهيدرات تلقائياً.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        ...FitnessGoal.values.map((g) {
          final selected = _goal == g;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaqaCard(
              onTap: () => setState(() => _goal = g),
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.14)
                  : AppColors.surface,
              borderColor: selected ? AppColors.primary : AppColors.border,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.labelAr,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          g.descriptionAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 18),
        const Text(
          'مستوى نشاطك الأسبوعي',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...ActivityLevel.values.map((level) {
          final selected = _activity == level;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TaqaCard(
              onTap: () => setState(() => _activity = level),
              color: selected
                  ? AppColors.accentCyan.withValues(alpha: 0.14)
                  : AppColors.surface,
              borderColor: selected ? AppColors.accentCyan : AppColors.border,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color:
                        selected ? AppColors.accentCyan : AppColors.textMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          level.labelAr,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          level.descriptionAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepSummary(UserProfile profile, MacroTargets targets) {
    final bmi = NutritionCalculator.calculateBmi(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'خطتك اليومية جاهزة!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'مرحباً ${profile.name}، هذه احتياجاتك المحسوبة علمياً بمعادلة Mifflin-St Jeor:',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 20),
        TaqaCard(
          borderColor: AppColors.primary.withValues(alpha: 0.5),
          color: AppColors.primary.withValues(alpha: 0.08),
          child: Column(
            children: [
              const Text(
                'هدف السعرات اليومي',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${targets.targetCalories}',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'سعرة / يوم (${profile.goal.labelAr})',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniStat('الحرق الأساسي BMR', '${targets.bmr}'),
                  _MiniStat('الحرق اليومي TDEE', '${targets.tdee}'),
                  _MiniStat(
                    'مؤشر الكتلة BMI',
                    bmi.toStringAsFixed(1),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MetricBadge(
                icon: Icons.egg_alt_outlined,
                label: 'بروتين',
                value: '${targets.proteinG} غ',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricBadge(
                icon: Icons.rice_bowl_outlined,
                label: 'كربوهيدرات',
                value: '${targets.carbsG} غ',
                color: AppColors.accentAmber,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricBadge(
                icon: Icons.water_drop_outlined,
                label: 'دهون',
                value: '${targets.fatG} غ',
                color: AppColors.accentRose,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TaqaCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.local_drink, color: AppColors.accentCyan),
                title: const Text('هدف الماء اليومي'),
                trailing: Text(
                  '${(profile.dailyWaterMlGoal / 1000).toStringAsFixed(1)} لتر',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentCyan,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.directions_walk,
                    color: AppColors.accentAmber),
                title: const Text('هدف الخطوات اليومي'),
                trailing: Text(
                  '${profile.dailyStepsGoal} خطوة',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentAmber,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'ملاحظة: جميع بياناتك تُحفظ محلياً على هاتفك بدون الحاجة للإنترنت، ويمكنك تعديل أهدافك في أي وقت.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SliderField extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderField({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TaqaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                Text(
                  valueLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 15,
                  ),
                ),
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
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
