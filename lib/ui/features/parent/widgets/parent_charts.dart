import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';

/// Clean Recharts-style Bar Chart for weekly learning time (minutes per day).
class ParentWeeklyBarChart extends StatelessWidget {
  const ParentWeeklyBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.barColor = FanoosColors.primary,
    this.height = 176,
    this.unit = 'm',
  });

  final List<double> values;
  final List<String> labels;
  final Color barColor;
  final double height;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final maxVal = values.fold<double>(10, (m, v) => v > m ? v : m);

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Horizontal dashed/subtle gridlines
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _GridLinesPainter(),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(values.length, (i) {
                        final ratio = (values[i] / maxVal).clamp(0.08, 1.0);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${values[i].round()}$unit',
                                  style: FanoosTypography.numeric(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: FanoosColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOut,
                                  height: (constraints.maxHeight - 26) * ratio,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        barColor,
                                        barColor.withValues(alpha: 0.72),
                                      ],
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                      bottom: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: labels.map((label) {
              return Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: FanoosTypography.caption(
                    isArabic: true,
                    size: 11,
                    color: FanoosColors.mutedText,
                    weight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _GridLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FanoosColors.border.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.25 + i * 0.3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Clean Recharts-style smooth Line + Area Chart for child progress trends.
class ParentProgressLineChart extends StatelessWidget {
  const ParentProgressLineChart({
    super.key,
    required this.points,
    required this.labels,
    this.lineColor = FanoosColors.primary,
    this.height = 170,
  });

  final List<double> points; // 0.0 .. 1.0
  final List<String> labels;
  final Color lineColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: CustomPaint(
                size: Size.infinite,
                painter: _LineChartPainter(
                  points: points,
                  lineColor: lineColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: labels.map((l) {
              return Expanded(
                child: Text(
                  l,
                  textAlign: TextAlign.center,
                  style: FanoosTypography.caption(
                    isArabic: true,
                    size: 11,
                    color: FanoosColors.mutedText,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.points,
    required this.lineColor,
  });

  final List<double> points;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    // Gridlines
    final gridPaint = Paint()
      ..color = FanoosColors.border.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final y = size.height * (i / 2.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final coords = List.generate(points.length, (i) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height * (1 - points[i].clamp(0.05, 0.98));
      return Offset(x, y);
    });

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (int i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.25),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    for (final pt in coords) {
      canvas.drawCircle(pt, 5.5, Paint()..color = FanoosColors.surface);
      canvas.drawCircle(
        pt,
        4,
        Paint()..color = lineColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

/// 5-axis Radar Chart for Subject Performance across the 5 Fanoos worlds.
class ParentSubjectRadarChart extends StatelessWidget {
  const ParentSubjectRadarChart({
    super.key,
    required this.scores,
    required this.labels,
    this.size = 210,
  });

  final List<double> scores; // 5 values 0.0..1.0
  final List<String> labels;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RadarPainter(scores: scores),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: List.generate(labels.length, (i) {
            final world = FanoosColors.worlds[i % FanoosColors.worlds.length];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: world.lighter,
                borderRadius: FanoosRadii.chipBorderRadius,
              ),
              child: Text(
                '${labels[i]} ${(scores[i] * 100).round()}%',
                style: FanoosTypography.caption(
                  isArabic: true,
                  size: 11,
                  color: world.darker,
                  weight: FontWeight.w800,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({required this.scores});

  final List<double> scores;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = (math.min(size.width, size.height) / 2) - 16;
    const count = 5;

    final gridPaint = Paint()
      ..color = FanoosColors.border
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Concentric pentagons
    for (int ring = 1; ring <= 3; ring++) {
      final r = maxR * (ring / 3.0);
      final path = Path();
      for (int i = 0; i < count; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / count);
        final pt = Offset(
          center.dx + r * math.cos(angle),
          center.dy + r * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Axes
    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / count);
      final pt = Offset(
        center.dx + maxR * math.cos(angle),
        center.dy + maxR * math.sin(angle),
      );
      canvas.drawLine(center, pt, gridPaint);
    }

    // Data polygon
    final dataPath = Path();
    for (int i = 0; i < count; i++) {
      final val = (i < scores.length ? scores[i] : 0.6).clamp(0.15, 1.0);
      final r = maxR * val;
      final angle = -math.pi / 2 + (2 * math.pi * i / count);
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()..color = FanoosColors.primary.withValues(alpha: 0.24),
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = FanoosColors.primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.scores != scores;
}
