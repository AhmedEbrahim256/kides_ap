import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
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
import '../widgets/child_state_widgets.dart';

/// `/child/profile` — Avatar (with edit picker sheet), nickname, level,
/// favorite world selector, simple stats, "ماما وبابا" parent gate button,
/// and loading/empty/offline-error states.
class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key});

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  ChildViewState _viewState = ChildViewState.ready;

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    if (target != FanoosRoutes.childProfile) {
      FanoosRouter.go(context, target);
    }
  }

  void _openAvatarPickerSheet(
    BuildContext context,
    FanoosAppState appState,
    bool isArabic,
  ) {
    showFanoosBottomSheet(
      context,
      title: isArabic ? 'اختار شخصيتك' : 'Choose Your Avatar',
      isArabic: isArabic,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FanoosAvatarPicker(
            selected: appState.selectedAvatar,
            crossAxisCount: 4,
            isArabic: isArabic,
            onSelected: (avatar) {
              appState.selectAvatar(avatar);
              Navigator.of(context).pop();
              showFanoosToast(
                context,
                message: isArabic ? 'شخصية حلوة أوي!' : 'Awesome new avatar!',
                isArabic: isArabic,
              );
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

    return Scaffold(
      body: FanoosScenicBackground(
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
                        isArabic ? 'حسابي' : 'My Profile',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 30,
                        ),
                      ),
                    ),
                    FanoosChip(
                      label: isArabic ? 'EN' : 'عربي',
                      isArabic: isArabic,
                      selected: true,
                      icon: Icons.translate_rounded,
                      onTap: appState.toggleLanguage,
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
                        ? 'الملف محتاج شوية نشاط!'
                        : 'Profile needs a little adventure!',
                    emptySubtitle: isArabic
                        ? 'ابدأ أول درس علشان إحصائياتك تظهر هنا.'
                        : 'Play your first lesson to fill your stats!',
                    emptyPose: FennyPose.sleepy,
                    emptyCtaLabel: isArabic ? 'ابدأ درس' : 'Start a Lesson',
                    onEmptyCta: () =>
                        FanoosRouter.go(context, FanoosRoutes.childHome),
                    onRetry: () =>
                        setState(() => _viewState = ChildViewState.ready),
                    readyChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Avatar + Nickname + Level Card
                        FanoosCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () => _openAvatarPickerSheet(
                                  context,
                                  appState,
                                  isArabic,
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AnimalAvatarView(
                                      avatar: appState.selectedAvatar,
                                      size: 96,
                                      selected: true,
                                    ),
                                    PositionedDirectional(
                                      bottom: -2,
                                      end: -2,
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: const BoxDecoration(
                                          color: FanoosColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.edit_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                appState.childName,
                                style: FanoosTypography.childHeading(
                                  isArabic: isArabic,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                appState.selectedGrade,
                                style: FanoosTypography.parentBody(
                                  isArabic: isArabic,
                                  color: FanoosColors.mutedText,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FanoosColors.primaryLight,
                                      borderRadius:
                                          FanoosRadii.chipBorderRadius,
                                    ),
                                    child: Text(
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
                                  ),
                                  FanoosXpChip(xp: appState.xp, compact: true),
                                ],
                              ),
                              const SizedBox(height: 12),
                              FanoosButton(
                                label: isArabic
                                    ? 'تغيير الشخصية'
                                    : 'Edit Avatar',
                                variant: FanoosButtonVariant.ghost,
                                isChildMode: false,
                                icon: Icons.face_retouching_natural_rounded,
                                isArabic: isArabic,
                                onPressed: () => _openAvatarPickerSheet(
                                  context,
                                  appState,
                                  isArabic,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Simple Stats
                        Row(
                          children: [
                            Expanded(
                              child: FanoosStatCard(
                                label: isArabic ? 'النجوم' : 'Stars',
                                value: '${appState.totalStars}',
                                icon: Icons.star_rounded,
                                isArabic: isArabic,
                                color: FanoosColors.accentDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FanoosStatCard(
                                label: isArabic ? 'أيام متتالية' : 'Streak',
                                value: '${appState.streakDays}',
                                icon: Icons.local_fire_department_rounded,
                                isArabic: isArabic,
                                color: FanoosColors.arabicGarden.main,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Favorite World Picker
                        FanoosCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic
                                    ? 'عالمي المفضل'
                                    : 'My Favorite World',
                                style: FanoosTypography.parentHeading(
                                  isArabic: isArabic,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: FanoosColors.worlds.map((w) {
                                  final selected =
                                      appState.favoriteWorldId == w.id;
                                  return FanoosChip(
                                    label: isArabic ? w.nameAr : w.nameEn,
                                    isArabic: isArabic,
                                    selected: selected,
                                    color: w.main,
                                    onTap: () => appState.setFavoriteWorld(w.id),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // "ماما وبابا" button -> /parent-gate -> Parent Dashboard
                        FanoosButton(
                          label: isArabic ? 'ماما وبابا' : 'Mom & Dad',
                          icon: Icons.shield_rounded,
                          isArabic: isArabic,
                          onPressed: () => FanoosRouter.go(
                            context,
                            FanoosRoutes.parentGate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              FanoosChildBottomNav(
                currentIndex: 4,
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
