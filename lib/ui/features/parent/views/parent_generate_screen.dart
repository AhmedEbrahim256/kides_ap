import 'dart:async';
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
import '../../../core/illustrations/fenny_mascot.dart';
import '../../child/games/game_templates.dart';
import '../widgets/parent_shell.dart';
import '../widgets/worksheet_preview_sheet.dart';

/// `/parent/generate` — 5-Step AI Content Generation Flow:
/// 1. Pick Grade, Subject, Lesson + Objectives Preview
/// 2. Customize Video style, Voice, Game type, Difficulty, Duration
/// 3. 5-stage Animated Vertical Stepper Generation Progress
/// 4. Review & Approve (3 preview tabs + scientific accuracy & age checklist)
/// 5. Success State -> "عرض في خريطة الطفل"
class ParentGenerateScreen extends StatefulWidget {
  const ParentGenerateScreen({super.key});

  @override
  State<ParentGenerateScreen> createState() => _ParentGenerateScreenState();
}

class _ParentGenerateScreenState extends State<ParentGenerateScreen> {
  int _step = 1; // 1..5

  // Step 1 selections
  String _selectedGrade = 'P1';
  late String _selectedWorldId;
  late String _selectedLessonId;

  // Step 2 options
  int _videoStyleIndex = 0; // 0: Cartoon Fenny, 1: 2D Illustrated
  int _voiceIndex = 0; // 0: Egyptian Arabic, 1: Simple MSA
  String _gameChoice = 'auto'; // 'auto' or GameTemplateType.name
  int _difficultyIndex = 1; // 0: Easy, 1: Medium, 2: Challenge
  int _durationMinutes = 8;

  // Step 3 progress stepper
  Timer? _genTimer;
  int _genStage = 0; // 0..4 active stage

  // Step 4 review & approve
  int _reviewTab = 0; // 0: Video, 1: Game, 2: Worksheet
  bool _checkedAccuracy = false;
  bool _checkedAgeAppropriate = false;

  @override
  void initState() {
    super.initState();
    final lessonId = context.read<FanoosAppState>().prefillGenerateLessonId;
    final lesson = EgyptianCurriculumData.lessonById(lessonId);
    _selectedWorldId = lesson.worldId;
    _selectedLessonId = lesson.id;
  }

  @override
  void dispose() {
    _genTimer?.cancel();
    super.dispose();
  }

