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
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/world_illustrations.dart';

/// `/child/explore` — 5 Worlds grid + "ألعاب سريعة" (7 games) + "قصص وأغاني".
class ChildExploreScreen extends StatelessWidget {
  const ChildExploreScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    if (target != FanoosRoutes.childExplore) {
      FanoosRouter.go(context, target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.secondary,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic ? 'استكشف العوالم' : 'Explore Worlds',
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 5 Worlds Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: FanoosColors.worlds.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (context, index) {
                          final world = FanoosColors.worlds[index];
                          final progress = appState.worldProgress(world.id);
                          return _ExploreWorldCard(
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
                      const SizedBox(height: 24),

                      // "ألعاب سريعة" — 7 game template tiles
                      Text(
                        isArabic ? 'ألعاب سريعة' : 'Quick Games',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 138,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: EgyptianCurriculumData.quickGames.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final game =
                                EgyptianCurriculumData.quickGames[index];
                            final world = FanoosColors.worldById(game.worldId);
                            return GestureDetector(
                              onTap: () => FanoosRouter.go(
                                context,
                                FanoosRoutes.childGame(game.lessonId),
                              ),
                              child: Container(
                                width: 122,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: FanoosColors.surface,
                                  borderRadius: FanoosRadii.cardBorderRadius,
                                  border: Border.all(
                                    color: world.lighter,
                                    width: 2,
                                  ),
                                  boxShadow: FanoosShadows.softCard,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    QuickGameIllustration(
                                      gameId: game.id,
                                      world: world,
                                      size: 56,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      game.title(isArabic),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: FanoosTypography.caption(
                                        isArabic: isArabic,
                                        size: 13,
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
                      const SizedBox(height: 24),

                      // "قصص وأغاني"
                      Text(
                        isArabic ? 'قصص وأغاني' : 'Stories & Songs',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...EgyptianCurriculumData.storiesAndSongs.map((item) {
                        final world = FanoosColors.worldById(item.worldId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: FanoosCard(
                            onTap: () => FanoosRouter.go(
                              context,
                              FanoosRoutes.childWatch(item.lessonId),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: world.lighter,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Icon(
                                    item.isSong
                                        ? Icons.music_note_rounded
                                        : Icons.auto_stories_rounded,
                                    color: world.main,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title(isArabic),
                                        style: FanoosTypography.childBody(
                                          isArabic: isArabic,
                                          size: 20,
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: world.lighter,
                                              borderRadius:
                                                  FanoosRadii.chipBorderRadius,
                                            ),
                                            child: Text(
                                              item.isSong
                                                  ? (isArabic
                                                      ? 'أغنية'
                                                      : 'Song')
                                                  : (isArabic
                                                      ? 'قصة'
                                                      : 'Story'),
                                              style: FanoosTypography.caption(
                                                isArabic: isArabic,
                                                size: 12,
                                                color: world.darker,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            isArabic
                                                ? '${item.durationMinutes} د'
                                                : '${item.durationMinutes}m',
                                            style: FanoosTypography.numeric(
                                              fontSize: 13,
                                              color: FanoosColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: world.main,
                                  size: 38,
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
              FanoosChildBottomNav(
                currentIndex: 1,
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

class _ExploreWorldCard extends StatelessWidget {
  const _ExploreWorldCard({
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
            Expanded(
              child: Center(
                child: WorldSceneIllustration(
                  worldId: world.id,
                  width: 140,
                  height: 92,
                ),
              ),
            ),
            const SizedBox(height: 6),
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
            const SizedBox(height: 6),
            FanoosLinearProgress(
              progress: progress,
              height: 8,
              fillColor: FanoosColors.accent,
              trackColor: Colors.white.withValues(alpha: 0.28),
            ),
          ],
        ),
      ),
    );
  }
}
