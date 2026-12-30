import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';

/// Smooth animated linear progress bar.
class FanoosLinearProgress extends StatelessWidget {
  const FanoosLinearProgress({
    super.key,
    required this.progress,
    this.height = 14,
    this.fillColor = FanoosColors.primary,
    this.trackColor = FanoosColors.surfaceAlt,
  });

  final double progress;
  final double height;
  final Color fillColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: FanoosRadii.chipBorderRadius,
          ),
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            width: constraints.maxWidth * clamped,
            height: height,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: FanoosRadii.chipBorderRadius,
            ),
          ),
        );
      },
    );
  }
}

/// Circular ring progress indicator with center label or custom widget.
class FanoosRingProgress extends StatelessWidget {
  const FanoosRingProgress({
    super.key,
    required this.progress,
    this.size = 84,
    this.strokeWidth = 9,
    this.fillColor = FanoosColors.primary,
    this.trackColor = FanoosColors.surfaceAlt,
    this.center,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Color fillColor;
  final Color trackColor;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: clamped),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: value,
              strokeWidth: strokeWidth,
              fillColor: fillColor,
              trackColor: trackColor,
            ),
            child: Center(
              child: center ??
                  Text(
                    '${(value * 100).round()}%',
                    style: FanoosTypography.numeric(
                      fontSize: size * 0.22,
                      color: FanoosColors.text,
                    ),
                  ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.fillColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color fillColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = fillColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// 1-3 star rating display with optional interactive tap.
class FanoosStarRating extends StatelessWidget {
  const FanoosStarRating({
    super.key,
    required this.stars,
    this.maxStars = 3,
    this.size = 26,
    this.onChanged,
  });

  final int stars;
  final int maxStars;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (index) {
        final filled = index < stars;
        final starIcon = AnimatedScale(
          scale: filled ? 1.0 : 0.9,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          child: Icon(
            Icons.star_rounded,
            size: size,
            color: filled ? FanoosColors.accent : FanoosColors.disabledBg,
          ),
        );
        if (onChanged == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: starIcon,
          );
        }
        return InkWell(
          onTap: () => onChanged!(index + 1),
          borderRadius: FanoosRadii.chipBorderRadius,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: starIcon,
          ),
        );
      }),
    );
  }
}

/// XP Chip pill showing points earned.
class FanoosXpChip extends StatelessWidget {
  const FanoosXpChip({
    super.key,
    required this.xp,
    this.compact = false,
  });

  final int xp;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: FanoosColors.accentLight,
        borderRadius: FanoosRadii.chipBorderRadius,
        border: Border.all(
          color: FanoosColors.accent.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: compact ? 16 : 20,
            color: FanoosColors.accentDark,
          ),
          const SizedBox(width: 6),
          Text(
            '$xp XP',
            style: FanoosTypography.numeric(
              fontSize: compact ? 13 : 16,
              color: FanoosColors.accentDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Streak Chip pill with flat-vector flame icon and day count.
class FanoosStreakChip extends StatelessWidget {
  const FanoosStreakChip({
    super.key,
    required this.days,
    required this.isArabic,
    this.compact = false,
  });

  final int days;
  final bool isArabic;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: FanoosColors.arabicGarden.lighter,
        borderRadius: FanoosRadii.chipBorderRadius,
        border: Border.all(
          color: FanoosColors.arabicGarden.main.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.string(
            _flameSvg,
            width: compact ? 16 : 20,
            height: compact ? 16 : 20,
          ),
          const SizedBox(width: 6),
          Text(
            isArabic ? '$days أيام' : '${days}d',
            style: FanoosTypography.numeric(
              fontSize: compact ? 13 : 15,
              color: FanoosColors.arabicGarden.darker,
            ),
          ),
        ],
      ),
    );
  }

  static const String _flameSvg = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2 C15 6, 19 9, 19 14 C19 18.5, 15.8 22, 12 22 C8.2 22, 5 18.5, 5 14 C5 10.5, 7 8, 9 6 C9 8, 10.2 9, 11 9 C10.5 6.5, 11 4, 12 2 Z" fill="#FF8A65"/>
  <path d="M12 10 C14 12, 15.5 13.5, 15.5 16 C15.5 18.2, 14 20, 12 20 C10 20, 8.5 18.2, 8.5 16 C8.5 14, 10 12, 12 10 Z" fill="#FFB84D"/>
</svg>
''';
}

enum LessonNodeState {
  locked,
  available,
  current,
  completed,
}

/// Lesson path node supporting locked, available, current, and completed states.
class FanoosLessonNode extends StatefulWidget {
  const FanoosLessonNode({
    super.key,
    required this.title,
    required this.state,
    required this.world,
    required this.isArabic,
    this.stars = 0,
    this.lessonNumber = 1,
    this.onTap,
  });

  final String title;
  final LessonNodeState state;
  final FanoosWorldPalette world;
  final bool isArabic;
  final int stars;
  final int lessonNumber;
  final VoidCallback? onTap;

  @override
  State<FanoosLessonNode> createState() => _FanoosLessonNodeState();
}

class _FanoosLessonNodeState extends State<FanoosLessonNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.state == LessonNodeState.locked;
    final isCurrent = widget.state == LessonNodeState.current;
    final isCompleted = widget.state == LessonNodeState.completed;

    final fillColor = switch (widget.state) {
      LessonNodeState.locked => FanoosColors.disabledBg,
      LessonNodeState.available => widget.world.main,
      LessonNodeState.current => widget.world.main,
      LessonNodeState.completed => FanoosColors.success,
    };

    final darkColor = switch (widget.state) {
      LessonNodeState.locked => FanoosColors.disabledDark,
      LessonNodeState.available => widget.world.darker,
      LessonNodeState.current => widget.world.darker,
      LessonNodeState.completed => FanoosColors.successDark,
    };

    final icon = switch (widget.state) {
      LessonNodeState.locked => Icons.lock_rounded,
      LessonNodeState.available => Icons.play_arrow_rounded,
      LessonNodeState.current => Icons.auto_awesome_rounded,
      LessonNodeState.completed => Icons.check_rounded,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCurrent)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: FanoosColors.accent,
              borderRadius: FanoosRadii.chipBorderRadius,
            ),
            child: Text(
              widget.isArabic ? 'ابدأ هنا!' : 'Start!',
              style: FanoosTypography.caption(
                isArabic: widget.isArabic,
                size: 12,
                color: FanoosColors.text,
                weight: FontWeight.w800,
              ),
            ),
          ),
        GestureDetector(
          onTapDown: isLocked ? null : (_) => setState(() => _pressed = true),
          onTapUp: isLocked
              ? null
              : (_) {
                  setState(() => _pressed = false);
                  widget.onTap?.call();
                },
          onTapCancel: isLocked ? null : () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
            width: isCurrent ? 84 : 72,
            height: isCurrent ? 84 : 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fillColor,
              border: isCurrent
                  ? Border.all(color: Colors.white, width: 4)
                  : null,
              boxShadow: FanoosShadows.chunky3D(
                darkColor,
                pressed: _pressed && !isLocked,
              ),
            ),
            child: Icon(
              icon,
              size: isCurrent ? 38 : 32,
              color: isLocked ? FanoosColors.mutedText : Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (isCompleted)
          FanoosStarRating(stars: widget.stars, size: 18),
        const SizedBox(height: 2),
        SizedBox(
          width: 112,
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FanoosTypography.caption(
              isArabic: widget.isArabic,
              size: 13,
              weight: FontWeight.w800,
              color: isLocked ? FanoosColors.mutedText : FanoosColors.text,
            ),
          ),
        ),
      ],
    );
  }
}