  void _startGeneration() {
    _genTimer?.cancel();
    final appState = context.read<FanoosAppState>();
    appState.setCurriculumStatus(
      _selectedLessonId,
      CurriculumLessonStatus.pendingReview,
    );

    setState(() {
      _step = 3;
      _genStage = 0;
      _checkedAccuracy = false;
      _checkedAgeAppropriate = false;
    });

    _genTimer = Timer.periodic(const Duration(milliseconds: 550), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_genStage < 4) {
        setState(() => _genStage++);
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) setState(() => _step = 4);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final lesson = EgyptianCurriculumData.lessonById(_selectedLessonId);

    return ParentShell(
      routePath: FanoosRoutes.parentGenerate,
      titleAr: 'إنشاء درس ذكي',
      titleEn: 'AI Lesson Generator',
      backRoute: FanoosRoutes.parentOverview,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top step indicator (Steps 1-5)
          FanoosLinearProgress(
            progress: _step / 5.0,
            height: 8,
            fillColor: FanoosColors.primary,
            trackColor: FanoosColors.surfaceAlt,
          ),
          const SizedBox(height: 6),
          Text(
            isArabic ? 'الخطوة $_step من ٥' : 'Step $_step of 5',
            style: FanoosTypography.caption(
              isArabic: isArabic,
              size: 12,
              color: FanoosColors.primary,
            ),
          ),
          const SizedBox(height: 12),

          switch (_step) {
            1 => _buildStep1(isArabic, lesson),
            2 => _buildStep2(isArabic),
            3 => _buildStep3(isArabic),
            4 => _buildStep4(appState, isArabic, lesson),
            _ => _buildStep5(isArabic, lesson),
          },
        ],
      ),
    );
  }

  // ── STEP 1: Pick Grade, Subject, Lesson + Objectives Card ──
  Widget _buildStep1(bool isArabic, FanoosLessonItem lesson) {
    final grades = ['KG1', 'KG2', 'P1', 'P2', 'P3', 'P4', 'P5', 'P6'];
    final worldLessons =
        EgyptianCurriculumData.lessonsForWorld(_selectedWorldId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FanoosCard(
          padding: const EdgeInsets.all(16),
          shadows: FanoosShadows.softCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? '١. الصف والمادة والدرس' : '1. Grade, Subject & Lesson',
                style: FanoosTypography.parentHeading(
                  isArabic: isArabic,
                  size: 17,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'الصف الدراسي' : 'Grade',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: grades.map((g) {
                  return FanoosChip(
                    label: g,
                    isArabic: false,
                    selected: _selectedGrade == g,
                    onTap: () => setState(() => _selectedGrade = g),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'المادة' : 'Subject',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: FanoosColors.worlds.map((w) {
                  return FanoosChip(
                    label: isArabic ? w.nameAr : w.nameEn,
                    isArabic: isArabic,
                    color: w.main,
                    selected: _selectedWorldId == w.id,
                    onTap: () {
                      final list =
                          EgyptianCurriculumData.lessonsForWorld(w.id);
                      setState(() {
                        _selectedWorldId = w.id;
                        if (list.isNotEmpty) {
                          _selectedLessonId = list.first.id;
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'الدرس' : 'Lesson',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: worldLessons.map((l) {
                  return FanoosChip(
                    label: l.title(isArabic),
                    isArabic: isArabic,
                    selected: _selectedLessonId == l.id,
                    onTap: () => setState(() => _selectedLessonId = l.id),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Lesson Objectives Preview Card
        FanoosCard(
          color: FanoosColors.surfaceAlt,
          padding: const EdgeInsets.all(16),
          shadows: const [],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: FanoosColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'أهداف الدرس: ${lesson.titleAr}'
                          : 'Lesson Objectives: ${lesson.titleEn}',
                      style: FanoosTypography.parentHeading(
                        isArabic: isArabic,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final obj in (isArabic
                  ? [
                      '• فهم الفكرة الأساسية بمثال بصري بسيط',
                      '• حل ٥ تحديات تفاعلية بدون أخطاء',
                      '• تدريب عملي عبر ورقة عمل للطباعة',
                    ]
                  : [
                      '• Grasp the core concept with a visual story',
                      '• Complete 5 interactive challenges',
                      '• Reinforce with a printable A4 worksheet',
                    ]))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    obj,
                    style: FanoosTypography.parentBody(
                      isArabic: isArabic,
                      size: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FanoosButton(
          label: isArabic ? 'التالي: خيارات المحتوى' : 'Next: Content Options',
          isChildMode: false,
          isArabic: isArabic,
          onPressed: () => setState(() => _step = 2),
        ),
      ],
    );
  }

  // ── STEP 2: Video style, Voice, Game type, Difficulty, Duration ──
  Widget _buildStep2(bool isArabic) {
    final gameTypes = [
      ('auto', isArabic ? 'تلقائي (مقترح)' : 'Auto-pick'),
      for (final t in GameTemplateType.values
          .where((e) => e != GameTemplateType.toddlerAnimals))
        (t.name, t.title(isArabic)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FanoosCard(
          padding: const EdgeInsets.all(16),
          shadows: FanoosShadows.softCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? '٢. خصص الدرس لطفلك' : '2. Customize Lesson',
                style: FanoosTypography.parentHeading(
                  isArabic: isArabic,
                  size: 17,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'أسلوب الفيديو' : 'Video Style',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              FanoosTabs(
                tabs: isArabic
                    ? ['شخصيات كرتون', 'رسوم تعليمية']
                    : ['Cartoon Characters', '2D Illustrated'],
                selectedIndex: _videoStyleIndex,
                isArabic: isArabic,
                onChanged: (i) => setState(() => _videoStyleIndex = i),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'الصوت واللكنة' : 'Voice & Tone',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              FanoosTabs(
                tabs: isArabic
                    ? ['مصري ودود للأطفال', 'فصحى مبسطة']
                    : ['Egyptian Arabic', 'Simple Arabic'],
                selectedIndex: _voiceIndex,
                isArabic: isArabic,
                onChanged: (i) => setState(() => _voiceIndex = i),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'نوع اللعبة التفاعلية' : 'Game Type',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: gameTypes.map((g) {
                  return FanoosChip(
                    label: g.$2,
                    isArabic: isArabic,
                    selected: _gameChoice == g.$1,
                    onTap: () => setState(() => _gameChoice = g.$1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'صعوبة ورقة العمل' : 'Worksheet Difficulty',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              FanoosTabs(
                tabs: isArabic
                    ? ['سهل', 'متوسط', 'تحدي']
                    : ['Easy', 'Medium', 'Challenge'],
                selectedIndex: _difficultyIndex,
                isArabic: isArabic,
                onChanged: (i) => setState(() => _difficultyIndex = i),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'مدة الدرس' : 'Duration',
                style: FanoosTypography.caption(isArabic: isArabic, size: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [5, 8, 12].map((d) {
                  return FanoosChip(
                    label: isArabic ? '$d دقائق' : '${d}m',
                    isArabic: isArabic,
                    selected: _durationMinutes == d,
                    onTap: () => setState(() => _durationMinutes = d),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'رجوع' : 'Back',
                variant: FanoosButtonVariant.ghost,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () => setState(() => _step = 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FanoosButton(
                label: isArabic ? 'توليد الدرس الآن' : 'Generate Lesson',
                icon: Icons.auto_awesome_rounded,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: _startGeneration,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── STEP 3: 5-Stage Vertical Animated Stepper Generation Progress ──
  Widget _buildStep3(bool isArabic) {
    final stages = [
      (Icons.tune_rounded, isArabic ? 'تجهيز الدرس' : 'Preparing Lesson'),
      (Icons.movie_creation_rounded, isArabic ? 'تصميم الكرتون' : 'Designing Cartoon'),
      (Icons.sports_esports_rounded, isArabic ? 'بناء اللعبة التفاعلية' : 'Building Interactive Game'),
      (Icons.description_rounded, isArabic ? 'إنشاء ورقة التمارين' : 'Creating Worksheet'),
      (Icons.check_circle_rounded, isArabic ? 'جاهز للتعلم' : 'Ready to Learn'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FanoosCard(
          padding: const EdgeInsets.all(18),
          shadows: FanoosShadows.softCard,
          child: Column(
            children: [
              const FennyMascot(pose: FennyPose.thinking, size: 108),
              const SizedBox(height: 8),
              Text(
                isArabic
                    ? 'ممكن تقفل الشاشة وهنبلغك'
                    : "You can close this screen and we'll notify you",
                textAlign: TextAlign.center,
                style: FanoosTypography.parentBody(
                  isArabic: isArabic,
                  size: 14,
                  weight: FontWeight.w700,
                  color: FanoosColors.primary,
                ),
              ),
              const SizedBox(height: 18),
              for (int i = 0; i < stages.length; i++) ...[
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: i < _genStage
                            ? FanoosColors.success
                            : (i == _genStage
                                ? FanoosColors.primaryLight
                                : FanoosColors.parentBackground),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: i < _genStage
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 20,
                            )
                          : (i == _genStage
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: FanoosColors.primary,
                                  ),
                                )
                              : Icon(
                                  stages[i].$1,
                                  color: FanoosColors.mutedText,
                                  size: 18,
                                )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        stages[i].$2,
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 15,
                          weight: i <= _genStage
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: i < _genStage
                              ? FanoosColors.successDark
                              : (i == _genStage
                                  ? FanoosColors.primary
                                  : FanoosColors.mutedText),
                        ),
                      ),
                    ),
                  ],
                ),
                if (i < stages.length - 1)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsetsDirectional.only(
                        start: 18,
                        top: 2,
                        bottom: 2,
                      ),
                      width: 2,
                      height: 16,
                      color: i < _genStage
                          ? FanoosColors.success
                          : FanoosColors.border,
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        FanoosButton(
          label: isArabic ? 'تخطي للمراجعة' : 'Jump to Review',
          variant: FanoosButtonVariant.ghost,
          isChildMode: false,
          isArabic: isArabic,
          onPressed: () {
            _genTimer?.cancel();
            setState(() {
              _genStage = 4;
              _step = 4;
            });
          },
        ),
      ],
    );
  }

  // ── STEP 4: Review & Approve (3 tabs + safety checklist + Publish/Regen/Edit) ──
  Widget _buildStep4(
    FanoosAppState appState,
    bool isArabic,
    FanoosLessonItem lesson,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // AI-generated badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: FanoosColors.accentLight,
            borderRadius: FanoosRadii.chipBorderRadius,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                size: 18,
                color: FanoosColors.accentDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic
                      ? 'تم إنشاؤه بالذكاء الاصطناعي — يُراجع قبل النشر للطفل'
                      : 'AI-generated, reviewed before publishing to child',
                  style: FanoosTypography.caption(
                    isArabic: isArabic,
                    size: 12,
                    color: FanoosColors.accentDark,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        FanoosTabs(
          tabs: isArabic
              ? ['معاينة الفيديو', 'معاينة اللعبة', 'ورقة العمل']
              : ['Video', 'Game', 'Worksheet'],
          selectedIndex: _reviewTab,
          isArabic: isArabic,
          onChanged: (i) => setState(() => _reviewTab = i),
        ),
        const SizedBox(height: 12),

        FanoosCard(
          padding: const EdgeInsets.all(16),
          shadows: FanoosShadows.softCard,
          child: switch (_reviewTab) {
            0 => Column(
                children: [
                  const FennyMascot(pose: FennyPose.happy, size: 96),
                  const SizedBox(height: 8),
                  Text(
                    isArabic
                        ? 'فيديو كرتون: ${lesson.titleAr} ($_durationMinutes د)'
                        : 'Cartoon Video: ${lesson.titleEn} (${_durationMinutes}m)',
                    textAlign: TextAlign.center,
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 16,
                    ),
                  ),
                ],
              ),
            1 => Column(
                children: [
                  const Icon(
                    Icons.sports_esports_rounded,
                    color: FanoosColors.secondary,
                    size: 52,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isArabic
                        ? 'لعبة تفاعلية جاهزة من ٥ جولات بدون مؤقت ضاغط'
                        : '5-round interactive game ready (no stressful timer)',
                    textAlign: TextAlign.center,
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 16,
                    ),
                  ),
                ],
              ),
            _ => Column(
                children: [
                  Text(
                    isArabic
                        ? 'ورقة عمل A4 بـ ٤ تمارين للطباعة'
                        : 'A4 Printable Worksheet with 4 exercises',
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FanoosButton(
                    label: isArabic ? 'فتح معاينة A4' : 'Open A4 Preview',
                    variant: FanoosButtonVariant.secondary,
                    isChildMode: false,
                    isArabic: isArabic,
                    onPressed: () => showA4WorksheetSheet(
                      context,
                      lessonTitle: lesson.title(isArabic),
                      isArabic: isArabic,
                    ),
                  ),
                ],
              ),
          },
        ),
        const SizedBox(height: 12),

        // Review Checklist
        FanoosCard(
          padding: const EdgeInsets.all(14),
          shadows: FanoosShadows.softCard,
          child: Column(
            children: [
              _ChecklistRow(
                label: isArabic
                    ? 'تمت مراجعة الدقة العلمية'
                    : 'Scientific accuracy reviewed',
                checked: _checkedAccuracy,
                isArabic: isArabic,
                onTap: () =>
                    setState(() => _checkedAccuracy = !_checkedAccuracy),
              ),
              const SizedBox(height: 8),
              _ChecklistRow(
                label: isArabic
                    ? 'مناسب لعمر الطفل'
                    : 'Age-appropriate for child',
                checked: _checkedAgeAppropriate,
                isArabic: isArabic,
                onTap: () => setState(
                  () => _checkedAgeAppropriate = !_checkedAgeAppropriate,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        FanoosButton(
          label: isArabic ? 'نشر للطفل' : 'Publish to Child',
          icon: Icons.publish_rounded,
          isChildMode: false,
          isArabic: isArabic,
          onPressed: () {
            if (!_checkedAccuracy || !_checkedAgeAppropriate) {
              showFanoosToast(
                context,
                message: isArabic
                    ? 'من فضلك علّم على قائمتي المراجعة الأول'
                    : 'Please check both review items first',
                isArabic: isArabic,
                type: FanoosToastType.error,
              );
              return;
            }
            appState.setCurriculumStatus(
              lesson.id,
              CurriculumLessonStatus.generated,
            );
            setState(() => _step = 5);
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'إعادة إنشاء' : 'Regenerate',
                variant: FanoosButtonVariant.ghost,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: _startGeneration,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'تعديل' : 'Edit',
                variant: FanoosButtonVariant.ghost,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () => setState(() => _step = 2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── STEP 5: Published Success State -> "عرض في خريطة الطفل" ──
  Widget _buildStep5(bool isArabic, FanoosLessonItem lesson) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FanoosSuccessState(
          isArabic: isArabic,
          title: isArabic ? 'تم نشر الدرس للطفل!' : 'Lesson Published!',
          subtitle: isArabic
              ? 'الدرس "${lesson.titleAr}" بقى متاح الآن في خريطة طفلك.'
              : '"${lesson.titleEn}" is now live on your child\'s map.',
          stars: 3,
          xpEarned: 50,
          ctaLabel: isArabic ? 'عرض في خريطة الطفل' : 'View on Child Map',
          onCta: () => FanoosRouter.go(
            context,
            FanoosRoutes.childWorld(lesson.worldId),
          ),
        ),
        const SizedBox(height: 12),
        FanoosButton(
          label: isArabic ? 'عرض التقارير' : 'Reports',
          icon: Icons.analytics_outlined,
          isChildMode: false,
          variant: FanoosButtonVariant.secondary,
          isArabic: isArabic,
          onPressed: () => FanoosRouter.go(
            context,
            FanoosRoutes.parentReports,
          ),
        ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.label,
    required this.checked,
    required this.isArabic,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: FanoosSizes.parentMinTouch),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: checked ? FanoosColors.success : FanoosColors.surface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: checked ? FanoosColors.success : FanoosColors.border,
                  width: 2,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 17,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: FanoosTypography.parentBody(
                  isArabic: isArabic,
                  size: 14,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
