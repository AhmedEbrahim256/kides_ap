import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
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
import '../widgets/child_state_widgets.dart';

/// `/child/rewards` — Stars total, XP level bar, streak calendar, badge collection grid
/// (with detail modal), Fenny star-unlockable hats/scarves (never purchased),
/// and loading/empty/offline-error states.
class ChildRewardsScreen extends StatefulWidget {
  const ChildRewardsScreen({super.key});

  @override
  State<ChildRewardsScreen> createState() => _ChildRewardsScreenState();
}

class _ChildRewardsScreenState extends State<ChildRewardsScreen> {
  ChildViewState _viewState = ChildViewState.ready;

  static const _badges = [
    FanoosBadgeItem(
      id: 'first-star',
      titleAr: 'أول نجمة',
      titleEn: 'First Star',
      hintAr: 'خلّص أول درس كامل!',
      hintEn: 'Finish your 1st lesson!',
      color: FanoosColors.accent,
      iconKind: 'star',
    ),
    FanoosBadgeItem(
      id: 'math-explorer',
      titleAr: 'بطل الأرقام',
      titleEn: 'Math Hero',
      hintAr: 'اجمع ٣ نجوم في الحساب',
      hintEn: 'Earn 3 stars in Math',
      color: FanoosColors.primary,
      iconKind: 'rocket',
    ),
    FanoosBadgeItem(
      id: 'streak-5',
      titleAr: 'حماس ٥ أيام',
      titleEn: '5-Day Streak',
      hintAr: 'ذاكر ٥ أيام ورا بعض',
      hintEn: 'Study 5 days in a row',
      color: Color(0xFFFF8A65),
      iconKind: 'flame',
    ),
    FanoosBadgeItem(
      id: 'science-wiz',
      titleAr: 'عالم صغير',
      titleEn: 'Science Wiz',
      hintAr: 'خلّص ٣ دروس علوم',
      hintEn: 'Finish 3 Science lessons',
      color: FanoosColors.secondary,
      iconKind: 'rocket',
    ),
    FanoosBadgeItem(
      id: 'arabic-reader',
      titleAr: 'قارئ شاطر',
      titleEn: 'Arabic Reader',
      hintAr: 'اقرأ ٣ قصص عربي',
      hintEn: 'Read 3 Arabic stories',
      color: Color(0xFF4DA3FF),
      iconKind: 'book',
    ),
    FanoosBadgeItem(
      id: 'super-star',
      titleAr: 'نجم الأسبوع',
      titleEn: 'Star of Week',
      hintAr: 'اجمع ٣٠ نجمة بالتعلم',
      hintEn: 'Collect 30 stars learning',
      color: FanoosColors.success,
      iconKind: 'star',
    ),
  ];

