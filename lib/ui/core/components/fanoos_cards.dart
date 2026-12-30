import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';
import 'fanoos_indicators.dart';

/// Base surface card with 28px radius and soft colored shadow.
class FanoosCard extends StatelessWidget {
  const FanoosCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = FanoosColors.surface,
    this.shadows,
    this.onTap,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: FanoosRadii.cardBorderRadius,
        boxShadow: shadows ?? FanoosShadows.card,
        border: border,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: FanoosRadii.cardBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: FanoosRadii.cardBorderRadius,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
    return box;
  }
}

/// Curriculum World Card (Math Kingdom, Science Planet, Arabic Garden, etc.).
class FanoosWorldCard extends StatelessWidget {
  const FanoosWorldCard({
    super.key,
    required this.world,
    required this.isArabic,
    required this.progress,
    required this.completedLessons,
    required this.totalLessons,
    required this.icon,
    this.onTap,
  });

  final FanoosWorldPalette world;
  final bool isArabic;
  final double progress;
  final int completedLessons;
  final int totalLessons;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = isArabic ? world.nameAr : world.nameEn;
    final subtitle = isArabic
        ? '$completedLessons من $totalLessons دروس'
        : '$completedLessons of $totalLessons lessons';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            world.main,
            world.darker,
          ],
        ),
        borderRadius: FanoosRadii.cardBorderRadius,
        boxShadow: FanoosShadows.worldCard(world.main),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: FanoosRadii.cardBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: FanoosRadii.cardBorderRadius,
          child: Stack(
            children: [
              // Decorative soft vector circles
              Positioned(
                top: -24,
                left: -20,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                right: 28,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.24),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(icon, color: Colors.white, size: 30),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: FanoosRadii.chipBorderRadius,
                          ),
                          child: Text(
                            '${(progress * 100).round()}%',
                            style: FanoosTypography.numeric(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: FanoosTypography.childHeading(
                        isArabic: isArabic,
                        size: 28,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: FanoosTypography.childBody(
                        isArabic: isArabic,
                        size: 20,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FanoosLinearProgress(
                      progress: progress,
                      height: 12,
                      fillColor: FanoosColors.accent,
                      trackColor: Colors.white.withValues(alpha: 0.28),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lesson Card for child lesson lists and upcoming activities.
class FanoosLessonCard extends StatelessWidget {
  const FanoosLessonCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.world,
    required this.isArabic,
    this.stars = 0,
    this.isLocked = false,
    this.durationMinutes = 8,
    this.icon = Icons.play_arrow_rounded,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final FanoosWorldPalette world;
  final bool isArabic;
  final int stars;
  final bool isLocked;
  final int durationMinutes;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FanoosCard(
      onTap: isLocked ? null : onTap,
      color: isLocked ? FanoosColors.surfaceAlt.withValues(alpha: 0.6) : FanoosColors.surface,
      shadows: isLocked ? const [] : FanoosShadows.card,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: isLocked ? FanoosColors.disabledBg : world.lighter,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isLocked ? Icons.lock_rounded : icon,
              color: isLocked ? FanoosColors.mutedText : world.main,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FanoosTypography.childBody(
                    isArabic: isArabic,
                    size: 20,
                    weight: FontWeight.w800,
                    color: isLocked ? FanoosColors.mutedText : FanoosColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 15,
                    color: FanoosColors.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FanoosStarRating(stars: stars, size: 18),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: world.lighter,
                        borderRadius: FanoosRadii.chipBorderRadius,
                      ),
                      child: Text(
                        isArabic ? '$durationMinutes د' : '${durationMinutes}m',
                        style: FanoosTypography.numeric(
                          fontSize: 13,
                          color: world.darker,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat Card for Parent Dashboard & Child Profile summaries.
class FanoosStatCard extends StatelessWidget {
  const FanoosStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.isArabic,
    this.color = FanoosColors.primary,
    this.trendLabel,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isArabic;
  final Color color;
  final String? trendLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = FanoosColors.lighterTint(color);
    return FanoosCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      shadows: FanoosShadows.softCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              if (trendLabel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FanoosColors.successLight,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    trendLabel!,
                    style: FanoosTypography.numeric(
                      fontSize: 12,
                      color: FanoosColors.successDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: FanoosTypography.numeric(
              fontSize: 26,
              color: FanoosColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 14,
              color: FanoosColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Parent Report Card showing subject mastery, summary insight, and action.
class FanoosReportCard extends StatelessWidget {
  const FanoosReportCard({
    super.key,
    required this.title,
    required this.summary,
    required this.masteryPercent,
    required this.world,
    required this.isArabic,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String summary;
  final double masteryPercent;
  final FanoosWorldPalette world;
  final bool isArabic;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return FanoosCard(
      padding: const EdgeInsets.all(18),
      shadows: FanoosShadows.softCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: world.main,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 18,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: world.lighter,
                  borderRadius: FanoosRadii.chipBorderRadius,
                ),
                child: Text(
                  '${(masteryPercent * 100).round()}%',
                  style: FanoosTypography.numeric(
                    fontSize: 13,
                    color: world.darker,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FanoosLinearProgress(
            progress: masteryPercent,
            height: 10,
            fillColor: world.main,
            trackColor: world.lighter,
          ),
          const SizedBox(height: 12),
          Text(
            summary,
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 14,
              color: FanoosColors.mutedText,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  foregroundColor: world.darker,
                  shape: RoundedRectangleBorder(
                    borderRadius: FanoosRadii.parentButtonBorderRadius,
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                    weight: FontWeight.w800,
                    color: world.darker,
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
