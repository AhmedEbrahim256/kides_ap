import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';

/// Flat-vector layered background with soft hills, rounded clouds, and stars.
/// Zero outlines, purely derived from Fanoos palette colors.
class FanoosScenicBackground extends StatelessWidget {
  const FanoosScenicBackground({
    super.key,
    required this.child,
    this.accentColor = FanoosColors.primary,
    this.showHills = true,
    this.showStars = true,
  });

  final Widget child;
  final Color accentColor;
  final bool showHills;
  final bool showStars;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: FanoosColors.background),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ScenicPainter(
                accentColor: accentColor,
                showHills: showHills,
                showStars: showStars,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _ScenicPainter extends CustomPainter {
  const _ScenicPainter({
    required this.accentColor,
    required this.showHills,
    required this.showStars,
  });

  final Color accentColor;
  final bool showHills;
  final bool showStars;

  @override
  void paint(Canvas canvas, Size size) {
    final softTint = Color.lerp(accentColor, FanoosColors.background, 0.85)!;
    final midTint = Color.lerp(accentColor, FanoosColors.background, 0.72)!;

    // Soft floating clouds
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    _drawCloud(canvas, Offset(size.width * 0.18, size.height * 0.13), 42, cloudPaint);
    _drawCloud(canvas, Offset(size.width * 0.82, size.height * 0.21), 50, cloudPaint);

    if (showStars) {
      final starPaint = Paint()
        ..color = FanoosColors.accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill;
      _drawStar(canvas, Offset(size.width * 0.12, size.height * 0.24), 7, starPaint);
      _drawStar(canvas, Offset(size.width * 0.88, size.height * 0.1), 9, starPaint);
      _drawStar(canvas, Offset(size.width * 0.66, size.height * 0.16), 5, starPaint);

      final dotPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.width * 0.34, size.height * 0.08), 5, dotPaint);
      canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.34), 4, dotPaint);
    }

    if (showHills) {
      // Back hill
      final backHill = Path()
        ..moveTo(0, size.height * 0.82)
        ..quadraticBezierTo(
          size.width * 0.32,
          size.height * 0.72,
          size.width * 0.65,
          size.height * 0.81,
        )
        ..quadraticBezierTo(
          size.width * 0.85,
          size.height * 0.86,
          size.width,
          size.height * 0.79,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(backHill, Paint()..color = softTint);

      // Front hill
      final frontHill = Path()
        ..moveTo(0, size.height * 0.9)
        ..quadraticBezierTo(
          size.width * 0.25,
          size.height * 0.86,
          size.width * 0.55,
          size.height * 0.91,
        )
        ..quadraticBezierTo(
          size.width * 0.82,
          size.height * 0.95,
          size.width,
          size.height * 0.87,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(frontHill, Paint()..color = midTint.withValues(alpha: 0.65));
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double width, Paint paint) {
    final h = width * 0.42;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: width, height: h),
        Radius.circular(h / 2),
      ),
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx - width * 0.16, center.dy - h * 0.35),
      h * 0.52,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + width * 0.12, center.dy - h * 0.28),
      h * 0.42,
      paint,
    );
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r * 0.32, center.dy - r * 0.32)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx + r * 0.32, center.dy + r * 0.32)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r * 0.32, center.dy + r * 0.32)
      ..lineTo(center.dx - r, center.dy)
      ..lineTo(center.dx - r * 0.32, center.dy - r * 0.32)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScenicPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.showHills != showHills ||
        oldDelegate.showStars != showStars;
  }
}

