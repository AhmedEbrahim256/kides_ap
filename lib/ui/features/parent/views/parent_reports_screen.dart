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
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/fanoos_logo.dart';
import '../widgets/parent_charts.dart';
import '../widgets/parent_shell.dart';

/// `/parent/reports` — Weekly Report with date switcher, summary cards, charts,
/// achievements, "areas for improvement" with suggested lessons, and PDF preview modal.
class ParentReportsScreen extends StatefulWidget {
  const ParentReportsScreen({super.key});

  @override
  State<ParentReportsScreen> createState() => _ParentReportsScreenState();
}

class _ParentReportsScreenState extends State<ParentReportsScreen> {
  int _weekOffset = 0; // 0 = This week, -1 = Last week, etc.

  void _openPdfPreviewModal(
    BuildContext context,
    FanoosAppState appState,
    bool isArabic,
    String weekLabel,
  ) {
    showFanoosBottomSheet(
      context,
      title: isArabic ? 'معاينة التقرير PDF' : 'PDF Report Preview',
      isArabic: isArabic,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: FanoosColors.parentBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: FanoosColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FanoosLogo(size: 26, showWordmark: true),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        weekLabel,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),
                Text(
                  isArabic
                      ? 'تقرير أداء ${appState.childName}'
                      : '${appState.childName} Weekly Summary',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? '• إجمالي المذاكرة: ٢٤٥ دقيقة\n• الدروس المكتملة: ١٤ درساً\n• متوسط الدقة: ٨٨٪'
                      : '• Study Time: 245 min\n• Lessons Completed: 14\n• Accuracy: 88%',
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FanoosButton(
            label: isArabic ? 'حفظ ومشاركة PDF' : 'Save & Share PDF',
            icon: Icons.download_rounded,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              Navigator.of(context).pop();
              showFanoosToast(
                context,
                message: isArabic
                    ? 'تم تحميل التقرير الأسبوعي PDF!'
                    : 'Weekly PDF report downloaded!',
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

    final weekLabelsAr = [
      'هذا الأسبوع (٢٧ نوفمبر – ٣ ديسمبر)',
      'الأسبوع الماضي (٢٠ – ٢٦ نوفمبر)',
      '١٣ – ١٩ نوفمبر',
    ];
    final weekLabelsEn = [
      'This Week (Nov 27 – Dec 3)',
      'Last Week (Nov 20 – 26)',
      'Nov 13 – 19',
    ];
    final weekIdx = (-_weekOffset).clamp(0, 2);
    final weekLabel = isArabic ? weekLabelsAr[weekIdx] : weekLabelsEn[weekIdx];

    final chartValues = weekIdx == 0
        ? const [40.0, 32.0, 48.0, 25.0, 50.0]
        : (weekIdx == 1
            ? const [30.0, 44.0, 36.0, 22.0, 40.0]
            : const [25.0, 35.0, 30.0, 28.0, 34.0]);

    final worldShort = isArabic
        ? ['حساب', 'علوم', 'عربي', 'إنجليزي', 'اكتشاف']
        : ['Math', 'Sci', 'Ar', 'En', 'Disc'];

    return ParentShell(
      routePath: FanoosRoutes.parentReports,
      titleAr: 'التقارير',
      titleEn: 'Reports',
      navIndex: 3,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Date Switcher
          FanoosCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shadows: FanoosShadows.softCard,
            child: Row(
              children: [
                IconButton(
                  tooltip: isArabic ? 'الأسبوع السابق' : 'Previous week',
                  onPressed: _weekOffset > -2
                      ? () => setState(() => _weekOffset--)
                      : null,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
                Expanded(
                  child: Text(
                    weekLabel,
                    textAlign: TextAlign.center,
                    style: FanoosTypography.parentBody(
                      isArabic: isArabic,
                      size: 14,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: isArabic ? 'الأسبوع التالي' : 'Next week',
                  onPressed: _weekOffset < 0
                      ? () => setState(() => _weekOffset++)
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Summary Cards
          Row(
            children: [
              Expanded(
                child: FanoosStatCard(
                  label: isArabic ? 'دقائق التعلم' : 'Study Mins',
                  value: weekIdx == 0 ? '245' : '198',
                  icon: Icons.timer_rounded,
                  isArabic: isArabic,
                  trendLabel: '+14%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FanoosStatCard(
                  label: isArabic ? 'متوسط الدقة' : 'Accuracy',
                  value: weekIdx == 0 ? '88%' : '82%',
                  icon: Icons.verified_rounded,
                  isArabic: isArabic,
                  color: FanoosColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Bar Chart per Subject
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'الدقائق حسب المادة'
                      : 'Minutes by Subject',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 12),
                ParentWeeklyBarChart(
                  values: chartValues,
                  labels: worldShort,
                  barColor: FanoosColors.secondary,
                  unit: isArabic ? 'د' : 'm',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Achievements
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الإنجازات' : 'Achievements',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 10),
                for (final item in (isArabic
                    ? [
                        'أتم ٥ أيام متتالية من المذاكرة',
                        'حصل على ٣ نجوم في الأعداد ١–١٠',
                      ]
                    : [
                        'Completed 5-day learning streak',
                        'Earned 3 stars in Numbers 1-10',
                      ]))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          color: FanoosColors.accentDark,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: FanoosTypography.parentBody(
                              isArabic: isArabic,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Areas for improvement with suggested lessons
          FanoosCard(
            color: FanoosColors.accentLight,
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'نقاط تحتاج تحسين' : 'Areas for Improvement',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                    color: FanoosColors.accentDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? 'يُنصح بمراجعة درس "الأشكال" و"حرف الباء" بتمارين إضافية.'
                      : 'Suggested extra practice on "Shapes" and "Letter Baa".',
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: Text(
                        isArabic ? 'إنشاء تمرين للأشكال' : 'Practice Shapes',
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                          color: FanoosColors.primary,
                        ),
                      ),
                      backgroundColor: FanoosColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: FanoosRadii.chipBorderRadius,
                      ),
                      onPressed: () {
                        appState.setGeneratePrefill('math-shapes');
                        FanoosRouter.go(context, FanoosRoutes.parentGenerate);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          FanoosButton(
            label: isArabic ? 'تحميل تقرير PDF' : 'Download PDF Report',
            icon: Icons.picture_as_pdf_rounded,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () =>
                _openPdfPreviewModal(context, appState, isArabic, weekLabel),
          ),
        ],
      ),
    );
  }
}
