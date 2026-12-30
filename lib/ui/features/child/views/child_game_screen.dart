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
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../games/game_templates.dart';

/// `/child/game/:id` (and `/child/game/:id?mode=review` for 5-question Review quiz).
class ChildGameScreen extends StatefulWidget {
  const ChildGameScreen({
    super.key,
    required this.lessonId,
    this.isReviewMode = false,
  });

  final String lessonId;
  final bool isReviewMode;

  @override
  State<ChildGameScreen> createState() => _ChildGameScreenState();
}

class _ChildGameScreenState extends State<ChildGameScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalRounds = 5;

  late GameTemplateType _activeTemplate;
  late final AnimationController _wobbleController;

  int _roundIndex = 0;
  int _wrongAttemptsThisRound = 0;
  int _firstTryCorrectCount = 0;
  bool _roundSolved = false;
  bool _reviewSummaryVisible = false;
  bool _speakerPlaying = false;
  String? _feedbackBanner;
  bool _feedbackPositive = true;

  @override
  void initState() {
    super.initState();
    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _activeTemplate = widget.isReviewMode
        ? GameTemplateType.multipleChoice
        : GameTemplateInfo.forLesson(widget.lessonId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isToddler = context.read<FanoosAppState>().isToddlerMode;
    if (isToddler && !widget.isReviewMode) {
      _activeTemplate = GameTemplateType.toddlerAnimals;
    }
  }

  @override
  void dispose() {
    _wobbleController.dispose();
    super.dispose();
  }

  void _replayVoiceInstruction(bool isArabic) {
    setState(() => _speakerPlaying = true);
    showFanoosToast(
      context,
      message: isArabic
          ? 'جاري قراءة التعليمات بصوت فِنّي...'
          : "Playing Fenny's voice instruction...",
      isArabic: isArabic,
      type: FanoosToastType.info,
    );
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _speakerPlaying = false);
    });
  }

  void _handleAttempt(bool isCorrect) {
    if (_roundSolved) return;
    final appState = context.read<FanoosAppState>();
    final isArabic = appState.isArabic;

    if (isCorrect) {
      if (_wrongAttemptsThisRound == 0) {
        _firstTryCorrectCount++;
      }
      setState(() {
        _roundSolved = true;
        _feedbackPositive = true;
        _feedbackBanner = isArabic ? 'برافو!' : 'Bravo!';
      });

      Future.delayed(const Duration(milliseconds: 850), () {
        if (!mounted) return;
        if (_roundIndex + 1 >= _totalRounds) {
          _finishGame(appState);
        } else {
          setState(() {
            _roundIndex++;
            _wrongAttemptsThisRound = 0;
            _roundSolved = false;
            _feedbackBanner = null;
          });
        }
      });
    } else {
      _wobbleController.forward(from: 0);
      setState(() {
        _wrongAttemptsThisRound++;
        _feedbackPositive = false;
        _feedbackBanner = isArabic ? 'جرّب تاني' : 'Try again';
      });
    }
  }

  void _finishGame(FanoosAppState appState) {
    final accuracy = _firstTryCorrectCount / _totalRounds;
    final stars = accuracy >= 0.85 ? 3 : (accuracy >= 0.5 ? 2 : 1);
    final xpEarned = 30 + _firstTryCorrectCount * 10;

    final result = GameSessionResult(
      lessonId: widget.lessonId,
      correctAnswers: _firstTryCorrectCount,
      totalQuestions: _totalRounds,
      xpEarned: xpEarned,
      stars: stars,
      isReviewMode: widget.isReviewMode,
      learnedSkillsAr: const ['التركيز السريع', 'حل التحديات'],
      learnedSkillsEn: const ['Quick Focus', 'Problem Solving'],
      needsPracticeAr: _firstTryCorrectCount < _totalRounds
          ? const ['المراجعة السريعة']
          : const ['العد السريع'],
      needsPracticeEn: _firstTryCorrectCount < _totalRounds
          ? const ['Quick Review']
          : const ['Speed Counting'],
    );
    appState.recordGameResult(result);

    if (widget.isReviewMode) {
      setState(() => _reviewSummaryVisible = true);
    } else {
      FanoosRouter.go(context, FanoosRoutes.childResult(widget.lessonId));
    }
  }

  void _confirmExit(bool isArabic) {
    showFanoosModalDialog(
      context,
      title: isArabic ? 'عايز تخرج؟' : 'Want to exit?',
      body: isArabic
          ? 'تقدر ترجع وتكمل اللعبة في أي وقت!'
          : 'You can come back and play anytime!',
      isArabic: isArabic,
      pose: FennyPose.encouraging,
      primaryLabel: isArabic ? 'كمّل لعب' : 'Keep Playing',
      secondaryLabel: isArabic ? 'خروج' : 'Exit',
      onPrimary: () {},
      onSecondary: () {
        Navigator.of(context).pop();
        FanoosRouter.go(
          context,
          FanoosRoutes.childLesson(widget.lessonId),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final lesson = EgyptianCurriculumData.lessonById(widget.lessonId);
    final world = lesson.world;

    if (_reviewSummaryVisible) {
      return _buildReviewSummary(appState, lesson, isArabic);
    }

    final fennyPose = _roundSolved
        ? FennyPose.cheering
        : (_wrongAttemptsThisRound > 0
            ? FennyPose.encouraging
            : FennyPose.thinking);

    final instructionText = _instructionForTemplate(
      _activeTemplate,
      isArabic,
      roundIndex: _roundIndex,
    );

    final hintText = _wrongAttemptsThisRound >= 2
        ? _hintForTemplate(_activeTemplate, isArabic)
        : null;

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: world.main,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Exit button + Progress dots (e.g. 3 of 5) + Fenny corner
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    FanoosIconButton(
                      icon: Icons.close_rounded,
                      isChildMode: false,
                      tooltip: isArabic ? 'خروج' : 'Exit',
                      onPressed: () => _confirmExit(isArabic),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_totalRounds, (i) {
                              final done = i < _roundIndex ||
                                  (i == _roundIndex && _roundSolved);
                              final active = i == _roundIndex;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 26 : 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: done
                                      ? FanoosColors.success
                                      : (active
                                          ? world.main
                                          : FanoosColors.border),
                                  borderRadius: FanoosRadii.chipBorderRadius,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isArabic
                                ? '${_roundIndex + 1} من $_totalRounds'
                                : '${_roundIndex + 1} of $_totalRounds',
                            style: FanoosTypography.numeric(
                              fontSize: 13,
                              color: FanoosColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FennyMascot(pose: fennyPose, size: 60),
                  ],
                ),
              ),

              // Template Switcher Chips (non-review & non-toddler) for exploring all 7 templates
              if (!widget.isReviewMode && !appState.isToddlerMode)
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final t in GameTemplateType.values
                          .where((e) => e != GameTemplateType.toddlerAnimals))
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: FanoosChip(
                            label: t.title(isArabic),
                            isArabic: isArabic,
                            selected: _activeTemplate == t,
                            color: world.main,
                            onTap: () => setState(() {
                              _activeTemplate = t;
                              _roundIndex = 0;
                              _wrongAttemptsThisRound = 0;
                              _roundSolved = false;
                              _feedbackBanner = null;
                            }),
                          ),
                        ),
                    ],
                  ),
                ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Instruction Bar with Speaker Button
                      FanoosCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            FanoosIconButton(
                              icon: Icons.volume_up_rounded,
                              backgroundColor: _speakerPlaying
                                  ? FanoosColors.accent
                                  : world.lighter,
                              iconColor: _speakerPlaying
                                  ? FanoosColors.text
                                  : world.darker,
                              onPressed: () =>
                                  _replayVoiceInstruction(isArabic),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                instructionText,
                                style: FanoosTypography.childBody(
                                  isArabic: isArabic,
                                  size: 20,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Active Game Board with soft green glow on correct & gentle wobble on wrong
                      AnimatedBuilder(
                        animation: _wobbleController,
                        builder: (context, child) {
                          final dx = math.sin(
                                _wobbleController.value * math.pi * 4,
                              ) *
                              8.0;
                          return Transform.translate(
                            offset: Offset(dx, 0),
                            child: child,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _roundSolved
                                ? FanoosColors.successLight
                                : FanoosColors.surface,
                            borderRadius: FanoosRadii.cardBorderRadius,
                            border: Border.all(
                              color: _roundSolved
                                  ? FanoosColors.success
                                  : FanoosColors.border,
                              width: _roundSolved ? 3 : 1.5,
                            ),
                            boxShadow: FanoosShadows.card,
                          ),
                          child: _buildTemplateBody(isArabic),
                        ),
                      ),

                      // Feedback pill ("برافو!" / "جرّب تاني")
                      if (_feedbackBanner != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _feedbackPositive
                                ? FanoosColors.success
                                : FanoosColors.accentLight,
                            borderRadius: FanoosRadii.chipBorderRadius,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _feedbackPositive
                                    ? Icons.auto_awesome_rounded
                                    : Icons.lightbulb_rounded,
                                color: _feedbackPositive
                                    ? Colors.white
                                    : FanoosColors.accentDark,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _feedbackBanner!,
                                style: FanoosTypography.childBody(
                                  isArabic: isArabic,
                                  size: 20,
                                  weight: FontWeight.w800,
                                  color: _feedbackPositive
                                      ? Colors.white
                                      : FanoosColors.accentDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Gentle hint after 2nd wrong attempt
                      if (hintText != null && !_roundSolved) ...[
                        const SizedBox(height: 10),
                        FanoosCard(
                          color: FanoosColors.primaryLight,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.tips_and_updates_rounded,
                                color: FanoosColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  hintText,
                                  style: FanoosTypography.parentBody(
                                    isArabic: isArabic,
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: FanoosColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateBody(bool isArabic) {
    return switch (_activeTemplate) {
      GameTemplateType.dragAndDrop => DragDropGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.matching => MatchingGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.memoryCards => MemoryCardsGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.puzzle => EducationalPuzzleWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.multipleChoice => MultipleChoiceGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.counting => CountingGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.scienceDiscovery => ScienceDiscoveryWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
      GameTemplateType.toddlerAnimals => ToddlerAnimalGameWidget(
          roundIndex: _roundIndex,
          isArabic: isArabic,
          onAttempt: _handleAttempt,
        ),
    };
  }

  Widget _buildReviewSummary(
    FanoosAppState appState,
    FanoosLessonItem lesson,
    bool isArabic,
  ) {
    final stars = _firstTryCorrectCount >= 4
        ? 3
        : (_firstTryCorrectCount >= 2 ? 2 : 1);
    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.arabicGarden.main,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                FanoosCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const FennyMascot(pose: FennyPose.cheering, size: 132),
                      const SizedBox(height: 10),
                      FanoosStarRating(stars: stars, size: 36),
                      const SizedBox(height: 12),
                      Text(
                        isArabic ? 'ملخص المراجعة!' : 'Review Summary!',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 30,
                          color: FanoosColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isArabic
                            ? 'أجبت صح من أول مرة على $_firstTryCorrectCount من $_totalRounds أسئلة!'
                            : 'You got $_firstTryCorrectCount of $_totalRounds right on the first try!',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.childBody(
                          isArabic: isArabic,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FanoosXpChip(xp: 30 + _firstTryCorrectCount * 10),
                    ],
                  ),
                ),
                const Spacer(),
                FanoosButton(
                  label: isArabic ? 'عرض النتيجة الكاملة' : 'View Full Result',
                  isArabic: isArabic,
                  onPressed: () => FanoosRouter.go(
                    context,
                    FanoosRoutes.childResult(lesson.id),
                  ),
                ),
                const SizedBox(height: 6),
                FanoosButton(
                  label: isArabic ? 'العودة للدرس' : 'Back to Lesson',
                  variant: FanoosButtonVariant.ghost,
                  isChildMode: false,
                  isArabic: isArabic,
                  onPressed: () => FanoosRouter.go(
                    context,
                    FanoosRoutes.childLesson(lesson.id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _instructionForTemplate(
    GameTemplateType type,
    bool isArabic, {
    required int roundIndex,
  }) {
    if (type == GameTemplateType.toddlerAnimals) {
      const namesAr = ['الأسد', 'الأرنوب', 'القطة', 'الدولفين', 'البومة'];
      const namesEn = ['Lion', 'Bunny', 'Cat', 'Dolphin', 'Owl'];
      return isArabic
          ? 'دوس على ${namesAr[roundIndex % namesAr.length]}!'
          : 'Tap the ${namesEn[roundIndex % namesEn.length]}!';
    }
    return switch (type) {
      GameTemplateType.dragAndDrop =>
        isArabic ? 'اسحب الرقم الصح للسلة!' : 'Drag the right number to the basket!',
      GameTemplateType.matching =>
        isArabic ? 'وصّل كل رقم بعدد النجوم!' : 'Match each number to its stars!',
      GameTemplateType.memoryCards =>
        isArabic ? 'اقلب الكروت ولاقى كل اتنين زي بعض!' : 'Flip & match all animal pairs!',
      GameTemplateType.puzzle =>
        isArabic ? 'رتّب القطع بالترتيب الصح!' : 'Put the puzzle pieces in order!',
      GameTemplateType.multipleChoice =>
        widget.isReviewMode
            ? (isArabic ? 'اختبار المراجعة — اختر الصح!' : 'Review Quiz — pick right!')
            : (isArabic ? 'اختر الإجابة الصح!' : 'Pick the right answer!'),
      GameTemplateType.counting =>
        isArabic ? 'عد الشمسات واضغط على الرقم!' : 'Tap to count, then pick the number!',
      GameTemplateType.scienceDiscovery =>
        isArabic ? 'اكتشف الحاسة الصح في الصورة!' : 'Tap the right sense on the picture!',
      GameTemplateType.toddlerAnimals => '',
    };
  }

  String _hintForTemplate(GameTemplateType type, bool isArabic) {
    return switch (type) {
      GameTemplateType.dragAndDrop =>
        isArabic ? 'تلميح: بص على الرقم المكتوب على السلة!' : 'Hint: Check the number written on the basket!',
      GameTemplateType.matching =>
        isArabic ? 'تلميح: عدّ النجوم في المربع التاني الأول.' : 'Hint: Count the stars in the box first.',
      GameTemplateType.memoryCards =>
        isArabic ? 'تلميح: افتكر مكان كل حيوان لما يتقلب!' : 'Hint: Remember where each animal was!',
      GameTemplateType.puzzle =>
        isArabic ? 'تلميح: ابدأ بأول قطعة رقم ١ في البداية.' : 'Hint: Start with piece #1 first.',
      GameTemplateType.multipleChoice =>
        isArabic ? 'تلميح: بص كويس على الصورة فوق الاختيارات.' : 'Hint: Look closely at the picture above.',
      GameTemplateType.counting =>
        isArabic ? 'تلميح: دوس على كل شمس بالترتيب وشوف العداد!' : 'Hint: Tap every sun to see the counter!',
      GameTemplateType.scienceDiscovery =>
        isArabic ? 'تلميح: فكر بنستخدم أنهي عضو للحاسة دي.' : 'Hint: Think which organ does this sense.',
      GameTemplateType.toddlerAnimals =>
        isArabic ? 'تلميح: اسمع الصوت تاني وبص على الألوان!' : 'Hint: Listen again and look closely!',
    };
  }
}
