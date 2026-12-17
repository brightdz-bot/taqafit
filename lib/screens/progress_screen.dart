import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/user_profile.dart';
import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/progress_charts.dart';
import 'calculator_screen.dart';

class ProgressScreen extends StatelessWidget {
  final AppState appState;

  const ProgressScreen({super.key, required this.appState});

  List<DayCalorieStat> _last7DaysStats() {
    final now = DateTime.now();
    final stats = <DayCalorieStat>[];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = NutritionCalculator.formatDateKey(date);
      stats.add(
        DayCalorieStat(
          label: '${date.day}/${date.month}',
          eaten: appState.caloriesEatenForDate(key),
          burned: appState.totalBurnedForDate(key),
        ),
      );
    }
    return stats;
  }

  @override
  Widget build(BuildContext context) {
    final profile = appState.profile;
    final targets = appState.targets;
    final bmi = NutritionCalculator.calculateBmi(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
    );
    final weightDiff = profile.weightKg - profile.targetWeightKg;
    final last7Days = _last7DaysStats();

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقدم والملف الشخصي'),
        actions: [
          IconButton(
            tooltip: 'حاسبة السعرات',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CalculatorScreen(appState: appState),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Profile Summary Banner
          TaqaCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                  child: const Icon(Icons.person,
                      color: AppColors.primary, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        '${profile.goal.labelAr} • ${targets.targetCalories} سعرة/يوم',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'الطول ${profile.heightCm.round()} سم • BMI ${bmi.toStringAsFixed(1)} (${NutritionCalculator.bmiCategoryAr(bmi)})',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openProfileEditor(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Weight Progress Card
          SectionHeader(
            title: 'تطور الوزن',
            actionLabel: '+ تسجيل وزن',
            onAction: () => _openLogWeightDialog(context),
          ),
          const SizedBox(height: 10),
          TaqaCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _WeightPill('الوزن الحالي',
                        '${profile.weightKg.toStringAsFixed(1)} كغ', AppColors.primary),
                    _WeightPill(
                        'الهدف',
                        '${profile.targetWeightKg.toStringAsFixed(1)} كغ',
                        AppColors.accentCyan),
                    _WeightPill(
                      'المتبقي',
                      '${weightDiff.abs().toStringAsFixed(1)} كغ',
                      AppColors.accentAmber,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WeightTrendChart(
                  entries: appState.weightEntries,
                  targetWeight: profile.targetWeightKg,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Weekly Calories Chart
          const SectionHeader(title: 'ملخص آخر 7 أيام (سعرات مستهلكة مقابل محروقة)'),
          const SizedBox(height: 10),
          TaqaCard(
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegendDot(color: AppColors.primary, label: 'سعرات الأكل'),
                    SizedBox(width: 18),
                    _LegendDot(
                        color: AppColors.accentAmber, label: 'سعرات الرياضة'),
                  ],
                ),
                const SizedBox(height: 14),
                WeeklyCalorieChart(
                  days: last7Days,
                  targetCalories: targets.targetCalories.toDouble(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Total Lifetime Stats
          const SectionHeader(title: 'إحصائياتك الإجمالية'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MetricBadge(
                  icon: Icons.fitness_center,
                  label: 'تمارين الحديد',
                  value: '${appState.workouts.length}',
                  color: AppColors.accentPurple,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricBadge(
                  icon: Icons.directions_run,
                  label: 'جلسات الجري',
                  value: '${appState.cardioSessions.length}',
                  color: AppColors.accentCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MetricBadge(
                  icon: Icons.restaurant,
                  label: 'وجبات مسجلة',
                  value: '${appState.allFoodLogs.length}',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricBadge(
                  icon: Icons.local_fire_department,
                  label: 'سلسلة الالتزام',
                  value: '${appState.activeStreakDays} يوم',
                  color: AppColors.accentAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Backup & Play Store Info
          const SectionHeader(title: 'البيانات والخصوصية'),
          const SizedBox(height: 10),
          TaqaCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.copy_all_outlined,
                      color: AppColors.primary),
                  title: const Text('تصدير نسخة احتياطية (JSON)'),
                  subtitle:
                      const Text('نسخ جميع وجباتك وتمارينك لحفظها في مكان آمن'),
                  onTap: () async {
                    final json = appState.exportBackupJson();
                    await Clipboard.setData(ClipboardData(text: json));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('تم نسخ النسخة الاحتياطية إلى الحافظة بنجاح'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore, color: AppColors.accentCyan),
                  title: const Text('استعادة نسخة احتياطية'),
                  subtitle: const Text('لصق بيانات JSON محفوظة مسبقاً'),
                  onTap: () => _openRestoreDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined,
                      color: AppColors.accentAmber),
                  title: const Text('سياسة الخصوصية'),
                  subtitle:
                      const Text('البيانات محفوظة محلياً على جهازك فقط (Offline)'),
                  onTap: () => _showPrivacyPolicy(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openLogWeightDialog(BuildContext context) {
    final ctrl = TextEditingController(
      text: appState.profile.weightKg.toStringAsFixed(1),
    );
    final noteCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('تسجيل الوزن اليوم'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'الوزن (كغ)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration:
                  const InputDecoration(labelText: 'ملاحظة (اختياري)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final w = double.tryParse(ctrl.text);
              if (w == null || w < 25 || w > 300) return;
              await appState.logWeight(
                w,
                note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('حفظ الوزن'),
          ),
        ],
      ),
    );
  }

  void _openProfileEditor(BuildContext context) {
    final p = appState.profile;
    final nameCtrl = TextEditingController(text: p.name);
    final targetWCtrl =
        TextEditingController(text: p.targetWeightKg.toStringAsFixed(1));
    final stepsCtrl = TextEditingController(text: '${p.dailyStepsGoal}');
    final waterCtrl = TextEditingController(text: '${p.dailyWaterMlGoal}');
    FitnessGoal goal = p.goal;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('تعديل الملف الشخصي'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<FitnessGoal>(
                  initialValue: goal,
                  dropdownColor: AppColors.surfaceElevated,
                  decoration: const InputDecoration(labelText: 'الهدف'),
                  items: FitnessGoal.values
                      .map((g) => DropdownMenuItem(
                            value: g,
                            child: Text(g.labelAr),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => goal = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: targetWCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'الوزن المستهدف (كغ)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stepsCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'هدف الخطوات اليومي'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: waterCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'هدف الماء اليومي (مل)'),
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
                await appState.updateProfile(
                  p.copyWith(
                    name: nameCtrl.text.trim().isEmpty
                        ? p.name
                        : nameCtrl.text.trim(),
                    goal: goal,
                    targetWeightKg:
                        double.tryParse(targetWCtrl.text) ?? p.targetWeightKg,
                    dailyStepsGoal:
                        int.tryParse(stepsCtrl.text) ?? p.dailyStepsGoal,
                    dailyWaterMlGoal:
                        int.tryParse(waterCtrl.text) ?? p.dailyWaterMlGoal,
                    clearCustomTargets: true,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('حفظ التغييرات'),
            ),
          ],
        ),
      ),
    );
  }

  void _openRestoreDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('استعادة نسخة احتياطية'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'الصق نص JSON للنسخة الاحتياطية هنا...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await appState.importBackupJson(ctrl.text.trim());
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تمت استعادة البيانات بنجاح!'),
                    ),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تعذر قراءة الملف — تأكد من صحة نص JSON'),
                    ),
                  );
                }
              }
            },
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('سياسة الخصوصية — طاقة فت'),
        content: const SingleChildScrollView(
          child: Text(
            'يحترم تطبيق طاقة فت (TaqaFit) خصوصيتك بالكامل:\n\n'
            '1. جميع بياناتك الصحية (الوزن، الطول، الوجبات، التمارين، والخطوات) تُحفظ محلياً فقط داخل قاعدة بيانات جهازك ولا يتم إرسالها إلى أي خادم خارجي.\n\n'
            '2. لا يجمع التطبيق أي بيانات شخصية أو موقع جغرافي ولا يشاركها مع أطراف ثالثة.\n\n'
            '3. يمكنك في أي وقت تصدير نسخة احتياطية من بياناتك أو حذفها بالكامل عن طريق مسح بيانات التطبيق.\n\n'
            '4. الحسابات الغذائية والرياضية مبنية على معادلات علمية قياسية (Mifflin-St Jeor و MET) لأغراض اللياقة العامة ولا تُغني عن استشارة الطبيب المختص.',
            style: TextStyle(height: 1.6, fontSize: 13),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}

class _WeightPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _WeightPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w900, color: color),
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

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
