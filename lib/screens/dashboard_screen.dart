import 'package:material_ui/material_ui.dart';

import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_ring_painter.dart';
import '../widgets/common_widgets.dart';
import 'calculator_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppState appState;
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final dateKey = appState.selectedDateKey;
    final targets = appState.targets;
    final eaten = appState.caloriesEatenForDate(dateKey);
    final burned = appState.totalBurnedForDate(dateKey);
    final protein = appState.proteinForDate(dateKey);
    final carbs = appState.carbsForDate(dateKey);
    final fat = appState.fatForDate(dateKey);
    final waterMl = appState.waterMlForDate(dateKey);
    final waterGoal = appState.profile.dailyWaterMlGoal;
    final steps = appState.totalStepsForDate(dateKey);
    final stepsGoal = appState.profile.dailyStepsGoal;
    final stepsKm = NutritionCalculator.distanceKmFromSteps(
      steps: steps,
      heightCm: appState.profile.heightCm,
    );
    final streak = appState.activeStreakDays;
    final todayWorkouts = appState.workoutsForDate(dateKey);
    final todayCardio = appState.cardioForDate(dateKey);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/app_icon.jpg',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.bolt, color: AppColors.primary, size: 28),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'طاقة فت',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
                Text(
                  'أهلاً ${appState.profile.name} • ${appState.profile.goal.labelAr}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (streak > 0)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: AppColors.accentAmber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: AppColors.accentAmber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$streak يوم',
                    style: const TextStyle(
                      color: AppColors.accentAmber,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          IconButton(
            tooltip: 'حاسبة السعرات والماكروز',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CalculatorScreen(appState: appState),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Date switcher strip
          _DateStrip(appState: appState),
          const SizedBox(height: 14),

          // Hero Calorie Ring Card
          TaqaCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _CalorieSideStat(
                        icon: Icons.restaurant,
                        color: AppColors.primary,
                        label: 'مستهلك',
                        value: '${eaten.round()}',
                      ),
                    ),
                    CalorieRingWidget(
                      eaten: eaten,
                      burned: burned,
                      target: targets.targetCalories.toDouble(),
                    ),
                    Expanded(
                      child: _CalorieSideStat(
                        icon: Icons.local_fire_department,
                        color: AppColors.accentAmber,
                        label: 'محروق',
                        value: '${burned.round()}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SmallFormulaItem('الهدف الأساسي', '${targets.targetCalories}'),
                      const Text('+', style: TextStyle(color: AppColors.textMuted)),
                      _SmallFormulaItem('الرياضة', '${burned.round()}'),
                      const Text('-', style: TextStyle(color: AppColors.textMuted)),
                      _SmallFormulaItem('الأكل', '${eaten.round()}'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                MacroBarWidget(
                  label: 'البروتين',
                  currentG: protein,
                  targetG: targets.proteinG,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                MacroBarWidget(
                  label: 'الكربوهيدرات',
                  currentG: carbs,
                  targetG: targets.carbsG,
                  color: AppColors.accentAmber,
                ),
                const SizedBox(height: 12),
                MacroBarWidget(
                  label: 'الدهون الصحية',
                  currentG: fat,
                  targetG: targets.fatG,
                  color: AppColors.accentRose,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Actions Grid
          const SectionHeader(title: 'إجراءات سريعة'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.restaurant_menu,
                  title: 'إضافة وجبة',
                  subtitle: 'أكلات عربية ورياضية',
                  color: AppColors.primary,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.fitness_center,
                  title: 'تمرين حديد',
                  subtitle: 'جولات وأوزان',
                  color: AppColors.accentPurple,
                  onTap: () => onNavigateTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.directions_run,
                  title: 'جري ومشي',
                  subtitle: 'عداد وحرق سعرات',
                  color: AppColors.accentCyan,
                  onTap: () => onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.calculate,
                  title: 'حاسبة السعرات',
                  subtitle: 'BMR • TDEE • ماكروز',
                  color: AppColors.accentAmber,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CalculatorScreen(appState: appState),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Steps & Water Row
          Row(
            children: [
              Expanded(
                child: TaqaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.directions_walk,
                              color: AppColors.accentAmber, size: 20),
                          const SizedBox(width: 6),
                          const Text(
                            'الخطوات',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$steps',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.accentAmber,
                        ),
                      ),
                      Text(
                        'من $stepsGoal • ${stepsKm.toStringAsFixed(1)} كم',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (steps / stepsGoal).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceElevated,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.accentAmber),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _TinyStepButton(
                              label: '+500',
                              color: AppColors.accentAmber,
                              onTap: () => appState.addDailySteps(500),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _TinyStepButton(
                              label: '+1000',
                              color: AppColors.accentAmber,
                              onTap: () => appState.addDailySteps(1000),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TaqaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.water_drop,
                              color: AppColors.accentCyan, size: 20),
                          const SizedBox(width: 6),
                          const Text(
                            'شرب الماء',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${(waterMl / 1000).toStringAsFixed(2)} لتر',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.accentCyan,
                        ),
                      ),
                      Text(
                        'الهدف ${(waterGoal / 1000).toStringAsFixed(1)} لتر',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (waterMl / waterGoal).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceElevated,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.accentCyan),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _TinyStepButton(
                              label: '+250 مل',
                              color: AppColors.accentCyan,
                              onTap: () => appState.addWater(250),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _TinyStepButton(
                              label: '+500 مل',
                              color: AppColors.accentCyan,
                              onTap: () => appState.addWater(500),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Today's Sports Summary
          SectionHeader(
            title: 'نشاط اليوم الرياضي',
            actionLabel: 'عرض السجل',
            onAction: () => onNavigateTab(4),
          ),
          const SizedBox(height: 10),
          if (todayWorkouts.isEmpty && todayCardio.isEmpty)
            TaqaCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.sports_gymnastics,
                        color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'لم تسجّل أي تمرين حديد أو جلسة جري اليوم بعد. ابدأ الآن لتحرق سعرات إضافية!',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ...todayWorkouts.map(
              (w) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TaqaCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentPurple.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.fitness_center,
                            color: AppColors.accentPurple, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.titleAr,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${w.durationMinutes} دقيقة • ${w.totalCompletedSets} جولة • حجم ${w.totalVolume.round()} كغ',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '-${w.caloriesBurned.round()} سعرة',
                        style: const TextStyle(
                          color: AppColors.accentAmber,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ...todayCardio.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TaqaCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.directions_run,
                            color: AppColors.accentCyan, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.type.labelAr,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${c.distanceKm.toStringAsFixed(2)} كم • ${(c.durationSeconds / 60).round()} د • ${c.formattedPace}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '-${c.caloriesBurned.round()} سعرة',
                        style: const TextStyle(
                          color: AppColors.accentAmber,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  final AppState appState;

  const _DateStrip({required this.appState});

  String _formatArabicDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;
    if (diff == 0) return 'اليوم • ${date.day}/${date.month}/${date.year}';
    if (diff == -1) return 'أمس • ${date.day}/${date.month}/${date.year}';
    if (diff == 1) return 'غداً • ${date.day}/${date.month}/${date.year}';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return TaqaCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => appState.shiftSelectedDate(-1),
            tooltip: 'اليوم السابق',
          ),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => appState.setSelectedDate(DateTime.now()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 15, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    _formatArabicDate(appState.selectedDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => appState.shiftSelectedDate(1),
            tooltip: 'اليوم التالي',
          ),
        ],
      ),
    );
  }
}

class _CalorieSideStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _CalorieSideStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SmallFormulaItem extends StatelessWidget {
  final String label;
  final String value;
  const _SmallFormulaItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TaqaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyStepButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TinyStepButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
