import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../data/curriculum_data.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/child_state_widgets.dart';

/// `/child/learning` — My Learning screen with 3 tabs ("شغّال فيها" / "خلّصتها" / "المفضلة"),
/// 5 subject progress rings, weekly calendar strip, offline downloaded lessons row,
/// and loading/empty/offline-error states.
class ChildLearningScreen extends StatefulWidget {
  const ChildLearningScreen({super.key});

  @override
  State<ChildLearningScreen> createState() => _ChildLearningScreenState();
}

class _ChildLearningScreenState extends State<ChildLearningScreen> {
  int _selectedTab = 0; // 0: In Progress, 1: Completed, 2: Favorites
  ChildViewState _viewState = ChildViewState.ready;

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    if (target != FanoosRoutes.childLearning) {
      FanoosRouter.go(context, target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final tabs = isArabic
        ? ['شغّال فيها', 'خلّصتها', 'المفضلة']
        : ['In Progress', 'Completed', 'Favorites'];

    final days = isArabic
        ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
        : ['S', 'S', 'M', 'T', 'W', 'T', 'F'];

    final downloadedLessons = EgyptianCurriculumData.allLessons
        .where((l) => appState.isDownloadedLesson(l.id))
        .toList();

    final filteredLessons = EgyptianCurriculumData.allLessons.where((lesson) {
      final status = appState.lessonStatus(lesson);
      return switch (_selectedTab) {
        0 => status == LessonSeedStatus.current ||
            status == LessonSeedStatus.available,
        1 => status == LessonSeedStatus.completed,
        _ => appState.isFavoriteLesson(lesson.id),
      };
    }).toList();

    return Scaffold(
      body: FanoosScenicBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic ? 'دروسي' : 'My Learning',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 30,
                        ),
                      ),
                    ),
                    FanoosXpChip(xp: appState.xp, compact: true),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ChildViewStateToggleBar(
                  current: _viewState,
                  isArabic: isArabic,
                  onChanged: (s) => setState(() => _viewState = s),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  child: ChildAsyncStateBody(
                    state: _viewState,
                    isArabic: isArabic,
                    emptyTitle: isArabic
                        ? 'مفيش دروس هنا لسه'
                        : 'No lessons here yet',
                    emptySubtitle: isArabic
                        ? 'اختار درس من العوالم وابدأ رحلتك مع فِنّي!'
                        : 'Pick a lesson from our worlds to start!',
                    emptyPose: FennyPose.thinking,
                    emptyCtaLabel: isArabic ? 'استكشف العوالم' : 'Explore Worlds',
                    onEmptyCta: () =>
                        FanoosRouter.go(context, FanoosRoutes.childExplore),
                    onRetry: () =>
                        setState(() => _viewState = ChildViewState.ready),
                    readyChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Subject Progress Rings for each of the 5 worlds
                        SizedBox(
                          height: 122,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: FanoosColors.worlds.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final world = FanoosColors.worlds[index];
                              final progress = appState.worldProgress(world.id);
                              return GestureDetector(
                                onTap: () => FanoosRouter.go(
                                  context,
                                  FanoosRoutes.childWorld(world.id),
                                ),
                                child: Container(
                                  width: 108,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: FanoosColors.surface,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: FanoosShadows.softCard,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      FanoosRingProgress(
                                        progress: progress,
                                        size: 62,
                                        strokeWidth: 7,
                                        fillColor: world.main,
                                        trackColor: world.lighter,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        isArabic ? world.nameAr : world.nameEn,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FanoosTypography.caption(
                                          isArabic: isArabic,
                                          size: 11,
                                          color: FanoosColors.text,
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Weekly Calendar Strip with checkmarks
                        FanoosCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 18,
                                    color: FanoosColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      isArabic
                                          ? 'أيام المذاكرة الأسبوع ده'
                                          : 'Days Studied This Week',
                                      overflow: TextOverflow.ellipsis,
                                      style: FanoosTypography.parentHeading(
                                        isArabic: isArabic,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(7, (i) {
                                  final studied =
                                      appState.studiedDays.contains(i);
                                  return Column(
                                    children: [
                                      Text(
                                        days[i],
                                        style: FanoosTypography.caption(
                                          isArabic: isArabic,
                                          size: 12,
                                          color: FanoosColors.mutedText,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: studied
                                              ? FanoosColors.success
                                              : FanoosColors.surfaceAlt,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          studied
                                              ? Icons.check_rounded
                                              : Icons.circle_outlined,
                                          size: 20,
                                          color: studied
                                              ? Colors.white
                                              : FanoosColors.border,
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Offline-friendly "الدروس المحملة" row
                        Row(
                          children: [
                            const Icon(
                              Icons.download_done_rounded,
                              color: FanoosColors.secondary,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isArabic
                                    ? 'الدروس المحملة (بدون نت)'
                                    : 'Downloaded Lessons (Offline)',
                                overflow: TextOverflow.ellipsis,
                                style: FanoosTypography.parentHeading(
                                  isArabic: isArabic,
                                  size: 17,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 108,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: downloadedLessons.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, idx) {
                              final item = downloadedLessons[idx];
                              return GestureDetector(
                                onTap: () => FanoosRouter.go(
                                  context,
                                  FanoosRoutes.childLesson(item.id),
                                ),
                                child: Container(
                                  width: 184,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: item.world.lighter,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: item.world.main
                                          .withValues(alpha: 0.35),
                                      width: 1.8,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.offline_pin_rounded,
                                            color: item.world.darker,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              isArabic
                                                  ? item.world.nameAr
                                                  : item.world.nameEn,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: FanoosTypography.caption(
                                                isArabic: isArabic,
                                                size: 11,
                                                color: item.world.darker,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      Text(
                                        item.title(isArabic),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: FanoosTypography.parentHeading(
                                          isArabic: isArabic,
                                          size: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Tabs: "شغّال فيها" / "خلّصتها" / "المفضلة"
                        FanoosTabs(
                          tabs: tabs,
                          selectedIndex: _selectedTab,
                          isArabic: isArabic,
                          onChanged: (i) => setState(() => _selectedTab = i),
                        ),
                        const SizedBox(height: 14),

                        if (filteredLessons.isEmpty)
                          FanoosEmptyState(
                            title: isArabic
                                ? 'مفيش دروس في القائمة دي'
                                : 'No lessons in this tab',
                            subtitle: isArabic
                                ? 'جرّب تضيف دروس للمفضلة أو تبدأ درس جديد!'
                                : 'Try adding favorites or starting a new lesson!',
                            isArabic: isArabic,
                            pose: FennyPose.thinking,
                            ctaLabel:
                                isArabic ? 'استكشف العوالم' : 'Explore Worlds',
                            onCta: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childExplore,
                            ),
                          )
                        else
                          ...filteredLessons.map((lesson) {
                            final isFav = appState.isFavoriteLesson(lesson.id);
                            final isDownloaded =
                                appState.isDownloadedLesson(lesson.id);
                            final status = appState.lessonStatus(lesson);
                            final stars = status == LessonSeedStatus.completed
                                ? 3
                                : lesson.seedStars;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FanoosCard(
                                onTap: () => FanoosRouter.go(
                                  context,
                                  FanoosRoutes.childLesson(lesson.id),
                                ),
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: lesson.world.lighter,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(
                                        status == LessonSeedStatus.completed
                                            ? Icons.check_circle_rounded
                                            : Icons.play_arrow_rounded,
                                        color: status ==
                                                LessonSeedStatus.completed
                                            ? FanoosColors.success
                                            : lesson.world.main,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            lesson.title(isArabic),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: FanoosTypography.childBody(
                                              isArabic: isArabic,
                                              size: 20,
                                              weight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              FanoosStarRating(
                                                stars: stars,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 8),
                                              Flexible(
                                                child: Text(
                                                  isArabic
                                                      ? lesson.world.nameAr
                                                      : lesson.world.nameEn,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      FanoosTypography.caption(
                                                    isArabic: isArabic,
                                                    size: 12,
                                                    color: lesson.world.darker,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: isArabic
                                          ? (isDownloaded
                                              ? 'تم التحميل للأوفلاين'
                                              : 'تحميل للأوفلاين')
                                          : (isDownloaded
                                              ? 'Downloaded for offline'
                                              : 'Download for offline'),
                                      constraints: const BoxConstraints(
                                        minWidth: FanoosSizes.childMinTouch,
                                        minHeight: FanoosSizes.childMinTouch,
                                      ),
                                      onPressed: () => appState
                                          .toggleDownloadedLesson(lesson.id),
                                      icon: Icon(
                                        isDownloaded
                                            ? Icons.download_done_rounded
                                            : Icons.download_for_offline_outlined,
                                        color: isDownloaded
                                            ? FanoosColors.secondary
                                            : FanoosColors.mutedText,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: isArabic
                                          ? (isFav
                                              ? 'إزالة من المفضلة'
                                              : 'إضافة للمفضلة')
                                          : (isFav
                                              ? 'Remove from favorites'
                                              : 'Add to favorites'),
                                      constraints: const BoxConstraints(
                                        minWidth: FanoosSizes.childMinTouch,
                                        minHeight: FanoosSizes.childMinTouch,
                                      ),
                                      onPressed: () => appState
                                          .toggleFavoriteLesson(lesson.id),
                                      icon: Icon(
                                        isFav
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        color: isFav
                                            ? FanoosColors.softError
                                            : FanoosColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ),

              FanoosChildBottomNav(
                currentIndex: 2,
                isArabic: isArabic,
                showLabels: !appState.isToddlerMode,
                onTap: (i) => _onNavTap(context, i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
