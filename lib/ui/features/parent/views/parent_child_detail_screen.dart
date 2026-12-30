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
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/animal_avatars.dart';
import '../widgets/parent_charts.dart';
import '../widgets/parent_shell.dart';

/// `/parent/child/:id` — Detailed Child Progress with Overview / Subjects / Skills tabs,
/// line chart, 5-axis radar chart, mastered vs needs-attention skills, and recent activity.
class ParentChildDetailScreen extends StatefulWidget {
  const ParentChildDetailScreen({
    super.key,
    required this.childId,
  });

  final String childId;

  @override
  State<ParentChildDetailScreen> createState() =>
      _ParentChildDetailScreenState();
}

class _ParentChildDetailScreenState extends State<ParentChildDetailScreen> {
  int _selectedTab = 0; // 0: Overview, 1: Subjects, 2: Skills

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final child = appState.children.firstWhere(
      (c) => c.id == widget.childId,
      orElse: () => appState.activeChild,
    );

    final tabs = isArabic
        ? ['نظرة عامة', 'المواد', 'المهارات']
        : ['Overview', 'Subjects', 'Skills'];

    final worldLabels = isArabic
        ? ['حساب', 'علوم', 'عربي', 'إنجليزي', 'اكتشاف']
        : ['Math', 'Science', 'Arabic', 'English', 'Discovery'];

    const worldScores = [0.85, 0.72, 0.78, 0.65, 0.80];

    return ParentShell(
      routePath: FanoosRoutes.parentChild(widget.childId),
      titleAr: 'تقدم ${child.nickname}',
      titleEn: "${child.nickname}'s Progress",
      backRoute: FanoosRoutes.parentChildren,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Child summary header card
          FanoosCard(
            padding: const EdgeInsets.all(14),
            shadows: FanoosShadows.softCard,
            child: Row(
              children: [
                AnimalAvatarView(avatar: child.avatar, size: 56, selected: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.nickname,
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 18,
                        ),
                      ),
                      Text(
                        child.gradeLabel(isArabic),
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 14,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                FanoosXpChip(xp: child.xp, compact: true),
              ],
            ),
          ),
          const SizedBox(height: 12),

          FanoosTabs(
            tabs: tabs,
            selectedIndex: _selectedTab,
            isArabic: isArabic,
            onChanged: (i) => setState(() => _selectedTab = i),
          ),
          const SizedBox(height: 14),

          if (_selectedTab == 0) ...[
            // Progress Line Chart
            FanoosCard(
              padding: const EdgeInsets.all(16),
              shadows: FanoosShadows.softCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? 'منحنى التقدم الأسبوعي'
                        : 'Weekly Progress Trend',
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 17,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ParentProgressLineChart(
                    points: const [0.32, 0.45, 0.58, 0.64, 0.79, 0.86],
                    labels: isArabic
                        ? ['أ١', 'أ٢', 'أ٣', 'أ٤', 'أ٥', 'أ٦']
                        : ['W1', 'W2', 'W3', 'W4', 'W5', 'W6'],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Recent Activity
            FanoosCard(
              padding: const EdgeInsets.all(16),
              shadows: FanoosShadows.softCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'النشاط الأخير' : 'Recent Activity',
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 17,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ActivityTile(
                    title: isArabic ? 'الجمع — مملكة الأرقام' : 'Addition — Math',
                    subtitle: isArabic ? '٣ نجوم • ٨٥٪ دقة' : '3 stars • 85% accuracy',
                    color: FanoosColors.mathKingdom.main,
                    isArabic: isArabic,
                  ),
                  const SizedBox(height: 8),
                  _ActivityTile(
                    title: isArabic ? 'الحواس الخمس — كوكب العلوم' : 'Five Senses — Science',
                    subtitle: isArabic ? 'شاهد الكرتون' : 'Watched cartoon',
                    color: FanoosColors.sciencePlanet.main,
                    isArabic: isArabic,
                  ),
                ],
              ),
            ),
          ] else if (_selectedTab == 1) ...[
            // Radar Chart of Subject Performance
            FanoosCard(
              padding: const EdgeInsets.all(16),
              shadows: FanoosShadows.softCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? 'مقارنة الأداء حسب المادة'
                        : 'Subject Performance Radar',
                    style: FanoosTypography.parentHeading(
                      isArabic: isArabic,
                      size: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ParentSubjectRadarChart(
                      scores: worldScores,
                      labels: worldLabels,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...List.generate(FanoosColors.worlds.length, (i) {
              final w = FanoosColors.worlds[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FanoosReportCard(
                  title: isArabic ? w.nameAr : w.nameEn,
                  summary: isArabic
                      ? 'مستوى الفهم والتفاعل في ${w.nameAr}'
                      : 'Mastery & engagement in ${w.nameEn}',
                  masteryPercent: worldScores[i],
                  world: w,
                  isArabic: isArabic,
                ),
              );
            }),
          ] else ...[
            // Skills tab: "مهارات أتقنها" (green) & "تحتاج اهتمام" (orange) + "اقترح تمارين"
            FanoosCard(
              padding: const EdgeInsets.all(16),
              shadows: FanoosShadows.softCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: FanoosColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isArabic ? 'مهارات أتقنها' : 'Mastered Skills',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 17,
                          color: FanoosColors.successDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final s in (isArabic
                      ? ['عد الأرقام ١–١٠', 'تمييز الحواس الخمس', 'حرف الألف']
                      : ['Counting 1-10', 'Five Senses', 'Letter Alef']))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: FanoosColors.successLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.done_all_rounded,
                              size: 18,
                              color: FanoosColors.successDark,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s,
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
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FanoosCard(
              padding: const EdgeInsets.all(16),
              shadows: FanoosShadows.softCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.priority_high_rounded,
                        color: FanoosColors.accentDark,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isArabic ? 'تحتاج اهتمام' : 'Needs Attention',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 17,
                          color: FanoosColors.accentDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final s in (isArabic
                      ? ['الأشكال الهندسية', 'الكلمات الإنجليزية']
                      : ['Geometric Shapes', 'English Vocabulary']))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: FanoosColors.accentLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: FanoosColors.accentDark,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s,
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
                    ),
                  const SizedBox(height: 8),
                  FanoosButton(
                    label: isArabic ? 'اقترح تمارين' : 'Suggest Exercises',
                    icon: Icons.auto_awesome_rounded,
                    isChildMode: false,
                    color: FanoosColors.accentDark,
                    isArabic: isArabic,
                    onPressed: () {
                      appState.setGeneratePrefill('math-shapes');
                      FanoosRouter.go(context, FanoosRoutes.parentGenerate);
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isArabic,
  });

  final String title;
  final String subtitle;
  final Color color;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FanoosColors.parentBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: FanoosRadii.chipBorderRadius,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                    weight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: FanoosTypography.caption(isArabic: isArabic, size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
