import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../models/cardio_models.dart';
import '../services/nutrition_calculator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CardioScreen extends StatefulWidget {
  final AppState appState;

  const CardioScreen({super.key, required this.appState});

  @override
  State<CardioScreen> createState() => _CardioScreenState();
}

class _CardioScreenState extends State<CardioScreen> {
  CardioType _selectedType = CardioType.running;
  Timer? _timer;
  bool _isRunning = false;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _estimatedDistanceKm {
    if (_selectedType.typicalSpeedKmh <= 0) return 0;
    return (_elapsedSeconds / 3600.0) * _selectedType.typicalSpeedKmh;
  }

  int get _estimatedSteps {
    if (_selectedType == CardioType.jumpRope) {
      return ((_elapsedSeconds / 60.0) * _selectedType.stepsPerKmOrMin).round();
    }
    return (_estimatedDistanceKm * _selectedType.stepsPerKmOrMin).round();
  }

  double get _estimatedCalories => NutritionCalculator.estimateCardioCalories(
        type: _selectedType,
        weightKg: widget.appState.profile.weightKg,
        durationSeconds: _elapsedSeconds,
        distanceKm: _estimatedDistanceKm,
      );

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds++);
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _elapsedSeconds = 0;
    });
  }

  Future<void> _confirmAndSaveLiveSession() async {
    _timer?.cancel();
    setState(() => _isRunning = false);

    final durationSec = _elapsedSeconds < 60 ? 60 : _elapsedSeconds;
    final distCtrl = TextEditingController(
      text: _estimatedDistanceKm.toStringAsFixed(2),
    );
    final stepsCtrl = TextEditingController(text: '$_estimatedSteps');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('حفظ جلسة ${_selectedType.labelAr}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'المدة المسجلة: ${_formatDuration(durationSec)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.accentCyan,
              ),
            ),
            const SizedBox(height: 12),
            if (_selectedType != CardioType.jumpRope)
              TextField(
                controller: distCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المسافة (كم) — يمكنك تعديلها بدقة',
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: stepsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _selectedType == CardioType.jumpRope
                    ? 'عدد القفزات'
                    : 'عدد الخطوات',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حفظ الجلسة'),
          ),
        ],
      ),
    );

    if (saved != true) return;

    final distance = double.tryParse(distCtrl.text) ?? _estimatedDistanceKm;
    final steps = int.tryParse(stepsCtrl.text) ?? _estimatedSteps;
    final calories = NutritionCalculator.estimateCardioCalories(
      type: _selectedType,
      weightKg: widget.appState.profile.weightKg,
      durationSeconds: durationSec,
      distanceKm: distance,
    );

    final session = CardioSession(
      id: 'cd_${DateTime.now().microsecondsSinceEpoch}',
      dateKey: widget.appState.selectedDateKey,
      type: _selectedType,
      durationSeconds: durationSec,
      distanceKm: distance,
      steps: steps,
      caloriesBurned: calories,
      completedAt: DateTime.now(),
    );

    await widget.appState.addCardioSession(session);
    _resetTimer();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ممتاز! تم تسجيل ${_selectedType.labelAr} وحرق ${calories.round()} سعرة حرارية',
        ),
      ),
    );
  }

  void _openManualCardioDialog() {
    CardioType type = _selectedType;
    final minsCtrl = TextEditingController(text: '30');
    final distCtrl = TextEditingController(text: '4.5');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final mins = (double.tryParse(minsCtrl.text) ?? 0).clamp(1, 600);
          final dist = double.tryParse(distCtrl.text) ?? 0;
          final previewKcal = NutritionCalculator.estimateCardioCalories(
            type: type,
            weightKg: widget.appState.profile.weightKg,
            durationSeconds: (mins * 60).round(),
            distanceKm: dist,
          );

          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('تسجيل جري أو مشي يدوياً'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<CardioType>(
                    initialValue: type,
                    dropdownColor: AppColors.surfaceElevated,
                    decoration: const InputDecoration(labelText: 'نوع النشاط'),
                    items: CardioType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.labelAr),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => type = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: minsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'المدة (بالدقائق)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (type != CardioType.jumpRope)
                    TextField(
                      controller: distCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'المسافة (كم)',
                      ),
                    ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'الحرق التقديري: ${previewKcal.round()} سعرة حرارية',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.w800,
                      ),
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
                  final secs = ((double.tryParse(minsCtrl.text) ?? 0) * 60)
                      .round()
                      .clamp(60, 36000);
                  final km = double.tryParse(distCtrl.text) ?? 0;
                  final steps = type == CardioType.jumpRope
                      ? ((secs / 60.0) * type.stepsPerKmOrMin).round()
                      : (km * type.stepsPerKmOrMin).round();
                  final kcal = NutritionCalculator.estimateCardioCalories(
                    type: type,
                    weightKg: widget.appState.profile.weightKg,
                    durationSeconds: secs,
                    distanceKm: km,
                  );

                  await widget.appState.addCardioSession(
                    CardioSession(
                      id: 'cd_${DateTime.now().microsecondsSinceEpoch}',
                      dateKey: widget.appState.selectedDateKey,
                      type: type,
                      durationSeconds: secs,
                      distanceKm: km,
                      steps: steps,
                      caloriesBurned: kcal,
                      completedAt: DateTime.now(),
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sessions = widget.appState.cardioSessions;
    final todaySteps =
        widget.appState.totalStepsForDate(widget.appState.selectedDateKey);
    final stepsGoal = widget.appState.profile.dailyStepsGoal;
    final stepsDist = NutritionCalculator.distanceKmFromSteps(
      steps: todaySteps,
      heightCm: widget.appState.profile.heightCm,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('الجري والمشي والكارديو'),
        actions: [
          TextButton.icon(
            onPressed: _openManualCardioDialog,
            icon: const Icon(Icons.edit_note, size: 20),
            label: const Text('تسجيل يدوي'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Mode Selector Chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: CardioType.values.map((t) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    selected: _selectedType == t,
                    label: Text(t.labelAr),
                    onSelected: _isRunning
                        ? null
                        : (_) => setState(() => _selectedType = t),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Live Stopwatch Card
          TaqaCard(
            color: AppColors.accentCyan.withValues(alpha: 0.08),
            borderColor: AppColors.accentCyan.withValues(alpha: 0.4),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  _selectedType.labelAr,
                  style: const TextStyle(
                    color: AppColors.accentCyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(_elapsedSeconds),
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TelemetryItem(
                      'المسافة التقديرية',
                      '${_estimatedDistanceKm.toStringAsFixed(2)} كم',
                      AppColors.accentCyan,
                    ),
                    _TelemetryItem(
                      'السعرات المحروقة',
                      '${_estimatedCalories.round()} سعرة',
                      AppColors.accentAmber,
                    ),
                    _TelemetryItem(
                      _selectedType == CardioType.jumpRope ? 'القفزات' : 'الخطوات',
                      '$_estimatedSteps',
                      AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (_elapsedSeconds > 0 && !_isRunning) ...[
                      OutlinedButton(
                        onPressed: _resetTimer,
                        child: const Icon(Icons.refresh),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isRunning
                              ? AppColors.accentAmber
                              : AppColors.accentCyan,
                          foregroundColor: const Color(0xFF041A21),
                        ),
                        onPressed: _toggleTimer,
                        icon: Icon(
                            _isRunning ? Icons.pause : Icons.play_arrow_rounded),
                        label: Text(
                          _isRunning
                              ? 'إيقاف مؤقت'
                              : (_elapsedSeconds > 0 ? 'استئناف' : 'ابدأ الآن'),
                        ),
                      ),
                    ),
                    if (_elapsedSeconds > 0) ...[
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _confirmAndSaveLiveSession,
                        icon: const Icon(Icons.check),
                        label: const Text('حفظ'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Daily Steps Card
          TaqaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.directions_walk,
                            color: AppColors.accentAmber),
                        SizedBox(width: 8),
                        Text(
                          'عداد خطوات اليوم',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      '${stepsDist.toStringAsFixed(2)} كم',
                      style: const TextStyle(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$todaySteps',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        '/ $stepsGoal خطوة',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (todaySteps / stepsGoal).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceElevated,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.accentAmber),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => widget.appState.addDailySteps(500),
                        child: const Text('+500 خطوة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => widget.appState.addDailySteps(2000),
                        child: const Text('+2000 خطوة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const SectionHeader(title: 'سجل جلسات الجري والمشي'),
          const SizedBox(height: 10),
          if (sessions.isEmpty)
            EmptyStateCard(
              icon: Icons.directions_run,
              title: 'لا توجد جلسات جري أو مشي بعد',
              subtitle:
                  'ابدأ المؤقت المباشر أعلاه أو استخدم التسجيل اليدوي لحساب سرعتك والسعرات المحروقة.',
              actionLabel: 'تسجيل جلسة يدوياً',
              onAction: _openManualCardioDialog,
            )
          else
            ...sessions.take(20).map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaqaCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accentCyan.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.directions_run,
                                color: AppColors.accentCyan),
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
                                      fontSize: 15),
                                ),
                                Text(
                                  '${c.dateKey} • ${_formatDuration(c.durationSeconds)} • ${c.distanceKm.toStringAsFixed(2)} كم',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  'الإيقاع: ${c.formattedPace} • ${c.steps} خطوة • -${c.caloriesBurned.round()} سعرة',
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
                            onPressed: () =>
                                widget.appState.deleteCardioSession(c.id),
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
}

class _TelemetryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _TelemetryItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w900, fontSize: 15, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
