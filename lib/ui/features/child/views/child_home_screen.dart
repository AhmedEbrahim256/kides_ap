import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/animal_avatars.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/world_illustrations.dart';

/// `/child/home` — Adapts across Toddler (1-3), Preschool (4-5), and Primary (6-12) modes.
class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  String _selectedSubjectId = 'all';

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    if (target != FanoosRoutes.childHome) {
      FanoosRouter.go(context, target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    if (appState.isToddlerMode) {
      return _buildToddlerHome(context, appState, isArabic);
    }

    return _buildStandardOrPrimaryHome(
      context,
      appState,
      isArabic,
      isPrimaryMode: appState.isPrimaryMode,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TODDLER MODE (Age 1-3): Audio-first, almost no text, 4 giant picture buttons,
  // icon-only bottom nav, and corner lock icon for parents.
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildToddlerHome(
    BuildContext context,
    FanoosAppState appState,
    bool isArabic,
  ) {
    final tiles = [
      (
        color: FanoosColors.primary,
        svg: _toddlerCartoonsSvg,
        route: FanoosRoutes.childWatch('arabic-alef'),
      ),
      (
        color: FanoosColors.secondary,
        svg: _toddlerSongsSvg,
        route: FanoosRoutes.childWatch('math-numbers-1-10'),
      ),
      (
        color: FanoosColors.accent,
        svg: _toddlerAnimalsSvg,
        route: FanoosRoutes.childGame('toddler-animals'),
      ),
      (
        color: FanoosColors.englishAdventure.main,
        svg: _toddlerColorsSvg,
        route: FanoosRoutes.childGame('english-colors'),
      ),
    ];

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.accent,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top bar: Avatar + Audio-First Big Speaker + Parent Lock Icon
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => FanoosRouter.go(
                        context,
                        FanoosRoutes.childProfile,
                      ),
                      child: AnimalAvatarView(
                        avatar: appState.selectedAvatar,
                        size: 56,
                        selected: true,
                      ),
                    ),
                    const Spacer(),
                    FanoosIconButton(
                      icon: Icons.volume_up_rounded,
                      backgroundColor: FanoosColors.accent,
                      iconColor: FanoosColors.text,
                      tooltip: isArabic ? 'اسمع' : 'Listen',
                      onPressed: () => showFanoosToast(
                        context,
                        message: isArabic ? 'يلا نلعب!' : "Let's play!",
                        isArabic: isArabic,
                        type: FanoosToastType.reward,
                      ),
                    ),
                    const SizedBox(width: 10),
                    FanoosIconButton(
                      icon: Icons.lock_rounded,
                      backgroundColor: FanoosColors.surface,
                      iconColor: FanoosColors.primary,
                      tooltip: isArabic ? 'اسأل ماما أو بابا' : 'Ask a parent',
                      onPressed: () => showParentGateDialog(
                        context,
                        isArabic: isArabic,
                        onVerified: () => FanoosRouter.go(
                          context,
                          FanoosRoutes.parentOverview,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const FennyMascot(pose: FennyPose.waving, size: 120),
              const SizedBox(height: 10),

              // 4 Giant Picture Buttons (Cartoons / Songs / Animals / Colors)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.94,
                    children: tiles.map((tile) {
                      final dark = FanoosColors.darkerTint(tile.color);
                      return GestureDetector(
                        onTap: () => FanoosRouter.go(context, tile.route),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: tile.color,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: FanoosShadows.chunky3D(dark),
                          ),
                          child: Center(
                            child: SvgPicture.string(
                              tile.svg,
                              width: 100,
                              height: 100,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // No bottom nav text in Toddler Mode!
              FanoosChildBottomNav(
                currentIndex: 0,
                isArabic: isArabic,
                showLabels: false,
                onTap: (i) => _onNavTap(context, i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PRESCHOOL (4-5) & PRIMARY (6-12) HOME
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStandardOrPrimaryHome(
    BuildContext context,
    FanoosAppState appState,
    bool isArabic, {
    required bool isPrimaryMode,
  }) {
    final continueLesson =
        EgyptianCurriculumData.lessonById(appState.continueLessonId);
    final continueProgress = appState.lessonProgress(continueLesson.id);

    final recommendedLesson =
        EgyptianCurriculumData.lessonById('science-five-senses');

    final subjectTabs = [
      ('all', isArabic ? 'الكل' : 'All'),
      ('math', isArabic ? 'حساب' : 'Math'),
      ('science', isArabic ? 'علوم' : 'Science'),
      ('arabic', isArabic ? 'عربي' : 'Arabic'),
      ('english', isArabic ? 'إنجليزي' : 'English'),
      ('discovery', isArabic ? 'اكتشاف' : 'Discovery'),
    ];

    final filteredLessons = _selectedSubjectId == 'all'
        ? EgyptianCurriculumData.allLessons.take(4).toList()
        : EgyptianCurriculumData.lessonsForWorld(_selectedSubjectId);

    return Scaffold(
      body: FanoosScenicBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top header: Avatar + Greeting + Parent Gate + Chips
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => FanoosRouter.go(
                            context,
                            FanoosRoutes.childProfile,
                          ),
                          child: AnimalAvatarView(
                            avatar: appState.selectedAvatar,
                            size: 56,
                            selected: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isArabic
                                ? 'صباح الخير يا ${appState.childName}!'
                                : 'Good morning, ${appState.childName}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FanoosTypography.childHeading(
                              isArabic: isArabic,
                              size: 28,
                            ),
                          ),
                        ),
                        FanoosIconButton(
                          icon: Icons.shield_rounded,
                          isChildMode: false,
                          tooltip: isArabic ? 'بوابة الأهل' : 'Parent Gate',
                          backgroundColor: FanoosColors.primaryLight,
                          iconColor: FanoosColors.primary,
                          onPressed: () => showParentGateDialog(
                            context,
                            isArabic: isArabic,
                            onVerified: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.parentOverview,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: FanoosColors.primaryLight,
                            borderRadius: FanoosRadii.chipBorderRadius,
                            border: Border.all(
                              color:
                                  FanoosColors.primary.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                size: 18,
                                color: FanoosColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isArabic
                                    ? 'المستوى ${appState.levelNumber}'
                                    : 'Level ${appState.levelNumber}',
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 13,
                                  color: FanoosColors.primaryDark,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FanoosStreakChip(
                          days: appState.streakDays,
                          isArabic: isArabic,
                          compact: true,
                        ),
                        FanoosXpChip(xp: appState.xp, compact: true),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Primary Mode Weekly Goal Card
                      if (isPrimaryMode) ...[
                        FanoosCard(
                          color: FanoosColors.surface,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const FanoosRingProgress(
                                progress: 0.8,
                                size: 54,
                                strokeWidth: 6,
                                fillColor: FanoosColors.success,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic
                                          ? 'الهدف الأسبوعي'
                                          : 'Weekly Goal',
                                      style: FanoosTypography.parentHeading(
                                        isArabic: isArabic,
                                        size: 16,
                                      ),
                                    ),
                                    Text(
                                      isArabic
                                          ? '٤ من ٥ دروس هذا الأسبوع'
                                          : '4 of 5 lessons this week',
                                      style: FanoosTypography.parentBody(
                                        isArabic: isArabic,
                                        size: 14,
                                        color: FanoosColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.emoji_events_rounded,
                                color: FanoosColors.accent,
                                size: 28,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Fenny speech bubble
                      MascotSpeechBubble(
                        pose: FennyPose.happy,
                        isArabic: isArabic,
                        mascotSize: isPrimaryMode ? 76 : 88,
                        message: isArabic
                            ? 'النهاردة نتعلم الأرقام؟'
                            : 'Shall we learn numbers today?',
                      ),
                      const SizedBox(height: 16),

                      // Primary Mode Subject Filter Tabs + Compact Cards
                      if (isPrimaryMode) ...[
                        SizedBox(
                          height: 46,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: subjectTabs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final (id, label) = subjectTabs[i];
                              return FanoosChip(
                                label: label,
                                isArabic: isArabic,
                                selected: _selectedSubjectId == id,
                                onTap: () =>
                                    setState(() => _selectedSubjectId = id),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...filteredLessons.map((lesson) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: FanoosLessonCard(
                              title: lesson.title(isArabic),
                              subtitle: lesson.subtitle(isArabic),
                              world: lesson.world,
                              isArabic: isArabic,
                              stars: lesson.seedStars,
                              durationMinutes: lesson.durationMinutes,
                              onTap: () => FanoosRouter.go(
                                context,
                                FanoosRoutes.childLesson(lesson.id),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                      ],

                      // "كمّل من وقفت" Continue Card
                      Text(
                        isArabic ? 'كمّل من وقفت' : 'Continue Learning',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FanoosCard(
                        padding: EdgeInsets.all(isPrimaryMode ? 14 : 16),
                        onTap: () => FanoosRouter.go(
                          context,
                          FanoosRoutes.childLesson(continueLesson.id),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: isPrimaryMode ? 88 : 106,
                                  height: isPrimaryMode ? 70 : 82,
                                  decoration: BoxDecoration(
                                    color: continueLesson.world.main,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: WorldSceneIllustration(
                                    worldId: continueLesson.worldId,
                                    width: isPrimaryMode ? 88 : 106,
                                    height: isPrimaryMode ? 70 : 82,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: continueLesson.world.lighter,
                                          borderRadius:
                                              FanoosRadii.chipBorderRadius,
                                        ),
                                        child: Text(
                                          isArabic
                                              ? continueLesson.world.nameAr
                                              : continueLesson.world.nameEn,
                                          style: FanoosTypography.caption(
                                            isArabic: isArabic,
                                            size: 12,
                                            color: continueLesson.world.darker,
                                            weight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        continueLesson.title(isArabic),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: FanoosTypography.childBody(
                                          isArabic: isArabic,
                                          size: 20,
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FanoosRingProgress(
                                  progress: continueProgress,
                                  size: 62,
                                  strokeWidth: 7,
                                  fillColor: continueLesson.world.main,
                                  trackColor: continueLesson.world.lighter,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            FanoosButton(
                              label: isArabic ? 'كمّل دلوقتي!' : 'Play Next!',
                              icon: Icons.play_arrow_rounded,
                              isArabic: isArabic,
                              color: continueLesson.world.main,
                              onPressed: () => FanoosRouter.go(
                                context,
                                FanoosRoutes.childLesson(continueLesson.id),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // "درس النهاردة" Recommended Card
                      Text(
                        isArabic ? 'درس النهاردة' : "Today's Pick",
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FanoosCard(
                        color: recommendedLesson.world.lighter,
                        border: Border.all(
                          color: recommendedLesson.world.main
                              .withValues(alpha: 0.35),
                          width: 2,
                        ),
                        onTap: () => FanoosRouter.go(
                          context,
                          FanoosRoutes.childLesson(recommendedLesson.id),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: recommendedLesson.world.main,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: WorldSceneIllustration(
                                worldId: recommendedLesson.worldId,
                                width: 76,
                                height: 76,
                              ),
                            ),
                            const SizedBox(width: 14),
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
                                      color: FanoosColors.accent,
                                      borderRadius:
                                          FanoosRadii.chipBorderRadius,
                                    ),
                                    child: Text(
                                      isArabic ? 'مقترح ليك' : 'Recommended',
                                      style: FanoosTypography.caption(
                                        isArabic: isArabic,
                                        size: 11,
                                        color: FanoosColors.text,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    recommendedLesson.title(isArabic),
                                    style: FanoosTypography.childBody(
                                      isArabic: isArabic,
                                      size: 20,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    isArabic
                                        ? recommendedLesson.world.nameAr
                                        : recommendedLesson.world.nameEn,
                                    style: FanoosTypography.parentBody(
                                      isArabic: isArabic,
                                      size: 14,
                                      color: recommendedLesson.world.darker,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FanoosIconButton(
                              icon: Icons.play_arrow_rounded,
                              backgroundColor: recommendedLesson.world.main,
                              iconColor: Colors.white,
                              onPressed: () => FanoosRouter.go(
                                context,
                                FanoosRoutes.childLesson(recommendedLesson.id),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // "عوالمنا" Horizontal scroll of 5 world cards
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isArabic ? 'عوالمنا' : 'Our Worlds',
                              style: FanoosTypography.childHeading(
                                isArabic: isArabic,
                                size: 28,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childExplore,
                            ),
                            child: Text(
                              isArabic ? 'كل العوالم' : 'See All',
                              style: FanoosTypography.parentBody(
                                isArabic: isArabic,
                                size: 14,
                                weight: FontWeight.w800,
                                color: FanoosColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 214,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: FanoosColors.worlds.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final world = FanoosColors.worlds[index];
                            final progress = appState.worldProgress(world.id);
                            return _HomeWorldSlideCard(
                              world: world,
                              progress: progress,
                              isArabic: isArabic,
                              onTap: () => FanoosRouter.go(
                                context,
                                FanoosRoutes.childWorld(world.id),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              FanoosChildBottomNav(
                currentIndex: 0,
                isArabic: isArabic,
                onTap: (i) => _onNavTap(context, i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const String _toddlerCartoonsSvg = '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <rect x="12" y="24" width="76" height="54" rx="18" fill="#FFFFFF"/>
  <path d="M42 40 L64 51 L42 62 Z" fill="#6658E8"/>
  <circle cx="34" cy="16" r="6" fill="#FFB84D"/>
  <circle cx="66" cy="16" r="6" fill="#38C9B5"/>
</svg>
''';

  static const String _toddlerSongsSvg = '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <circle cx="34" cy="68" r="14" fill="#FFFFFF"/>
  <circle cx="68" cy="60" r="14" fill="#FFFFFF"/>
  <rect x="41" y="24" width="10" height="44" rx="5" fill="#FFFFFF"/>
  <rect x="75" y="18" width="10" height="42" rx="5" fill="#FFFFFF"/>
  <path d="M41 24 L85 16 L85 28 L41 36 Z" fill="#FFB84D"/>
</svg>
''';

  static const String _toddlerAnimalsSvg = '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <circle cx="50" cy="54" r="32" fill="#FF9E44"/>
  <circle cx="50" cy="56" r="22" fill="#FFF3D6"/>
  <circle cx="42" cy="52" r="4" fill="#29304A"/>
  <circle cx="58" cy="52" r="4" fill="#29304A"/>
  <path d="M45 60 L55 60 L50 65 Z" fill="#29304A"/>
</svg>
''';

  static const String _toddlerColorsSvg = '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <circle cx="50" cy="50" r="34" fill="#FFFFFF"/>
  <circle cx="36" cy="38" r="10" fill="#FF8FA3"/>
  <circle cx="62" cy="38" r="10" fill="#FFB84D"/>
  <circle cx="38" cy="64" r="10" fill="#4CD08A"/>
  <circle cx="64" cy="62" r="10" fill="#6658E8"/>
</svg>
''';
}

class _HomeWorldSlideCard extends StatelessWidget {
  const _HomeWorldSlideCard({
    required this.world,
    required this.progress,
    required this.isArabic,
    required this.onTap,
  });

  final FanoosWorldPalette world;
  final double progress;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 186,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [world.main, world.darker],
          ),
          borderRadius: FanoosRadii.cardBorderRadius,
          boxShadow: FanoosShadows.worldCard(world.main),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: WorldSceneIllustration(
                worldId: world.id,
                width: 152,
                height: 100,
              ),
            ),
            const Spacer(),
            Text(
              isArabic ? world.nameAr : world.nameEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FanoosTypography.childBody(
                isArabic: isArabic,
                size: 20,
                weight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            FanoosLinearProgress(
              progress: progress,
              height: 10,
              fillColor: FanoosColors.accent,
              trackColor: Colors.white.withValues(alpha: 0.28),
            ),
          ],
        ),
      ),
    );
  }
}
