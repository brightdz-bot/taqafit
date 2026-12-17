import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../models/cardio_models.dart';
import '../theme/app_theme.dart';

class DayCalorieStat {
  final String label;
  final double eaten;
  final double burned;

  const DayCalorieStat({
    required this.label,
    required this.eaten,
    required this.burned,
  });
}

class WeeklyCalorieChart extends StatelessWidget {
  final List<DayCalorieStat> days;
  final double targetCalories;

  const WeeklyCalorieChart({
    super.key,
    required this.days,
    required this.targetCalories,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = max(
      targetCalories * 1.15,
      days.fold<double>(
        500,
        (best, d) => max(best, max(d.eaten, d.burned)),
      ),
    );

    return SizedBox(
      height: 190,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _WeeklyBarChartPainter(
                days: days,
                target: targetCalories,
                maxValue: maxValue,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days
                .map(
                  (d) => Text(
                    d.label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarChartPainter extends CustomPainter {
  final List<DayCalorieStat> days;
  final double target;
  final double maxValue;

  _WeeklyBarChartPainter({
    required this.days,
    required this.target,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || maxValue <= 0) return;

    // Target dashed horizontal guide line
    final targetY = size.height * (1 - (target / maxValue).clamp(0.0, 1.0));
    final dashPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, targetY),
        Offset(min(x + dashWidth, size.width), targetY),
        dashPaint,
      );
      x += dashWidth + dashSpace;
    }

    final slotWidth = size.width / days.length;
    final barWidth = min(14.0, slotWidth * 0.26);

    final eatenPaint = Paint()..color = AppColors.primary;
    final burnedPaint = Paint()..color = AppColors.accentAmber;
    final bgBarPaint = Paint()..color = AppColors.surfaceElevated;

    for (int i = 0; i < days.length; i++) {
      final d = days[i];
      final centerX = slotWidth * i + slotWidth / 2;

      // Subtle track behind eaten bar
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth - 2,
          4,
          barWidth,
          size.height - 4,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(trackRect, bgBarPaint);

      final eatenHeight = (d.eaten / maxValue).clamp(0.0, 1.0) * (size.height - 6);
      if (eatenHeight > 2) {
        final eatenRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            centerX - barWidth - 2,
            size.height - eatenHeight,
            barWidth,
            eatenHeight,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(eatenRect, eatenPaint);
      }

      final burnedHeight =
          (d.burned / maxValue).clamp(0.0, 1.0) * (size.height - 6);
      if (burnedHeight > 2) {
        final burnedRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            centerX + 2,
            size.height - burnedHeight,
            barWidth,
            burnedHeight,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(burnedRect, burnedPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarChartPainter oldDelegate) => true;
}

class WeightTrendChart extends StatelessWidget {
  final List<WeightEntry> entries;
  final double targetWeight;

  const WeightTrendChart({
    super.key,
    required this.entries,
    required this.targetWeight,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox(
        height: 140,
        child: Center(
          child: Text(
            'سجّل وزنك لمتابعة المنحنى البياني',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final display = entries.length > 10
        ? entries.sublist(entries.length - 10)
        : entries;

    return SizedBox(
      height: 170,
      child: CustomPaint(
        size: Size.infinite,
        painter: _WeightLineChartPainter(
          entries: display,
          targetWeight: targetWeight,
        ),
      ),
    );
  }
}

class _WeightLineChartPainter extends CustomPainter {
  final List<WeightEntry> entries;
  final double targetWeight;

  _WeightLineChartPainter({
    required this.entries,
    required this.targetWeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final weights = [...entries.map((e) => e.weightKg), targetWeight];
    final minW = weights.reduce(min) - 2.0;
    final maxW = weights.reduce(max) + 2.0;
    final span = max(1.0, maxW - minW);

    double yForWeight(double w) =>
        16 + (1 - ((w - minW) / span)) * (size.height - 36);

    // Target weight dashed line
    final targetY = yForWeight(targetWeight);
    final targetPaint = Paint()
      ..color = AppColors.accentCyan.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, targetY),
        Offset(min(x + 6, size.width), targetY),
        targetPaint,
      );
    }

    final points = <Offset>[];
    final stepX = entries.length > 1
        ? (size.width - 28) / (entries.length - 1)
        : 0.0;
    for (int i = 0; i < entries.length; i++) {
      final x = entries.length == 1 ? size.width / 2 : 14 + i * stepX;
      points.add(Offset(x, yForWeight(entries[i].weightKg)));
    }

    if (points.length > 1) {
      final fillPath = Path()..moveTo(points.first.dx, size.height - 14);
      for (final pt in points) {
        fillPath.lineTo(pt.dx, pt.dy);
      }
      fillPath.lineTo(points.last.dx, size.height - 14);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.30),
            AppColors.primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }
      final linePaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    }

    final dotFill = Paint()..color = AppColors.primary;
    final dotBorder = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      canvas.drawCircle(pt, 5, dotFill);
      canvas.drawCircle(pt, 5, dotBorder);

      if (i == 0 || i == points.length - 1 || entries.length <= 5) {
        final tp = TextPainter(
          text: TextSpan(
            text: entries[i].weightKg.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pt.dx - tp.width / 2, pt.dy - 18));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLineChartPainter oldDelegate) => true;
}
