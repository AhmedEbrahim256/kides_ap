import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_state.dart';
import '../../../app/router.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';
import '../../core/components/fanoos_buttons.dart';
import '../../core/components/fanoos_cards.dart';
import '../../core/components/fanoos_feedback.dart';
import '../../core/components/fanoos_indicators.dart';
import '../../core/components/fanoos_inputs.dart';
import '../../core/components/fanoos_nav_bars.dart';
import '../../core/components/fanoos_overlays.dart';
import '../../core/illustrations/animal_avatars.dart';
import '../../core/illustrations/fanoos_logo.dart';
import '../../core/illustrations/fenny_mascot.dart';
import '../../core/illustrations/scenic_background.dart';

/// Complete interactive Design System & Component Showcase (/design-system).
class DesignSystemScreen extends StatefulWidget {
  const DesignSystemScreen({super.key});

  @override
  State<DesignSystemScreen> createState() => _DesignSystemScreenState();
}

class _DesignSystemScreenState extends State<DesignSystemScreen> {
  FennyPose _selectedPose = FennyPose.happy;
  int _stars = 3;
  int _childNavIndex = 0;
  int _parentNavIndex = 0;
  int _selectedTabIndex = 0;
  int _selectedChipIndex = 0;
  bool _toggleValue = true;
  double _sliderValue = 45;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    return Scaffold(
      body: FanoosScenicBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card with Logo + Language Toggle + Launch Prototype
                      FanoosCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const FanoosLogo(
                                  size: 46,
                                  showWordmark: true,
                                  showEnglishSubtitle: true,
                                ),
                                const Spacer(),
                                FanoosChip(
                                  label: isArabic ? 'EN' : 'عربي',
                                  isArabic: isArabic,
                                  selected: true,
                                  icon: Icons.translate_rounded,
                                  onTap: appState.toggleLanguage,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isArabic
                                  ? 'نظام التصميم والمكونات'
                                  : 'Design System & UI Kit',
                              style: FanoosTypography.childHeading(
                                isArabic: isArabic,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isArabic
                                  ? 'نسخة تفاعلية 390×844 — كل المكونات والـ ٢٨ شاشة جاهزة.'
                                  : 'Interactive 390×844 prototype — all shared components & 28 routes.',
                              style: FanoosTypography.parentBody(
                                isArabic: isArabic,
                                color: FanoosColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FanoosButton(
                              label: isArabic
                                  ? 'ابدأ التطبيق (/splash)'
                                  : 'Launch App (/splash)',
                              icon: Icons.rocket_launch_rounded,
                              isArabic: isArabic,
                              onPressed: () =>
                                  FanoosRouter.go(context, FanoosRoutes.splash),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: FanoosButton(
                                    label: isArabic
                                        ? 'بيت الطفل'
                                        : 'Child Home',
                                    variant: FanoosButtonVariant.secondary,
                                    isChildMode: false,
                                    isArabic: isArabic,
                                    onPressed: () => FanoosRouter.go(
                                      context,
                                      FanoosRoutes.childHome,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FanoosButton(
                                    label: isArabic
                                        ? 'ولي الأمر'
                                        : 'Parent Gate',
                                    variant: FanoosButtonVariant.ghost,
                                    isChildMode: false,
                                    isArabic: isArabic,
                                    onPressed: () => showParentGateDialog(
                                      context,
                                      isArabic: isArabic,
                                      onVerified: () => FanoosRouter.go(
                                        context,
                                        FanoosRoutes.parentOverview,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 1. Colors & Worlds
                      _SectionHeader(
                        title: isArabic
                            ? '١. الألوان وعوالم المنهج'
                            : '1. Colors & World Palettes',
                        isArabic: isArabic,
                      ),
                      _buildColorPaletteCard(isArabic),
                      const SizedBox(height: 22),

                      // 2. Typography & Radii
                      _SectionHeader(
                        title: isArabic
                            ? '٢. الخطوط (Cairo + Nunito)'
                            : '2. Typography & Shape Tokens',
                        isArabic: isArabic,
                      ),
                      _buildTypographyCard(isArabic),
                      const SizedBox(height: 22),

                      // 3. Mascot: Fenny 6 Poses
                      _SectionHeader(
                        title: isArabic
                            ? '٣. الشخصية: فِنّي (٦ وضعيات)'
                            : '3. Mascot: Fenny (6 Poses)',
                        isArabic: isArabic,
                      ),
                      _buildMascotCard(isArabic),
                      const SizedBox(height: 22),

                      // 4. Buttons
                      _SectionHeader(
                        title: isArabic
                            ? '٤. الأزرار (طفل ثلاثي الأبعاد / ولي أمر)'
                            : '4. Buttons (Child 3D & Parent)',
                        isArabic: isArabic,
                      ),
                      _buildButtonsCard(isArabic),
                      const SizedBox(height: 22),

                      // 5. Progress, Stars, Chips & Lesson Nodes
                      _SectionHeader(
                        title: isArabic
                            ? '٥. التقدم والنجوم وعُقد الدروس'
                            : '5. Progress, Stars, Chips & Nodes',
                        isArabic: isArabic,
                      ),
                      _buildIndicatorsCard(isArabic),
                      const SizedBox(height: 22),

                      // 6. Cards
                      _SectionHeader(
                        title: isArabic
                            ? '٦. البطاقات (عالم / درس / إحصائية / تقرير)'
                            : '6. Cards (World, Lesson, Stat, Report)',
                        isArabic: isArabic,
                      ),
                      _buildCardsShowcase(isArabic),
                      const SizedBox(height: 22),

                      // 7. 12 Animal Avatars
                      _SectionHeader(
                        title: isArabic
                            ? '٧. ١٢ شخصية حيوانات (Avatar Picker)'
                            : '7. 12 Animal Avatars Picker',
                        isArabic: isArabic,
                      ),
                      FanoosCard(
                        child: FanoosAvatarPicker(
                          selected: appState.selectedAvatar,
                          onSelected: appState.selectAvatar,
                          isArabic: isArabic,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 8. Inputs, Toggle, Slider, Tabs & Chips
                      _SectionHeader(
                        title: isArabic
                            ? '٨. حقول الإدخال وعناصر التحكم'
                            : '8. Inputs, Toggle, Slider, Tabs & Chips',
                        isArabic: isArabic,
                      ),
                      _buildInputsCard(isArabic),
                      const SizedBox(height: 22),

                      // 9. Navigation Bars
                      _SectionHeader(
                        title: isArabic
                            ? '٩. أشرطة التنقل السفلية'
                            : '9. Child & Parent Bottom Navs',
                        isArabic: isArabic,
                      ),
                      _buildNavBarsShowcase(isArabic),
                      const SizedBox(height: 22),

                      // 10. Modals, Sheets, Parent Gate & Feedback States
                      _SectionHeader(
                        title: isArabic
                            ? '١٠. النوافذ والحالات التفاعلية'
                            : '10. Overlays & Feedback States',
                        isArabic: isArabic,
                      ),
                      _buildOverlaysAndFeedback(isArabic),
                      const SizedBox(height: 22),

                      // 11. Complete Routing Skeleton Explorer
                      _SectionHeader(
                        title: isArabic
                            ? '١١. خريطة الـ ٢٨ مسار (Routing Skeleton)'
                            : '11. All 28 Connected Routes',
                        isArabic: isArabic,
                      ),
                      _buildRouteExplorer(isArabic),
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

  Widget _buildColorPaletteCard(bool isArabic) {
    final swatches = [
      ('Primary', FanoosColors.primary),
      ('Secondary', FanoosColors.secondary),
      ('Accent', FanoosColors.accent),
      ('Background', FanoosColors.background),
      ('Surface-alt', FanoosColors.surfaceAlt),
      ('Text', FanoosColors.text),
      ('Success', FanoosColors.success),
      ('Soft-error', FanoosColors.softError),
      ('Muted', FanoosColors.mutedText),
    ];

    return FanoosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: swatches.map((item) {
              final (name, color) = item;
              final hex =
                  '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
              return SizedBox(
                width: 98,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: FanoosColors.border),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: FanoosTypography.caption(
                        isArabic: false,
                        size: 12,
                        color: FanoosColors.text,
                      ),
                    ),
                    Text(
                      hex,
                      style: FanoosTypography.numeric(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FanoosColors.mutedText,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const Divider(height: 28),
          Text(
            isArabic ? 'ألوان العوالم (أساسي / داكن / فاتح)' : 'World Tints (Main / Dark / Light)',
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ...FanoosColors.worlds.map((w) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isArabic ? w.nameAr : w.nameEn,
                      style: FanoosTypography.parentBody(
                        isArabic: isArabic,
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _MiniSwatch(color: w.lighter),
                  const SizedBox(width: 6),
                  _MiniSwatch(color: w.main),
                  const SizedBox(width: 6),
                  _MiniSwatch(color: w.darker),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTypographyCard(bool isArabic) {
    return FanoosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'عنوان الطفل (٣٦px)' : 'Child Hero (36px)',
            style: FanoosTypography.childHero(isArabic: isArabic),
          ),
          const SizedBox(height: 6),
          Text(
            isArabic ? 'عنوان قسم الطفل (٢٨px)' : 'Child Heading (28px)',
            style: FanoosTypography.childHeading(isArabic: isArabic),
          ),
          const SizedBox(height: 6),
          Text(
            isArabic
                ? 'نص الطفل لا يقل عن ٢٠px — يلا نلعب يا بطل!'
                : 'Child body min 20px — Let us learn and play!',
            style: FanoosTypography.childBody(isArabic: isArabic),
          ),
          const Divider(height: 24),
          Text(
            isArabic ? 'عنوان ولي الأمر (٢٢px)' : 'Parent Heading (22px)',
            style: FanoosTypography.parentHeading(isArabic: isArabic),
          ),
          const SizedBox(height: 4),
          Text(
            isArabic
                ? 'نص ولي الأمر (١٥px) لمتابعة التقدم والأداء الأسبوعي بوضوح.'
                : 'Parent body copy (14-16px) for clean progress summaries.',
            style: FanoosTypography.parentBody(isArabic: isArabic),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FanoosChip(label: 'Card: 28px', isArabic: false),
              FanoosChip(label: 'Child Btn: 20px', isArabic: false),
              FanoosChip(label: 'Parent Btn: 12px', isArabic: false),
              FanoosChip(label: 'Chip: 999px', isArabic: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMascotCard(bool isArabic) {
    return FanoosCard(
      child: Column(
        children: [
          MascotSpeechBubble(
            pose: _selectedPose,
            isArabic: isArabic,
            message: isArabic
                ? 'أنا فِنّي (${_selectedPose.label(true)}) — دوس على أي وضعية تحت!'
                : "I'm Fenny (${_selectedPose.label(false)}) — tap any pose below!",
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: FennyPose.values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final pose = FennyPose.values[index];
              final selected = pose == _selectedPose;
              return InkWell(
                onTap: () => setState(() => _selectedPose = pose),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selected
                        ? FanoosColors.primaryLight
                        : FanoosColors.background,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? FanoosColors.primary
                          : FanoosColors.border,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FennyMascot(pose: pose, size: 68),
                      const SizedBox(height: 4),
                      Text(
                        pose.label(isArabic),
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                          color: selected
                              ? FanoosColors.primary
                              : FanoosColors.text,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildButtonsCard(bool isArabic) {
    return FanoosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FanoosButton(
            label: isArabic ? 'يلا نلعب! (Primary 64px)' : "Let's Play! (Primary 64px)",
            isArabic: isArabic,
            icon: Icons.play_arrow_rounded,
            onPressed: () => showFanoosToast(
              context,
              message: isArabic ? 'برافو عليك!' : 'Awesome!',
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: 6),
          FanoosButton(
            label: isArabic ? 'كمل الدرس (Secondary)' : 'Continue (Secondary)',
            variant: FanoosButtonVariant.secondary,
            isArabic: isArabic,
            onPressed: () => showFanoosToast(
              context,
              message: isArabic ? 'كمل الدرس!' : 'Continue pressed!',
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: 6),
          FanoosButton(
            label: isArabic ? 'تخطي مؤقتاً (Ghost)' : 'Skip for now (Ghost)',
            variant: FanoosButtonVariant.ghost,
            isArabic: isArabic,
            onPressed: () => showFanoosToast(
              context,
              message: isArabic ? 'تم التخطي مؤقتاً' : 'Skipped for now',
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: 6),
          FanoosButton(
            label: isArabic ? 'مقفول دلوقتي (Disabled)' : 'Locked (Disabled)',
            variant: FanoosButtonVariant.disabled,
            isArabic: isArabic,
            onPressed: null,
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: FanoosButton(
                  label: isArabic ? 'زر ولي الأمر' : 'Parent Primary',
                  isChildMode: false,
                  isArabic: isArabic,
                  onPressed: () => showFanoosToast(
                    context,
                    message: isArabic ? 'زر ولي الأمر' : 'Parent primary pressed',
                    isArabic: isArabic,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FanoosIconButton(
                icon: Icons.volume_up_rounded,
                tooltip: isArabic ? 'تشغيل الصوت' : 'Play audio',
                backgroundColor: FanoosColors.accentLight,
                iconColor: FanoosColors.accentDark,
                badgeText: '3',
                onPressed: () => showFanoosToast(
                  context,
                  message: isArabic ? 'تشغيل الصوت' : 'Audio played',
                  isArabic: isArabic,
                ),
              ),
              const SizedBox(width: 8),
              FanoosIconButton(
                icon: Icons.tune_rounded,
                tooltip: isArabic ? 'تعديل الخيارات' : 'Tune options',
                isChildMode: false,
                backgroundColor: FanoosColors.surfaceAlt,
                iconColor: FanoosColors.primary,
                onPressed: () => showFanoosToast(
                  context,
                  message: isArabic ? 'تم فتح الإعدادات' : 'Options opened',
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorsCard(bool isArabic) {
    return FanoosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const FanoosXpChip(xp: 240),
              FanoosStreakChip(days: 5, isArabic: isArabic),
              FanoosStarRating(
                stars: _stars,
                onChanged: (v) => setState(() => _stars = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const FanoosLinearProgress(progress: 0.68),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              FanoosRingProgress(progress: 0.75, fillColor: FanoosColors.primary),
              FanoosRingProgress(progress: 0.45, fillColor: FanoosColors.secondary),
              FanoosRingProgress(progress: 0.90, fillColor: FanoosColors.accent),
            ],
          ),
          const Divider(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              FanoosLessonNode(
                title: isArabic ? 'مكتمل' : 'Completed',
                state: LessonNodeState.completed,
                stars: 3,
                world: FanoosColors.mathKingdom,
                isArabic: isArabic,
                onTap: () => showFanoosToast(
                  context,
                  message: isArabic ? 'درس مكتمل بـ ٣ نجوم!' : 'Completed 3 stars!',
                  isArabic: isArabic,
                ),
              ),
              FanoosLessonNode(
                title: isArabic ? 'الحالي' : 'Current',
                state: LessonNodeState.current,
                world: FanoosColors.mathKingdom,
                isArabic: isArabic,
                onTap: () => showFanoosToast(
                  context,
                  message: isArabic ? 'الدرس الحالي!' : 'Current lesson!',
                  isArabic: isArabic,
                ),
              ),
              FanoosLessonNode(
                title: isArabic ? 'متاح' : 'Available',
                state: LessonNodeState.available,
                world: FanoosColors.sciencePlanet,
                isArabic: isArabic,
                onTap: () => showFanoosToast(
                  context,
                  message: isArabic ? 'الدرس متاح للبدء!' : 'Lesson available!',
                  isArabic: isArabic,
                ),
              ),
              FanoosLessonNode(
                title: isArabic ? 'مقفول' : 'Locked',
                state: LessonNodeState.locked,
                world: FanoosColors.mathKingdom,
                isArabic: isArabic,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardsShowcase(bool isArabic) {
    return Column(
      children: [
        FanoosWorldCard(
          world: FanoosColors.mathKingdom,
          isArabic: isArabic,
          progress: 0.65,
          completedLessons: 13,
          totalLessons: 20,
          icon: Icons.calculate_rounded,
          onTap: () => FanoosRouter.go(context, FanoosRoutes.childWorld('math')),
        ),
        const SizedBox(height: 12),
        FanoosLessonCard(
          title: isArabic ? 'مغامرة جدول الضرب' : 'Multiplication Adventure',
          subtitle: isArabic ? 'فيديو كرتون + لعبة تفاعلية' : 'Cartoon + Mini Game',
          world: FanoosColors.sciencePlanet,
          isArabic: isArabic,
          stars: 3,
          onTap: () =>
              FanoosRouter.go(context, FanoosRoutes.childLesson('math-2')),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FanoosStatCard(
                label: isArabic ? 'وقت التعلم' : 'Study Time',
                value: '42m',
                icon: Icons.schedule_rounded,
                isArabic: isArabic,
                trendLabel: '+15%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FanoosStatCard(
                label: isArabic ? 'دقة الإجابات' : 'Accuracy',
                value: '91%',
                icon: Icons.verified_rounded,
                isArabic: isArabic,
                color: FanoosColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FanoosReportCard(
          title: isArabic ? 'تقرير حديقة العربي' : 'Arabic Garden Report',
          summary: isArabic
              ? 'أتقن الطفل قراءة القصص القصيرة بنسبة ٨٥٪ هذا الأسبوع.'
              : 'Mastered short story comprehension with 85% accuracy this week.',
          masteryPercent: 0.85,
          world: FanoosColors.arabicGarden,
          isArabic: isArabic,
          actionLabel: isArabic ? 'عرض التفاصيل' : 'View Report',
          onAction: () => FanoosRouter.go(context, FanoosRoutes.parentReports),
        ),
      ],
    );
  }

  Widget _buildInputsCard(bool isArabic) {
    final tabLabels = isArabic
        ? ['فيديوهات', 'ألعاب', 'أوراق عمل']
        : ['Videos', 'Games', 'Worksheets'];
    final chipLabels = isArabic
        ? ['الكل', 'حساب', 'علوم', 'عربي']
        : ['All', 'Math', 'Science', 'Arabic'];

    return FanoosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FanoosTextField(
            isArabic: isArabic,
            label: isArabic ? 'اسم البطل' : 'Hero Name',
            hintText: isArabic ? 'اكتب الاسم هنا' : 'Type name here',
            prefixIcon: Icons.face_rounded,
          ),
          const SizedBox(height: 14),
          FanoosPasswordField(
            isArabic: isArabic,
            label: isArabic ? 'كلمة السر' : 'Password',
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'رمز التحقق (OTP)' : 'OTP Input',
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 14,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const FanoosOtpField(length: 4),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'التنبيهات الصوتية' : 'Sound Effects',
                style: FanoosTypography.parentBody(
                  isArabic: isArabic,
                  weight: FontWeight.w700,
                ),
              ),
              FanoosToggle(
                value: _toggleValue,
                onChanged: (v) => setState(() => _toggleValue = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FanoosSlider(
            value: _sliderValue,
            min: 15,
            max: 120,
            divisions: 7,
            isArabic: isArabic,
            valueLabel: isArabic
                ? '${_sliderValue.round()} دقيقة'
                : '${_sliderValue.round()} min',
            onChanged: (v) => setState(() => _sliderValue = v),
          ),
          const SizedBox(height: 12),
          FanoosTabs(
            tabs: tabLabels,
            selectedIndex: _selectedTabIndex,
            onChanged: (i) => setState(() => _selectedTabIndex = i),
            isArabic: isArabic,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(chipLabels.length, (i) {
              return FanoosChip(
                label: chipLabels[i],
                isArabic: isArabic,
                selected: _selectedChipIndex == i,
                onTap: () => setState(() => _selectedChipIndex = i),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildNavBarsShowcase(bool isArabic) {
    return Column(
      children: [
        FanoosChildBottomNav(
          currentIndex: _childNavIndex,
          onTap: (i) => setState(() => _childNavIndex = i),
          isArabic: isArabic,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: FanoosParentBottomNav(
            currentIndex: _parentNavIndex,
            onTap: (i) => setState(() => _parentNavIndex = i),
            isArabic: isArabic,
          ),
        ),
      ],
    );
  }

  Widget _buildOverlaysAndFeedback(bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FanoosCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: FanoosButton(
                      label: isArabic ? 'نافذة حوار' : 'Modal Dialog',
                      isChildMode: false,
                      isArabic: isArabic,
                      onPressed: () => showFanoosModalDialog(
                        context,
                        title: isArabic ? 'مغامرة جديدة!' : 'New Adventure!',
                        body: isArabic
                            ? 'جاهز تكمل رحلتك مع فِنّي النهارده؟'
                            : 'Ready to continue your journey with Fenny?',
                        isArabic: isArabic,
                        primaryLabel: isArabic ? 'يلا بينا!' : "Let's Go!",
                        secondaryLabel: isArabic ? 'بعدين' : 'Later',
                        onPrimary: () {},
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FanoosButton(
                      label: isArabic ? 'قائمة سفلية' : 'Bottom Sheet',
                      variant: FanoosButtonVariant.secondary,
                      isChildMode: false,
                      isArabic: isArabic,
                      onPressed: () => showFanoosBottomSheet(
                        context,
                        title: isArabic ? 'اختيارات سريعة' : 'Quick Actions',
                        isArabic: isArabic,
                        child: FanoosButton(
                          label: isArabic ? 'حسناً' : 'Done',
                          isChildMode: false,
                          isArabic: isArabic,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FanoosButton(
                      label: isArabic ? 'بوابة ولي الأمر' : 'Parent Gate',
                      variant: FanoosButtonVariant.ghost,
                      isChildMode: false,
                      isArabic: isArabic,
                      onPressed: () => showParentGateDialog(
                        context,
                        isArabic: isArabic,
                        onVerified: () => showFanoosToast(
                          context,
                          message: isArabic
                              ? 'تم التحقق بنجاح!'
                              : 'Parent verified!',
                          isArabic: isArabic,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FanoosButton(
                      label: isArabic ? 'إشعار Toast' : 'Show Toast',
                      color: FanoosColors.accent,
                      isChildMode: false,
                      isArabic: isArabic,
                      onPressed: () => showFanoosToast(
                        context,
                        message: isArabic
                            ? 'برافو عليك! كسبت +٥٠ نقطة'
                            : 'Awesome! +50 XP earned',
                        isArabic: isArabic,
                        type: FanoosToastType.reward,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FanoosToastBanner(
          message: isArabic
              ? 'برافو عليك! فتحت شارة جديدة'
              : 'Awesome! New badge unlocked',
          isArabic: isArabic,
          type: FanoosToastType.success,
        ),
        const SizedBox(height: 12),
        const FanoosLoadingSkeleton(rows: 2),
        const SizedBox(height: 12),
        FanoosEmptyState(
          title: isArabic ? 'مفيش دروس محفوظة لسه' : 'No saved lessons yet',
          subtitle: isArabic
              ? 'استكشف العوالم وابدأ أول درس مع فِنّي!'
              : 'Explore the worlds and start your first lesson!',
          isArabic: isArabic,
          ctaLabel: isArabic ? 'استكشف الآن' : 'Explore Now',
          onCta: () => FanoosRouter.go(context, FanoosRoutes.childExplore),
        ),
        const SizedBox(height: 12),
        FanoosSuccessState(
          isArabic: isArabic,
          ctaLabel: isArabic ? 'الدرس التالي' : 'Next Lesson',
          onCta: () => FanoosRouter.go(context, FanoosRoutes.childHome),
        ),
        const SizedBox(height: 12),
        FanoosErrorState(
          isArabic: isArabic,
          onRetry: () => showFanoosToast(
            context,
            message: isArabic ? 'جاري إعادة المحاولة...' : 'Retrying...',
            isArabic: isArabic,
          ),
        ),
      ],
    );
  }

  Widget _buildRouteExplorer(bool isArabic) {
    return FanoosCard(
      shadows: FanoosShadows.softCard,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: FanoosRoutes.allSamplePaths.map((path) {
          return FanoosChip(
            label: path,
            isArabic: false,
            selected: path == FanoosRoutes.designSystem,
            onTap: () => FanoosRouter.go(context, path),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isArabic,
  });

  final String title;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: FanoosTypography.parentHeading(
          isArabic: isArabic,
          size: 20,
          color: FanoosColors.primary,
        ),
      ),
    );
  }
}

class _MiniSwatch extends StatelessWidget {
  const _MiniSwatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FanoosColors.border),
      ),
    );
  }
}