  static const _fennyItems = [
    FennyAccessoryItem(
      id: 'purple-scarf',
      titleAr: 'وشاح فِنّي البنفسجي',
      titleEn: 'Purple Scarf',
      starCost: 5,
      kind: 'scarf',
      color: FanoosColors.primary,
    ),
    FennyAccessoryItem(
      id: 'golden-crown',
      titleAr: 'تاج البطل الذهبي',
      titleEn: 'Hero Crown Hat',
      starCost: 10,
      kind: 'hat',
      color: FanoosColors.accent,
    ),
    FennyAccessoryItem(
      id: 'teal-scarf',
      titleAr: 'وشاح النجوم التركواز',
      titleEn: 'Teal Star Scarf',
      starCost: 12,
      kind: 'scarf',
      color: FanoosColors.secondary,
    ),
    FennyAccessoryItem(
      id: 'explorer-hat',
      titleAr: 'قبعة المستكشف',
      titleEn: 'Explorer Hat',
      starCost: 15,
      kind: 'hat',
      color: Color(0xFF4DA3FF),
    ),
  ];

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    if (target != FanoosRoutes.childRewards) {
      FanoosRouter.go(context, target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final xpProgress = ((appState.xp % 80) / 80.0).clamp(0.15, 1.0);
    final days = isArabic
        ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
        : ['S', 'S', 'M', 'T', 'W', 'T', 'F'];

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.accent,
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
                        isArabic ? 'جوائزي' : 'My Rewards',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 30,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: FanoosColors.accentLight,
                        borderRadius: FanoosRadii.chipBorderRadius,
                        border: Border.all(
                          color: FanoosColors.accent,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: FanoosColors.accentDark,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${appState.totalStars}',
                            style: FanoosTypography.numeric(
                              fontSize: 16,
                              color: FanoosColors.accentDark,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                        ? 'لسه مفيش شارات!'
                        : 'No badges earned yet!',
                    emptySubtitle: isArabic
                        ? 'العب أول درس واكسب أول نجمة وشارة ليك!'
                        : 'Play your first lesson to earn your first star & badge!',
                    emptyPose: FennyPose.encouraging,
                    emptyCtaLabel: isArabic ? 'يلا نلعب!' : "Let's Play!",
                    onEmptyCta: () =>
                        FanoosRouter.go(context, FanoosRoutes.childExplore),
                    onRetry: () =>
                        setState(() => _viewState = ChildViewState.ready),
                    readyChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Stars + XP Level Bar Card
                        FanoosCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const FennyMascot(
                                    pose: FennyPose.cheering,
                                    size: 86,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            FanoosXpChip(
                                              xp: appState.xp,
                                              compact: true,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                isArabic
                                                    ? 'المستوى ${appState.levelNumber}'
                                                    : 'Level ${appState.levelNumber}',
                                                overflow: TextOverflow.ellipsis,
                                                style: FanoosTypography
                                                    .parentHeading(
                                                  isArabic: isArabic,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        FanoosLinearProgress(
                                          progress: xpProgress,
                                          height: 12,
                                          fillColor: FanoosColors.accent,
                                          trackColor: FanoosColors.accentLight,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          isArabic
                                              ? 'باقي ${80 - (appState.xp % 80)} XP للمستوى الجاي!'
                                              : '${80 - (appState.xp % 80)} XP to next level!',
                                          style: FanoosTypography.caption(
                                            isArabic: isArabic,
                                            size: 12,
                                            color: FanoosColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Streak Calendar Card
                        FanoosCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  FanoosStreakChip(
                                    days: appState.streakDays,
                                    isArabic: isArabic,
                                    compact: true,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isArabic
                                          ? 'شعلة الحماس الأسبوعية'
                                          : 'Weekly Streak Calendar',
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
                                  final active =
                                      appState.studiedDays.contains(i);
                                  return Column(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? FanoosColors.arabicGarden.main
                                              : FanoosColors.surfaceAlt,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          active
                                              ? Icons
                                                  .local_fire_department_rounded
                                              : Icons.circle_outlined,
                                          size: 20,
                                          color: active
                                              ? Colors.white
                                              : FanoosColors.border,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        days[i],
                                        style: FanoosTypography.caption(
                                          isArabic: isArabic,
                                          size: 11,
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Badge Collection Grid
                        Text(
                          isArabic ? 'مجموعة الشارات' : 'Badge Collection',
                          style: FanoosTypography.childHeading(
                            isArabic: isArabic,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _badges.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            final badge = _badges[index];
                            final earned =
                                appState.earnedBadgeIds.contains(badge.id);

                            return GestureDetector(
                              onTap: () => showFanoosModalDialog(
                                context,
                                title: badge.title(isArabic),
                                body: earned
                                    ? (isArabic
                                        ? 'برافو! كسبت الشارة دي: ${badge.hint(isArabic)}'
                                        : 'Awesome! You earned: ${badge.hint(isArabic)}')
                                    : (isArabic
                                        ? 'ازاي تكسبها: ${badge.hint(isArabic)}'
                                        : 'How to earn: ${badge.hint(isArabic)}'),
                                isArabic: isArabic,
                                pose: earned
                                    ? FennyPose.cheering
                                    : FennyPose.encouraging,
                                primaryLabel: isArabic ? 'تمام!' : 'Got it!',
                                onPrimary: () {},
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: earned
                                      ? FanoosColors.surface
                                      : FanoosColors.surfaceAlt
                                          .withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: earned
                                        ? badge.color.withValues(alpha: 0.45)
                                        : FanoosColors.border,
                                    width: 1.8,
                                  ),
                                  boxShadow:
                                      earned ? FanoosShadows.softCard : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    BadgeVectorArtwork(
                                      badge: badge,
                                      earned: earned,
                                      size: 54,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      badge.title(isArabic),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: FanoosTypography.caption(
                                        isArabic: isArabic,
                                        size: 12,
                                        color: earned
                                            ? FanoosColors.text
                                            : FanoosColors.mutedText,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      earned
                                          ? (isArabic ? 'مفتوحة ✓' : 'Earned ✓')
                                          : badge.hint(isArabic),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: FanoosTypography.caption(
                                        isArabic: isArabic,
                                        size: 10,
                                        color: earned
                                            ? FanoosColors.successDark
                                            : FanoosColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Fenny Avatar Accessories unlocked ONLY with stars earned by learning
                        Text(
                          isArabic
                              ? 'هدايا فِنّي بالنجوم'
                              : "Fenny's Star Gifts",
                          style: FanoosTypography.childHeading(
                            isArabic: isArabic,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isArabic
                              ? 'بتتفتح بالنجوم اللي بتكسبها من الدروس بس!'
                              : 'Unlocked only by learning with your stars!',
                          style: FanoosTypography.parentBody(
                            isArabic: isArabic,
                            size: 14,
                            color: FanoosColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._fennyItems.map((item) {
                          final unlocked =
                              appState.unlockedFennyItems.contains(item.id);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: FanoosCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  FennyAccessoryArtwork(item: item, size: 54),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title(isArabic),
                                          style: FanoosTypography.parentHeading(
                                            isArabic: isArabic,
                                            size: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 16,
                                              color: FanoosColors.accent,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isArabic
                                                  ? '${item.starCost} نجوم'
                                                  : '${item.starCost} Stars',
                                              style: FanoosTypography.numeric(
                                                fontSize: 13,
                                                color: FanoosColors.accentDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  FanoosButton(
                                    label: unlocked
                                        ? (isArabic ? 'مفتوح ✓' : 'Owned ✓')
                                        : (isArabic ? 'افتح' : 'Unlock'),
                                    isChildMode: false,
                                    fullWidth: false,
                                    variant: unlocked
                                        ? FanoosButtonVariant.ghost
                                        : FanoosButtonVariant.primary,
                                    color: unlocked
                                        ? FanoosColors.successDark
                                        : FanoosColors.primary,
                                    isArabic: isArabic,
                                    onPressed: unlocked
                                        ? () => showFanoosToast(
                                              context,
                                              message: isArabic
                                                  ? '${item.title(true)} جاهز مع فيني!'
                                                  : '${item.title(false)} is equipped for Fenny!',
                                              isArabic: isArabic,
                                              type: FanoosToastType.success,
                                            )
                                        : () {
                                            final ok = appState.unlockFennyItem(
                                              item.id,
                                              item.starCost,
                                            );
                                            showFanoosToast(
                                              context,
                                              message: ok
                                                  ? (isArabic
                                                      ? 'مبروك! فتحت ${item.title(true)}'
                                                      : 'Unlocked ${item.title(false)}!')
                                                  : (isArabic
                                                      ? 'جمّع نجوم أكتر من الدروس!'
                                                      : 'Earn a few more stars first!'),
                                              isArabic: isArabic,
                                              type: ok
                                                  ? FanoosToastType.reward
                                                  : FanoosToastType.info,
                                            );
                                          },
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
                currentIndex: 3,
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
