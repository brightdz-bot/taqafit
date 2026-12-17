import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CalorieRingWidget extends StatelessWidget {
  final double eaten;
  final double burned;
  final double target;

  const CalorieRingWidget({
    super.key,
    required this.eaten,
    required this.burned,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTarget = target + burned;
    final remaining = effectiveTarget - eaten;
    final progress = effectiveTarget > 0
        ? (eaten / effectiveTarget).clamp(0.0, 1.0)
        : 0.0;
    final isOver = remaining < 0;

    return SizedBox(
      width: 196,
      height: 196,
      child: CustomPaint(
        painter: _CalorieRingPainter(
          progress: progress,
          isOver: isOver,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isOver ? 'تجاوزت الهدف' : 'السعرات المتبقية',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                remaining.abs().round().toString(),
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: isOver ? AppColors.accentRose : AppColors.textPrimary,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'سعرة حرارية',
                style: TextStyle(
                  fontSize: 12,
                  color: isOver ? AppColors.accentRose : AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  final double progress;
  final bool isOver;

  _CalorieRingPainter({
    required this.progress,
    required this.isOver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 14;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = AppColors.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * pi * progress;
    const startAngle = -pi / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final colors = isOver
        ? [AppColors.accentAmber, AppColors.accentRose]
        : [AppColors.primary, AppColors.accentCyan, AppColors.accentAmber];

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        colors: colors,
        transform: const GradientRotation(-pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isOver != isOver;
  }
}

class MacroBarWidget extends StatelessWidget {
  final String label;
  final double currentG;
  final int targetG;
  final Color color;

  const MacroBarWidget({
    super.key,
    required this.label,
    required this.currentG,
    required this.targetG,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = targetG > 0 ? (currentG / targetG).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${currentG.round()} / $targetG غ',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
