import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';

/// Child Bottom Navigation Bar:
/// 5 tabs (Home, Explore, My Learning, Rewards, Profile) with an animated active pill.
class FanoosChildBottomNav extends StatelessWidget {
  const FanoosChildBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isArabic,
    this.showLabels = true,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isArabic;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, isArabic ? 'الرئيسية' : 'Home'),
      (Icons.explore_rounded, isArabic ? 'استكشف' : 'Explore'),
      (Icons.menu_book_rounded, isArabic ? 'دروسي' : 'My Learning'),
      (Icons.emoji_events_rounded, isArabic ? 'جوائزي' : 'Rewards'),
      (Icons.face_rounded, isArabic ? 'حسابي' : 'Profile'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: FanoosShadows.navBar,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isActive = index == currentIndex;
          final (icon, label) = items[index];
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: FanoosRadii.chipBorderRadius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: FanoosSizes.childMinTouch,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? FanoosColors.primary
                        : Colors.transparent,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: showLabels ? 24 : 30,
                        color: isActive ? Colors.white : FanoosColors.mutedText,
                      ),
                      if (showLabels) ...[
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FanoosTypography.caption(
                            isArabic: isArabic,
                            size: 11,
                            weight: FontWeight.w800,
                            color: isActive
                                ? Colors.white
                                : FanoosColors.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Parent Bottom Navigation Bar:
/// 5 tabs (Overview, Children, Curriculum, Reports, Settings).
class FanoosParentBottomNav extends StatelessWidget {
  const FanoosParentBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isArabic,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.dashboard_rounded, isArabic ? 'نظرة عامة' : 'Overview'),
      (Icons.family_restroom_rounded, isArabic ? 'الأطفال' : 'Children'),
      (Icons.auto_stories_rounded, isArabic ? 'المنهج' : 'Curriculum'),
      (Icons.bar_chart_rounded, isArabic ? 'التقارير' : 'Reports'),
      (Icons.settings_rounded, isArabic ? 'الإعدادات' : 'Settings'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        border: const Border(
          top: BorderSide(color: FanoosColors.border, width: 1),
        ),
        boxShadow: FanoosShadows.softCard,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (index) {
            final isActive = index == currentIndex;
            final (icon, label) = items[index];
            return Expanded(
              child: InkWell(
                onTap: () => onTap(index),
                borderRadius: FanoosRadii.parentButtonBorderRadius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: FanoosSizes.parentMinTouch,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? FanoosColors.surfaceAlt
                          : Colors.transparent,
                      borderRadius: FanoosRadii.parentButtonBorderRadius,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 22,
                          color: isActive
                              ? FanoosColors.primary
                              : FanoosColors.mutedText,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FanoosTypography.caption(
                            isArabic: isArabic,
                            size: 11,
                            weight: isActive ? FontWeight.w800 : FontWeight.w600,
                            color: isActive
                                ? FanoosColors.primary
                                : FanoosColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

