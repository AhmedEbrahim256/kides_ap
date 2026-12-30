import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../data/curriculum_data.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/world_illustrations.dart';

/// `/child/result/:id` — Calm, joyful completion celebration with 2s soft confetti,
/// Fenny cheering, 1-3 stars, XP earned, learned skills, needs-practice skills,
/// and recommended next lesson (no loot boxes, no manipulative timers).
class ChildResultScreen extends StatefulWidget {
  const ChildResultScreen({
    super.key,
    required this.lessonId,
  });

  final String lessonId;

  @override
  State<ChildResultScreen> createState() => _ChildResultScreenState();
}

class _ChildResultScreenState extends State<ChildResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController;

  @override
  void initState() {
    super.initState();
    // Soft confetti runs once for max 2 seconds, then fades cleanly
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  FanoosLessonItem _nextLessonFor(FanoosLessonItem current) {
    final all = EgyptianCurriculumData.allLessons;
    final idx = all.indexWhere((l) => l.id == current.id);
    if (idx >= 0 && idx + 1 < all.length) {
      return all[idx + 1];
    }
    return all.first;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final lesson = EgyptianCurriculumData.lessonById(widget.lessonId);
    final nextLesson = _nextLessonFor(lesson);

    final recorded = appState.resultForLesson(lesson.id);
    final correct = recorded?.correctAnswers ?? 8;
    final total = recorded?.totalQuestions ?? 10;
    final stars = recorded?.stars ?? 3;
    final xpEarned = recorded?.xpEarned ?? 50;
    final learnedSkills = isArabic
        ? (recorded?.learnedSkillsAr ?? ['الجمع السريع', 'فهم الأرقام'])
        : (recorded?.learnedSkillsEn ?? ['Fast Addition', 'Number Sense']);
    final practiceSkills = isArabic
        ? (recorded?.needsPracticeAr ?? ['الأعداد الكبيرة'])
        : (recorded?.needsPracticeEn ?? ['Larger Numbers']);

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.success,
        child: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Celebration Hero Card
                    FanoosCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          const FennyMascot(
                            pose: FennyPose.cheering,
                            size: 138,
                          ),
                          const SizedBox(height: 10),
                          FanoosStarRating(stars: stars, size: 38),
                          const SizedBox(height: 12),
                          Text(
                            isArabic ? 'برافو عليك يا بطل!' : 'Awesome Job, Hero!',
                            textAlign: TextAlign.center,
                            style: FanoosTypography.childHeading(
                              isArabic: isArabic,
                              size: 30,
                              color: FanoosColors.successDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isArabic
                                ? 'إجاباتك الصح $correct من $total'
                                : 'Correct answers: $correct of $total',
                            textAlign: TextAlign.center,
                            style: FanoosTypography.childBody(
                              isArabic: isArabic,
                              size: 20,
                              weight: FontWeight.w800,
                              color: FanoosColors.text,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FanoosXpChip(xp: xpEarned),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // "مهارات اتعلمتها" chips with checkmarks
                    FanoosCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'مهارات اتعلمتها' : 'Skills You Learned',
                            style: FanoosTypography.childBody(
                              isArabic: isArabic,
                              size: 20,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: learnedSkills.map((skill) {
                              return FanoosChip(
                                label: skill,
                                isArabic: isArabic,
                                selected: true,
                                color: FanoosColors.success,
                                icon: Icons.check_circle_rounded,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // "محتاج تدريب" section + "نتدرب عليهم" button
                    FanoosCard(
                      color: FanoosColors.accentLight,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'محتاج تدريب' : 'Needs Practice',
                            style: FanoosTypography.childBody(
                              isArabic: isArabic,
                              size: 20,
                              weight: FontWeight.w800,
                              color: FanoosColors.accentDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: practiceSkills.map((skill) {
                              return FanoosChip(
                                label: skill,
                                isArabic: isArabic,
                                icon: Icons.fitness_center_rounded,
                                color: FanoosColors.accentDark,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          FanoosButton(
                            label: isArabic ? 'نتدرب عليهم' : 'Practice Them',
                            icon: Icons.play_arrow_rounded,
                            isChildMode: false,
                            color: FanoosColors.accentDark,
                            isArabic: isArabic,
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childGame(lesson.id),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Recommended Next Lesson Card
                    Text(
                      isArabic ? 'الدرس الجاي المقترح' : 'Recommended Next Lesson',
                      style: FanoosTypography.childHeading(
                        isArabic: isArabic,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FanoosCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 84,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: nextLesson.world.main,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: WorldSceneIllustration(
                                  worldId: nextLesson.worldId,
                                  width: 84,
                                  height: 72,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: nextLesson.world.lighter,
                                        borderRadius:
                                            FanoosRadii.chipBorderRadius,
                                      ),
                                      child: Text(
                                        isArabic
                                            ? nextLesson.world.nameAr
                                            : nextLesson.world.nameEn,
                                        style: FanoosTypography.caption(
                                          isArabic: isArabic,
                                          size: 12,
                                          color: nextLesson.world.darker,
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      nextLesson.title(isArabic),
                                      style: FanoosTypography.childBody(
                                        isArabic: isArabic,
                                        size: 20,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          FanoosButton(
                            label: isArabic
                                ? 'يلا نبدأ الدرس الجاي!'
                                : 'Start Next Lesson!',
                            icon: Icons.rocket_launch_rounded,
                            isArabic: isArabic,
                            color: nextLesson.world.main,
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childLesson(nextLesson.id),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Secondary buttons: "العب تاني" & "الرئيسية"
                    Row(
                      children: [
                        Expanded(
                          child: FanoosButton(
                            label: isArabic ? 'العب تاني' : 'Play Again',
                            variant: FanoosButtonVariant.secondary,
                            isChildMode: false,
                            isArabic: isArabic,
                            icon: Icons.replay_rounded,
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childGame(lesson.id),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FanoosButton(
                            label: isArabic ? 'الرئيسية' : 'Home',
                            variant: FanoosButtonVariant.ghost,
                            isChildMode: false,
                            isArabic: isArabic,
                            icon: Icons.home_rounded,
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childHome,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Soft non-looping 2-second confetti overlay
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, _) {
                    if (_confettiController.isCompleted) {
                      return const SizedBox.shrink();
                    }
                    return CustomPaint(
                      painter: _SoftConfettiPainter(
                        progress: _confettiController.value,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftConfettiPainter extends CustomPainter {
  const _SoftConfettiPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final colors = [
      FanoosColors.primary,
      FanoosColors.secondary,
      FanoosColors.accent,
      FanoosColors.success,
      FanoosColors.softError,
      FanoosColors.englishAdventure.main,
    ];

    for (int i = 0; i < 24; i++) {
      final seed = i * 37.0;
      final x = ((math.sin(seed) * 0.5 + 0.5) * size.width);
      final speed = 0.6 + (i % 5) * 0.15;
      final y = (progress * speed * size.height * 0.75) + (i % 4) * 28.0;
      final sway = math.sin(progress * math.pi * 3 + seed) * 14.0;
      final color = colors[i % colors.length].withValues(alpha: fade * 0.85);
      final paint = Paint()..color = color;

      if (i.isEven) {
        canvas.drawCircle(Offset(x + sway, y), 6, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x + sway, y), width: 12, height: 7),
            const Radius.circular(3.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SoftConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
