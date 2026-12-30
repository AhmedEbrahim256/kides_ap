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
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/illustrations/animal_avatars.dart';
import '../widgets/parent_charts.dart';
import '../widgets/parent_shell.dart';

/// `/parent/overview` — Parent Dashboard Overview with child switcher,
/// today's learning card, weekly learning time bar chart, progress ring,
/// completed count, streak, "نشاط النهاردة" timeline, and AI lesson generator CTA.
class ParentOverviewScreen extends StatelessWidget {
  const ParentOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final activeChild = appState.activeChild;

    final dayLabels = isArabic
        ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
        : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

    final timeline = isArabic
        ? [
            ('أكمل درس الأعداد من ١ إلى ١٠', '١٠:١٥ ص', FanoosColors.success),
            ('لعب تحدي الجمع في مملكة الأرقام', '١١:٠٠ ص', FanoosColors.primary),
            ('شاهد كرتون الحواس الخمس', '٠٣:٢٠ م', FanoosColors.secondary),
          ]
        : [
            ('Completed Numbers 1 to 10', '10:15 AM', FanoosColors.success),
            ('Played Addition Challenge', '11:00 AM', FanoosColors.primary),
            ('Watched Five Senses Cartoon', '03:20 PM', FanoosColors.secondary),
          ];

    return ParentShell(
      routePath: FanoosRoutes.parentOverview,
      titleAr: 'نظرة عامة',
      titleEn: 'Parent Overview',
      navIndex: 0,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with Child Switcher (avatar chips)
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: appState.children.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == appState.children.length) {
                  return InkWell(
                    onTap: () {
                      appState.startChildDraft(reset: true);
                      FanoosRouter.go(
                        context,
                        '${FanoosRoutes.childSetup}?mode=add',
                      );
                    },
                    borderRadius: FanoosRadii.chipBorderRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: FanoosColors.surface,
                        borderRadius: FanoosRadii.chipBorderRadius,
                        border: Border.all(color: FanoosColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.add_rounded,
                            color: FanoosColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isArabic ? 'إضافة طفل' : 'Add Child',
                            style: FanoosTypography.parentBody(
                              isArabic: isArabic,
                              size: 14,
                              weight: FontWeight.w700,
                              color: FanoosColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final child = appState.children[index];
                final selected = index == appState.activeChildIndex;
                return GestureDetector(
                  onTap: () => appState.setActiveChild(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsetsDirectional.only(
                      start: 6,
                      end: 14,
                      top: 4,
                      bottom: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? FanoosColors.primary
                          : FanoosColors.surface,
                      borderRadius: FanoosRadii.chipBorderRadius,
                      border: Border.all(
                        color: selected
                            ? FanoosColors.primary
                            : FanoosColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        AnimalAvatarView(avatar: child.avatar, size: 38),
                        const SizedBox(width: 8),
                        Text(
                          child.nickname,
                          style: FanoosTypography.parentBody(
                            isArabic: isArabic,
                            size: 14,
                            weight: FontWeight.w800,
                            color: selected ? Colors.white : FanoosColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Prominent AI Content Generator CTA Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [FanoosColors.primary, FanoosColors.primaryDark],
              ),
              borderRadius: FanoosRadii.cardBorderRadius,
              boxShadow: FanoosShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: FanoosColors.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'إنشاء درس جديد بالذكاء الاصطناعي'
                            : 'Create New AI Lesson',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isArabic
                      ? 'صمم حلقة كرتون ولعبة وورقة عمل مناسبة لـ ${activeChild.nickname} في دقائق.'
                      : 'Generate a cartoon, game & worksheet tailored for ${activeChild.nickname}.',
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                FanoosButton(
                  label: isArabic ? 'ابدأ الإنشاء الآن' : 'Generate Now',
                  isChildMode: false,
                  color: FanoosColors.accent,
                  isArabic: isArabic,
                  icon: Icons.bolt_rounded,
                  onPressed: () =>
                      FanoosRouter.go(context, FanoosRoutes.parentGenerate),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Today's Learning Card + Overall Progress Ring
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'تعلم النهاردة' : "Today's Learning",
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 17,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isArabic
                            ? '٣٨ دقيقة مذاكرة • ٣ دروس مكتملة'
                            : '38 min studied • 3 lessons done',
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 14,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FanoosStreakChip(
                            days: activeChild.streakDays,
                            isArabic: isArabic,
                            compact: true,
                          ),
                          FanoosXpChip(xp: activeChild.xp, compact: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const FanoosRingProgress(
                  progress: 0.72,
                  size: 74,
                  strokeWidth: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Weekly Learning Time Bar Chart
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'وقت التعلم الأسبوعي'
                            : 'Weekly Learning Time',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 17,
                        ),
                      ),
                    ),
                    Text(
                      isArabic ? '٢٤٥ دقيقة' : '245 min',
                      style: FanoosTypography.numeric(
                        fontSize: 14,
                        color: FanoosColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ParentWeeklyBarChart(
                  values: const [35, 42, 28, 18, 45, 39, 38],
                  labels: dayLabels,
                  unit: isArabic ? 'د' : 'm',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Quick Metrics Row
          Row(
            children: [
              Expanded(
                child: FanoosStatCard(
                  label: isArabic ? 'الدروس المكتملة' : 'Completed',
                  value: '14',
                  icon: Icons.check_circle_rounded,
                  isArabic: isArabic,
                  color: FanoosColors.success,
                  trendLabel: '+3',
                  onTap: () => FanoosRouter.go(
                    context,
                    FanoosRoutes.parentChild(activeChild.id),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FanoosStatCard(
                  label: isArabic ? 'الحد اليومي' : 'Daily Limit',
                  value: '${appState.dailyScreenTimeMinutes.round()}m',
                  icon: Icons.hourglass_bottom_rounded,
                  isArabic: isArabic,
                  color: FanoosColors.secondary,
                  onTap: () =>
                      FanoosRouter.go(context, FanoosRoutes.parentScreentime),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // "نشاط النهاردة" Timeline
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'نشاط النهاردة' : "Today's Activity",
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < timeline.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: timeline[i].$3,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (i < timeline.length - 1)
                            Container(
                              width: 2,
                              height: 26,
                              color: FanoosColors.border,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              timeline[i].$1,
                              style: FanoosTypography.parentBody(
                                isArabic: isArabic,
                                size: 14,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              timeline[i].$2,
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
