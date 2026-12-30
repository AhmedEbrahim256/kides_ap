import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../data/curriculum_data.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/world_illustrations.dart';

/// `/child/world/:id` — Vertical winding Learning Journey Map with themed
/// world background, sticky chapter header, node types, and interactive sheets.
class ChildWorldScreen extends StatefulWidget {
  const ChildWorldScreen({
    super.key,
    required this.worldId,
  });

  final String worldId;

  @override
  State<ChildWorldScreen> createState() => _ChildWorldScreenState();
}

class _ChildWorldScreenState extends State<ChildWorldScreen>
    with SingleTickerProviderStateMixin {
  int? _selectedChapterIndex; // null = All chapters
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    FanoosRouter.go(context, target);
  }

  void _openNodeBottomSheet(
    BuildContext context,
    FanoosLessonItem lesson,
    bool isArabic,
  ) {
    final world = lesson.world;
    showFanoosBottomSheet(
      context,
      title: lesson.title(isArabic),
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lesson.subtitle(isArabic),
            textAlign: TextAlign.center,
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 15,
              color: FanoosColors.mutedText,
            ),
          ),
          const SizedBox(height: 16),
          // 4 small icons (Watch / Play / Practice / Review)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MiniActivityIcon(
                icon: Icons.play_circle_fill_rounded,
                label: isArabic ? 'شاهد' : 'Watch',
                color: FanoosColors.primary,
                onTap: () {
                  Navigator.of(context).pop();
                  FanoosRouter.go(context, FanoosRoutes.childWatch(lesson.id));
                },
              ),
              _MiniActivityIcon(
                icon: Icons.sports_esports_rounded,
                label: isArabic ? 'العب' : 'Play',
                color: FanoosColors.secondary,
                onTap: () {
                  Navigator.of(context).pop();
                  FanoosRouter.go(context, FanoosRoutes.childGame(lesson.id));
                },
              ),
              _MiniActivityIcon(
                icon: Icons.edit_note_rounded,
                label: isArabic ? 'اتمرن' : 'Practice',
                color: FanoosColors.accentDark,
                onTap: () {
                  Navigator.of(context).pop();
                  FanoosRouter.go(
                    context,
                    FanoosRoutes.childLesson(lesson.id),
                  );
                },
              ),
              _MiniActivityIcon(
                icon: Icons.auto_awesome_rounded,
                label: isArabic ? 'راجع' : 'Review',
                color: FanoosColors.arabicGarden.main,
                onTap: () {
                  Navigator.of(context).pop();
                  FanoosRouter.go(
                    context,
                    FanoosRoutes.childLesson(lesson.id),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          FanoosButton(
            label: isArabic ? 'ابدأ' : 'Start',
            icon: Icons.rocket_launch_rounded,
            isArabic: isArabic,
            color: world.main,
            onPressed: () {
              Navigator.of(context).pop();
              FanoosRouter.go(context, FanoosRoutes.childLesson(lesson.id));
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final world = FanoosColors.worldById(widget.worldId);
    final chapters =
        EgyptianCurriculumData.chaptersForWorld(widget.worldId, isArabic);
    final lessons = EgyptianCurriculumData.lessonsForWorld(
      widget.worldId,
      chapterIndex: _selectedChapterIndex,
    );
    final overallProgress = appState.worldProgress(widget.worldId);

    return Scaffold(
      body: ColoredBox(
        color: world.lighter,
        child: FanoosScenicBackground(
          accentColor: world.main,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Sticky Header with world name, chapter selector chips, and overall progress
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: FanoosColors.surface.withValues(alpha: 0.94),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    boxShadow: FanoosShadows.softCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          FanoosIconButton(
                            icon: Icons.arrow_back_rounded,
                            isChildMode: false,
                            backgroundColor: world.lighter,
                            iconColor: world.darker,
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childHome,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isArabic ? world.nameAr : world.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FanoosTypography.childHeading(
                                isArabic: isArabic,
                                size: 28,
                                color: world.darker,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: world.lighter,
                              borderRadius: FanoosRadii.chipBorderRadius,
                            ),
                            child: Text(
                              '${(overallProgress * 100).round()}%',
                              style: FanoosTypography.numeric(
                                fontSize: 15,
                                color: world.darker,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FanoosLinearProgress(
                        progress: overallProgress,
                        height: 10,
                        fillColor: world.main,
                        trackColor: world.lighter,
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FanoosChip(
                              label: isArabic ? 'الكل' : 'All',
                              isArabic: isArabic,
                              color: world.main,
                              selected: _selectedChapterIndex == null,
                              onTap: () =>
                                  setState(() => _selectedChapterIndex = null),
                            ),
                            for (int i = 0; i < chapters.length; i++) ...[
                              const SizedBox(width: 8),
                              FanoosChip(
                                label: chapters[i],
                                isArabic: isArabic,
                                color: world.main,
                                selected: _selectedChapterIndex == i,
                                onTap: () =>
                                    setState(() => _selectedChapterIndex = i),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Vertical Winding Path
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const rowHeight = 152.0;
                        final totalHeight =
                            math.max(lessons.length * rowHeight + 24, 300.0);
                        final centerX = constraints.maxWidth / 2;
                        const waveAmp = 72.0;

                        // Compute horizontal offset per node in an S-curve
                        final offsets = List.generate(lessons.length, (i) {
                          final dx = math.sin(i * 1.15) * waveAmp;
                          return Offset(
                            centerX + dx,
                            i * rowHeight + 66,
                          );
                        });

                        return SizedBox(
                          height: totalHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _WindingPathPainter(
                                    points: offsets,
                                    color: world.main.withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              for (int i = 0; i < lessons.length; i++)
                                _PositionedJourneyNode(
                                  lesson: lessons[i],
                                  status: appState.lessonStatus(lessons[i]),
                                  center: offsets[i],
                                  world: world,
                                  isArabic: isArabic,
                                  pulseController: _pulseController,
                                  onTapAvailable: () => _openNodeBottomSheet(
                                    context,
                                    lessons[i],
                                    isArabic,
                                  ),
                                  onTapLocked: () {
                                    showFanoosToast(
                                      context,
                                      message: isArabic
                                          ? 'خلّص اللي قبله الأول'
                                          : 'Finish the previous lesson first!',
                                      isArabic: isArabic,
                                      type: FanoosToastType.info,
                                    );
                                  },
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                FanoosChildBottomNav(
                  currentIndex: 1,
                  isArabic: isArabic,
                  onTap: (i) => _onNavTap(context, i),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PositionedJourneyNode extends StatefulWidget {
  const _PositionedJourneyNode({
    required this.lesson,
    required this.status,
    required this.center,
    required this.world,
    required this.isArabic,
    required this.pulseController,
    required this.onTapAvailable,
    required this.onTapLocked,
  });

  final FanoosLessonItem lesson;
  final LessonSeedStatus status;
  final Offset center;
  final FanoosWorldPalette world;
  final bool isArabic;
  final AnimationController pulseController;
  final VoidCallback onTapAvailable;
  final VoidCallback onTapLocked;

  @override
  State<_PositionedJourneyNode> createState() => _PositionedJourneyNodeState();
}

class _PositionedJourneyNodeState extends State<_PositionedJourneyNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerLockedShake() {
    _shakeController.forward(from: 0);
    widget.onTapLocked();
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.status == LessonSeedStatus.locked;
    final isCurrent = widget.status == LessonSeedStatus.current;
    final isCompleted = widget.status == LessonSeedStatus.completed;

    final fillColor = switch (widget.status) {
      LessonSeedStatus.completed => FanoosColors.success,
      LessonSeedStatus.current => widget.world.main,
      LessonSeedStatus.available => widget.world.main,
      LessonSeedStatus.locked => FanoosColors.disabledBg,
    };

    final darkColor = switch (widget.status) {
      LessonSeedStatus.completed => FanoosColors.successDark,
      LessonSeedStatus.current => widget.world.darker,
      LessonSeedStatus.available => widget.world.darker,
      LessonSeedStatus.locked => FanoosColors.disabledDark,
    };

    final nodeSize = isCurrent ? 86.0 : 74.0;
    final borderRadius = switch (widget.lesson.nodeType) {
      JourneyNodeType.lesson => BorderRadius.circular(999),
      JourneyNodeType.miniGame => BorderRadius.circular(22),
      JourneyNodeType.challenge => BorderRadius.circular(26),
      JourneyNodeType.checkpoint => BorderRadius.circular(24),
    };

    Widget nodeIcon;
    if (widget.lesson.nodeType == JourneyNodeType.checkpoint) {
      nodeIcon = TreasureChestSvg(size: 46, locked: isLocked);
    } else {
      final iconData = switch (widget.status) {
        LessonSeedStatus.locked => Icons.lock_rounded,
        LessonSeedStatus.completed => Icons.check_rounded,
        _ => switch (widget.lesson.nodeType) {
            JourneyNodeType.lesson => Icons.play_arrow_rounded,
            JourneyNodeType.miniGame => Icons.sports_esports_rounded,
            JourneyNodeType.challenge => Icons.star_rounded,
            JourneyNodeType.checkpoint => Icons.card_giftcard_rounded,
          },
      };
      nodeIcon = Icon(
        iconData,
        size: isCurrent ? 38 : 32,
        color: isLocked ? FanoosColors.mutedText : Colors.white,
      );
    }

    final nodeButton = AnimatedBuilder(
      animation: Listenable.merge([widget.pulseController, _shakeController]),
      builder: (context, child) {
        final pulseScale = isCurrent
            ? 1.0 + 0.05 * widget.pulseController.value
            : 1.0;
        final shakeOffset =
            math.sin(_shakeController.value * math.pi * 4) * 7.0;
        return Transform.translate(
          offset: Offset(shakeOffset, _pressed ? 4 : 0),
          child: Transform.scale(
            scale: pulseScale,
            child: child,
          ),
        );
      },
      child: Container(
        width: nodeSize,
        height: nodeSize,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: borderRadius,
          border: isCurrent
              ? Border.all(color: Colors.white, width: 4)
              : (widget.lesson.nodeType == JourneyNodeType.challenge &&
                      !isLocked
                  ? Border.all(color: FanoosColors.accent, width: 3)
                  : null),
          boxShadow: FanoosShadows.chunky3D(
            darkColor,
            pressed: _pressed,
          ),
        ),
        alignment: Alignment.center,
        child: nodeIcon,
      ),
    );

    return Positioned(
      left: widget.center.dx - 76,
      top: widget.center.dy - 46,
      width: 152,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          if (isLocked) {
            _triggerLockedShake();
          } else {
            widget.onTapAvailable();
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                nodeButton,
                if (isCurrent)
                  PositionedDirectional(
                    end: -46,
                    top: -12,
                    child: const IgnorePointer(
                      child: FennyMascot(pose: FennyPose.happy, size: 68),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (isCompleted) ...[
              FanoosStarRating(stars: widget.lesson.seedStars, size: 18),
              const SizedBox(height: 2),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: FanoosColors.surface.withValues(alpha: 0.9),
                borderRadius: FanoosRadii.chipBorderRadius,
              ),
              child: Text(
                widget.lesson.title(widget.isArabic),
                textAlign: TextAlign.center,
                maxLines: 1,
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
        ),
      ),
    );
  }
}

class _WindingPathPainter extends CustomPainter {
  const _WindingPathPainter({
    required this.points,
    required this.color,
  });

  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midY = (p0.dy + p1.dy) / 2;
      path.cubicTo(p0.dx, midY, p1.dx, midY, p1.dx, p1.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WindingPathPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}

class _MiniActivityIcon extends StatelessWidget {
  const _MiniActivityIcon({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: FanoosColors.lighterTint(color),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: FanoosTypography.caption(
              isArabic: true,
              size: 12,
              color: FanoosColors.text,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
