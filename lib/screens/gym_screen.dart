import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../data/exercise_database.dart';
import '../models/workout_models.dart';
import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class GymScreen extends StatefulWidget {
  final AppState appState;

  const GymScreen({super.key, required this.appState});

  @override
  State<GymScreen> createState() => _GymScreenState();
}

class _GymScreenState extends State<GymScreen> {
  // Active workout state
  bool _inWorkout = false;
  String _workoutTitle = 'تمرين كمال أجسام';
  DateTime? _workoutStartedAt;
  final List<_EditableExercise> _activeExercises = [];

  // Live elapsed & rest timers
  Timer? _ticker;
  int _elapsedSeconds = 0;
  int _restRemainingSeconds = 0;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startWorkout({
    required String title,
    List<String> exerciseIds = const [],
  }) {
    _activeExercises.clear();
    for (final id in exerciseIds) {
      final tpl = ExerciseDatabase.findById(id);
      if (tpl != null) {
        _activeExercises.add(_EditableExercise(
          template: tpl,
          sets: [
            _EditableSet(weightKg: 20, reps: 12),
            _EditableSet(weightKg: 20, reps: 10),
            _EditableSet(weightKg: 20, reps: 10),
          ],
        ));
      }
    }
    setState(() {
      _inWorkout = true;
      _workoutTitle = title;
      _workoutStartedAt = DateTime.now();
      _elapsedSeconds = 0;
      _restRemainingSeconds = 0;
    });

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds =
            DateTime.now().difference(_workoutStartedAt ?? DateTime.now()).inSeconds;
        if (_restRemainingSeconds > 0) {
          _restRemainingSeconds--;
        }
      });
    });
  }

  void _startRestTimer(int seconds) {
    setState(() => _restRemainingSeconds = seconds);
  }

  int get _completedSetsCount => _activeExercises.fold(
        0,
        (sum, ex) => sum + ex.sets.where((s) => s.completed).length,
      );

  double get _totalActiveVolume => _activeExercises.fold(
        0.0,
        (sum, ex) => sum +
            ex.sets
                .where((s) => s.completed)
                .fold(0.0, (sSum, s) => sSum + (s.weightKg * s.reps)),
      );

  double get _estimatedActiveCalories {
    final mins = (_elapsedSeconds / 60).ceil().clamp(1, 240);
    return NutritionCalculator.estimateBodybuildingCalories(
      weightKg: widget.appState.profile.weightKg,
      durationMinutes: mins,
      completedSets: _completedSetsCount,
    );
  }

  Future<void> _finishWorkout() async {
    final logs = _activeExercises
        .map(
          (ex) => WorkoutExerciseLog(
            exerciseId: ex.template.id,
            exerciseNameAr: ex.template.nameAr,
            muscleGroup: ex.template.muscleGroup,
            sets: ex.sets
                .map((s) => WorkoutSet(
                      weightKg: s.weightKg,
                      reps: s.reps,
                      completed: s.completed,
                    ))
                .toList(),
          ),
        )
        .toList();

    final durationMins = (_elapsedSeconds / 60).ceil().clamp(5, 240);
    final burned = NutritionCalculator.estimateBodybuildingCalories(
      weightKg: widget.appState.profile.weightKg,
      durationMinutes: durationMins,
      completedSets: _completedSetsCount,
    );

    final session = WorkoutSession(
      id: 'wk_${DateTime.now().microsecondsSinceEpoch}',
      dateKey: widget.appState.selectedDateKey,
      titleAr: _workoutTitle,
      durationMinutes: durationMins,
      caloriesBurned: burned,
      exercises: logs,
      completedAt: DateTime.now(),
    );

    await widget.appState.addWorkout(session);
    _ticker?.cancel();
    setState(() {
      _inWorkout = false;
      _activeExercises.clear();
      _restRemainingSeconds = 0;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'عاش يا بطل! تم حفظ $_workoutTitle وحرق ${burned.round()} سعرة حرارية',
        ),
      ),
    );
  }

  void _cancelWorkout() {
    _ticker?.cancel();
    setState(() {
      _inWorkout = false;
      _activeExercises.clear();
      _restRemainingSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_inWorkout) {
      return _buildActiveWorkoutView();
    }
    return _buildGymHubView();
  }

  Widget _buildGymHubView() {
    final workouts = widget.appState.workouts;
    final prs = widget.appState.personalRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('كمال الأجسام والحديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Quick Start Banner
          TaqaCard(
            color: AppColors.accentPurple.withValues(alpha: 0.12),
            borderColor: AppColors.accentPurple.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.fitness_center,
                        color: AppColors.accentPurple, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'ابدأ جلسة حديد جديدة',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'سجّل الجولات والأوزان والتكرارات مع مؤقت راحة مدمج وحساب تلقائي للسعرات المحروقة.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () =>
                        _startWorkout(title: 'تمرين حديد حر'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('بدء تمرين حر (فارغ)'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionHeader(title: 'برامج جاهزة (ابدأ بضغطة واحدة)'),
          const SizedBox(height: 10),
          ...ExerciseDatabase.templates.map(
            (tpl) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaqaCard(
                onTap: () => _startWorkout(
                  title: tpl.nameAr,
                  exerciseIds: tpl.exerciseIds,
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.accentPurple.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.bolt,
                          color: AppColors.accentPurple, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tpl.nameAr,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${tpl.subtitleAr} • ${tpl.exerciseIds.length} تمارين',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.play_circle_fill,
                        color: AppColors.primary, size: 28),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (prs.isNotEmpty) ...[
            const SectionHeader(title: 'أرقامك القياسية (PRs)'),
            const SizedBox(height: 10),
            SizedBox(
              height: 82,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: prs.entries.map((entry) {
                  final ex = ExerciseDatabase.findById(entry.key);
                  return Container(
                    width: 165,
                    margin: const EdgeInsets.only(left: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.accentAmber.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          ex?.nameAr ?? entry.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.emoji_events,
                                color: AppColors.accentAmber, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              '${entry.value.toStringAsFixed(1)} كغ',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppColors.accentAmber,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
          ],

          const SectionHeader(title: 'سجل التمارين السابقة'),
          const SizedBox(height: 10),
          if (workouts.isEmpty)
            EmptyStateCard(
              icon: Icons.fitness_center,
              title: 'لا توجد تمارين مسجلة بعد',
              subtitle:
                  'اختر برنامج Push أو Pull أو Legs أعلاه لتسجيل أول تمرين كمال أجسام لك.',
              actionLabel: 'ابدأ يوم الدفع (Push)',
              onAction: () => _startWorkout(
                title: ExerciseDatabase.templates.first.nameAr,
                exerciseIds: ExerciseDatabase.templates.first.exerciseIds,
              ),
            )
          else
            ...workouts.take(15).map(
                  (w) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaqaCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.fitness_center,
                                color: AppColors.accentPurple),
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
                                      fontSize: 15),
                                ),
                                Text(
                                  '${w.dateKey} • ${w.durationMinutes} دقيقة • ${w.totalCompletedSets} جولة',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  'الحجم الكلي: ${w.totalVolume.round()} كغ • حرق ${w.caloriesBurned.round()} سعرة',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.accentAmber,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.textMuted),
                            onPressed: () => widget.appState.deleteWorkout(w.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildActiveWorkoutView() {
    final mins = _elapsedSeconds ~/ 60;
    final secs = _elapsedSeconds % 60;
    final formattedTime =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_workoutTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'إلغاء التمرين',
          onPressed: _cancelWorkout,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: ElevatedButton.icon(
              onPressed: _finishWorkout,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('إنهاء وحفظ'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Workout Telemetry Strip
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _LiveMetric('المدة', formattedTime, AppColors.primary),
                    _LiveMetric(
                        'الجولات', '$_completedSetsCount', AppColors.accentPurple),
                    _LiveMetric('الحجم', '${_totalActiveVolume.round()} كغ',
                        AppColors.accentCyan),
                    _LiveMetric(
                        'السعرات',
                        '~${_estimatedActiveCalories.round()}',
                        AppColors.accentAmber),
                  ],
                ),
                const Divider(height: 18),
                // Rest Timer Row
                Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 18, color: AppColors.accentAmber),
                    const SizedBox(width: 6),
                    Text(
                      _restRemainingSeconds > 0
                          ? 'راحة متبقية: $_restRemainingSeconds ث'
                          : 'مؤقت الراحة:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _restRemainingSeconds > 0
                            ? AppColors.accentAmber
                            : AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    ...[60, 90, 120].map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => _startRestTimer(s),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '$sث',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_restRemainingSeconds > 0)
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.only(right: 6),
                        icon: const Icon(Icons.stop_circle_outlined,
                            size: 18, color: AppColors.accentRose),
                        onPressed: () =>
                            setState(() => _restRemainingSeconds = 0),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Exercises List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                if (_activeExercises.isEmpty)
                  EmptyStateCard(
                    icon: Icons.add_circle_outline,
                    title: 'أضف أول تمرين في جلستك',
                    subtitle: 'اختر من مكتبة تمارين الصدر والظهر والأرجل والذراعين.',
                    actionLabel: '+ إضافة تمرين',
                    onAction: _openExercisePicker,
                  )
                else
                  ..._activeExercises.asMap().entries.map((entry) {
                    final exIndex = entry.key;
                    final ex = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaqaCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ex.template.nameAr,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        '${ex.template.muscleGroup.labelAr} • ${ex.template.equipmentAr}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 19, color: AppColors.textMuted),
                                  onPressed: () => setState(
                                      () => _activeExercises.removeAt(exIndex)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                SizedBox(
                                  width: 34,
                                  child: Text('جولة',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                ),
                                Expanded(
                                  child: Text('الوزن (كغ)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text('التكرارات',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                ),
                                SizedBox(width: 44),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ...ex.sets.asMap().entries.map((setEntry) {
                              final sIdx = setEntry.key;
                              final s = setEntry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 34,
                                      child: CircleAvatar(
                                        radius: 13,
                                        backgroundColor: s.completed
                                            ? AppColors.primary
                                            : AppColors.surfaceElevated,
                                        child: Text(
                                          '${sIdx + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: s.completed
                                                ? const Color(0xFF032217)
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: _StepperBox(
                                        valueText: s.weightKg.toStringAsFixed(
                                            s.weightKg % 1 == 0 ? 0 : 1),
                                        onMinus: () => setState(() {
                                          s.weightKg =
                                              (s.weightKg - 2.5).clamp(0, 400);
                                        }),
                                        onPlus: () => setState(() {
                                          s.weightKg =
                                              (s.weightKg + 2.5).clamp(0, 400);
                                        }),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _StepperBox(
                                        valueText: '${s.reps}',
                                        onMinus: () => setState(() {
                                          s.reps = (s.reps - 1).clamp(1, 100);
                                        }),
                                        onPlus: () => setState(() {
                                          s.reps = (s.reps + 1).clamp(1, 100);
                                        }),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      icon: Icon(
                                        s.completed
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: s.completed
                                            ? AppColors.primary
                                            : AppColors.textMuted,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          s.completed = !s.completed;
                                          if (s.completed) {
                                            _restRemainingSeconds = 90;
                                          }
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 4),
                            TextButton.icon(
                              onPressed: () {
                                final last = ex.sets.isNotEmpty
                                    ? ex.sets.last
                                    : _EditableSet(weightKg: 20, reps: 10);
                                setState(() {
                                  ex.sets.add(_EditableSet(
                                    weightKg: last.weightKg,
                                    reps: last.reps,
                                  ));
                                });
                              },
                              icon: const Icon(Icons.add, size: 17),
                              label: const Text('إضافة جولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _openExercisePicker,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة تمرين آخر للجلسة'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openExercisePicker() {
    MuscleGroup? filter;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final list = ExerciseDatabase.exercises
              .where((e) => filter == null || e.muscleGroup == filter)
              .toList();
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.78,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مكتبة التمارين',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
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
                            selected: filter == null,
                            onSelected: (_) =>
                                setSheetState(() => filter = null),
                          ),
                        ),
                        ...MuscleGroup.values.map(
                          (m) => Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              label: Text(m.labelAr),
                              selected: filter == m,
                              onSelected: (_) =>
                                  setSheetState(() => filter = m),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final ex = list[idx];
                        return TaqaCard(
                          onTap: () {
                            setState(() {
                              _activeExercises.add(_EditableExercise(
                                template: ex,
                                sets: [
                                  _EditableSet(weightKg: 20, reps: 12),
                                  _EditableSet(weightKg: 20, reps: 10),
                                  _EditableSet(weightKg: 20, reps: 10),
                                ],
                              ));
                            });
                            Navigator.of(ctx).pop();
                          },
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ex.nameAr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      '${ex.muscleGroup.labelAr} • ${ex.equipmentAr}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.add_circle,
                                  color: AppColors.primary),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditableExercise {
  final ExerciseTemplate template;
  final List<_EditableSet> sets;
  _EditableExercise({required this.template, required this.sets});
}

class _EditableSet {
  double weightKg;
  int reps;
  bool completed = false;
  _EditableSet({
    required this.weightKg,
    required this.reps,
  });
}

class _LiveMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _LiveMetric(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w900, fontSize: 15, color: color)),
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _StepperBox extends StatelessWidget {
  final String valueText;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _StepperBox({
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: onMinus,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Icon(Icons.remove, size: 15),
            ),
          ),
          Text(
            valueText,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          InkWell(
            onTap: onPlus,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Icon(Icons.add, size: 15),
            ),
          ),
        ],
      ),
    );
  }
}
