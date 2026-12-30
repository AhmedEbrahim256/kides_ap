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
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/world_illustrations.dart';

/// `/child/lesson/:id` — Lesson Hub with header illustration, recommended
/// 4-step stepper line, and 2x2 big activity cards (Watch / Play / Practice / Review).
class ChildLessonScreen extends StatelessWidget {
  const ChildLessonScreen({
    super.key,
    required this.lessonId,
  });

  final String lessonId;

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

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final lesson = EgyptianCurriculumData.lessonById(lessonId);
    final world = lesson.world;

    final watchDone = appState.isStepDone(lesson.id, LessonActivityStep.watch);
    final playDone = appState.isStepDone(lesson.id, LessonActivityStep.play);
    final practiceDone =
        appState.isStepDone(lesson.id, LessonActivityStep.practice);
    final reviewDone =
        appState.isStepDone(lesson.id, LessonActivityStep.review);

    final stepsDone = [watchDone, playDone, practiceDone, reviewDone];

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: world.main,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    FanoosIconButton(
                      icon: Icons.arrow_back_rounded,
                      backgroundColor: FanoosColors.surface,
                      iconColor: world.darker,
                      onPressed: () => FanoosRouter.go(
                        context,
                        FanoosRoutes.childWorld(lesson.worldId),
                      ),
                    ),
                    const Spacer(),
                    FanoosXpChip(xp: appState.xp, compact: true),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Illustration Card
                      FanoosCard(
                        color: world.main,
                        shadows: FanoosShadows.worldCard(world.main),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: WorldSceneIllustration(
                                    worldId: lesson.worldId,
                                    width: 150,
                                    height: 98,
                                  ),
                                ),
                                const FennyMascot(
                                  pose: FennyPose.encouraging,
                                  size: 96,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: FanoosRadii.chipBorderRadius,
                              ),
                              child: Text(
                                isArabic ? world.nameAr : world.nameEn,
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 13,
                                  color: Colors.white,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              lesson.title(isArabic),
                              style: FanoosTypography.childHeading(
                                isArabic: isArabic,
                                size: 30,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lesson.subtitle(isArabic),
                              style: FanoosTypography.childBody(
                                isArabic: isArabic,
                                size: 20,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Recommended Order Stepper Line (1 -> 2 -> 3 -> 4)
                      _RecommendedStepperLine(
                        stepsDone: stepsDone,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 18),

                      // 2x2 BIG Activity Grid: Watch / Play / Practice / Review
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.88,
                        children: [
                          _LessonHubCard(
                            title: isArabic ? 'شاهد' : 'WATCH',
                            subtitle: isArabic ? 'فيديو كرتون' : 'Cartoon',
                            color: FanoosColors.primary,
                            icon: Icons.play_circle_fill_rounded,
                            isDone: watchDone,
                            stepNumber: 1,
                            isArabic: isArabic,
                            onTap: () {
                              appState.completeLessonStep(
                                lesson.id,
                                LessonActivityStep.watch,
                              );
                              FanoosRouter.go(
                                context,
                                FanoosRoutes.childWatch(lesson.id),
                              );
                            },
                          ),
                          _LessonHubCard(
                            title: isArabic ? 'العب' : 'PLAY',
                            subtitle: isArabic ? 'لعبة تفاعلية' : 'Mini Game',
                            color: FanoosColors.secondary,
                            icon: Icons.sports_esports_rounded,
                            isDone: playDone,
                            stepNumber: 2,
                            isArabic: isArabic,
                            onTap: () {
                              appState.completeLessonStep(
                                lesson.id,
                                LessonActivityStep.play,
                              );
                              FanoosRouter.go(
                                context,
                                FanoosRoutes.childGame(lesson.id),
                              );
                            },
                          ),
                          _LessonHubCard(
                            title: isArabic ? 'اتمرن' : 'PRACTICE',
                            subtitle: isArabic
                                ? 'اطلب من ماما تطبعها'
                                : 'Ask Mom to print',
                            color: FanoosColors.accent,
                            icon: Icons.print_rounded,
                            isDone: practiceDone,
                            stepNumber: 3,
                            isArabic: isArabic,
                            darkText: true,
                            onTap: () {
                              showFanoosModalDialog(
                                context,
                                title: isArabic
                                    ? 'ورقة عمل للطباعة!'
                                    : 'Printable Worksheet!',
                                body: isArabic
                                    ? 'اطلب من ماما تطبعها من لوحة ولي الأمر، وبعد ما تحلها دوس خلصت!'
                                    : 'Ask Mom or Dad to print it from Parent Dashboard, then tap Done!',
                                isArabic: isArabic,
                                pose: FennyPose.encouraging,
                                primaryLabel: isArabic ? 'خلصتها! (+15 XP)' : 'I Did It! (+15 XP)',
                                secondaryLabel: isArabic
                                    ? 'افتح لوحة الأهل'
                                    : 'Parent Dashboard',
                                onPrimary: () {
                                  appState.completeLessonStep(
                                    lesson.id,
                                    LessonActivityStep.practice,
                                  );
                                  showFanoosToast(
                                    context,
                                    message: isArabic
                                        ? 'برافو عليك! كسبت +١٥ نقطة'
                                        : 'Awesome! +15 XP earned',
                                    isArabic: isArabic,
                                    type: FanoosToastType.reward,
                                  );
                                },
                                onSecondary: () {
                                  Navigator.of(context).pop();
                                  showParentGateDialog(
                                    context,
                                    isArabic: isArabic,
                                    onVerified: () => FanoosRouter.go(
                                      context,
                                      FanoosRoutes.parentGenerate,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          _LessonHubCard(
                            title: isArabic ? 'راجع' : 'REVIEW',
                            subtitle: isArabic ? 'اختبار سريع' : 'Quick Quiz',
                            color: FanoosColors.arabicGarden.main,
                            icon: Icons.auto_awesome_rounded,
                            isDone: reviewDone,
                            stepNumber: 4,
                            isArabic: isArabic,
                            onTap: () {
                              appState.completeLessonStep(
                                lesson.id,
                                LessonActivityStep.review,
                              );
                              FanoosRouter.go(
                                context,
                                '${FanoosRoutes.childGame(lesson.id)}?mode=review',
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              FanoosChildBottomNav(
                currentIndex: 2,
                isArabic: isArabic,
                onTap: (i) => _onNavTap(context, i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedStepperLine extends StatelessWidget {
  const _RecommendedStepperLine({
    required this.stepsDone,
    required this.isArabic,
  });

  final List<bool> stepsDone;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final labels = isArabic
        ? ['شاهد', 'العب', 'اتمرن', 'راجع']
        : ['Watch', 'Play', 'Practice', 'Review'];
    final colors = [
      FanoosColors.primary,
      FanoosColors.secondary,
      FanoosColors.accent,
      FanoosColors.arabicGarden.main,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.cardBorderRadius,
        boxShadow: FanoosShadows.softCard,
      ),
      child: Row(
        children: List.generate(4, (index) {
          final done = stepsDone[index];
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: done
                              ? FanoosColors.success
                              : colors[index].withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: done
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : Text(
                                '${index + 1}',
                                style: FanoosTypography.numeric(
                                  fontSize: 15,
                                  color: colors[index] == FanoosColors.accent
                                      ? FanoosColors.accentDark
                                      : colors[index],
                                ),
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                          color: done
                              ? FanoosColors.successDark
                              : FanoosColors.text,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < 3)
                  Container(
                    width: 14,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: done ? FanoosColors.success : FanoosColors.border,
                      borderRadius: FanoosRadii.chipBorderRadius,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _LessonHubCard extends StatefulWidget {
  const _LessonHubCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.isDone,
    required this.stepNumber,
    required this.isArabic,
    required this.onTap,
    this.darkText = false,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final bool isDone;
  final int stepNumber;
  final bool isArabic;
  final VoidCallback onTap;
  final bool darkText;

  @override
  State<_LessonHubCard> createState() => _LessonHubCardState();
}

class _LessonHubCardState extends State<_LessonHubCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = FanoosColors.darkerTint(widget.color);
    final fg = widget.darkText ? FanoosColors.text : Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: FanoosRadii.cardBorderRadius,
          boxShadow: FanoosShadows.chunky3D(dark, pressed: _pressed),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(widget.icon, color: fg, size: 30),
                ),
                const Spacer(),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: widget.isDone
                        ? FanoosColors.success
                        : Colors.white.withValues(alpha: 0.28),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: widget.isDone
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        )
                      : Text(
                          '${widget.stepNumber}',
                          style: FanoosTypography.numeric(
                            fontSize: 14,
                            color: fg,
                          ),
                        ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              widget.title,
              style: FanoosTypography.childHeading(
                isArabic: widget.isArabic,
                size: 28,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: FanoosTypography.caption(
                isArabic: widget.isArabic,
                size: 13,
                weight: FontWeight.w800,
                color: fg.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
