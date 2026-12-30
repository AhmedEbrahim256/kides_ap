import 'package:flutter/material.dart';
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
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../widgets/parent_shell.dart';
import '../widgets/worksheet_preview_sheet.dart';

/// `/parent/curriculum` — 3-step selector: Grade -> Subject -> Lesson list by unit
/// with status chips (available / generated / pending review), search box, and Manage action.
class ParentCurriculumScreen extends StatefulWidget {
  const ParentCurriculumScreen({super.key});

  @override
  State<ParentCurriculumScreen> createState() => _ParentCurriculumScreenState();
}

class _ParentCurriculumScreenState extends State<ParentCurriculumScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedGrade = 'P1';
  String _selectedWorldId = 'math';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openManageSheet(
    BuildContext context,
    FanoosAppState appState,
    FanoosLessonItem lesson,
    bool isArabic,
  ) {
    showFanoosBottomSheet(
      context,
      title: lesson.title(isArabic),
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FanoosButton(
            label: isArabic
                ? 'إنشاء / تخصيص بالذكاء الاصطناعي'
                : 'Generate / Customize with AI',
            icon: Icons.auto_awesome_rounded,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              Navigator.of(context).pop();
              appState.setGeneratePrefill(lesson.id);
              FanoosRouter.go(context, FanoosRoutes.parentGenerate);
            },
          ),
          const SizedBox(height: 10),
          FanoosButton(
            label: isArabic ? 'معاينة ورقة العمل (A4)' : 'Preview A4 Worksheet',
            icon: Icons.description_outlined,
            variant: FanoosButtonVariant.secondary,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              Navigator.of(context).pop();
              showA4WorksheetSheet(
                context,
                lessonTitle: lesson.title(isArabic),
                isArabic: isArabic,
              );
            },
          ),
          const SizedBox(height: 10),
          FanoosButton(
            label: isArabic ? 'نشر واعتماد للطفل' : 'Approve & Publish',
            icon: Icons.check_circle_outline_rounded,
            variant: FanoosButtonVariant.ghost,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              appState.setCurriculumStatus(
                lesson.id,
                CurriculumLessonStatus.generated,
              );
              Navigator.of(context).pop();
              showFanoosToast(
                context,
                message: isArabic
                    ? 'الدرس متاح الآن للطفل!'
                    : 'Lesson published for child!',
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

    final grades = [
      ('Pre', isArabic ? 'تمهيدي' : 'Preschool'),
      ('KG1', 'KG1'),
      ('KG2', 'KG2'),
      ('P1', isArabic ? '١ ابتدائي' : 'P1'),
      ('P2', isArabic ? '٢ ابتدائي' : 'P2'),
      ('P3', isArabic ? '٣ ابتدائي' : 'P3'),
      ('P4', isArabic ? '٤ ابتدائي' : 'P4'),
      ('P5', isArabic ? '٥ ابتدائي' : 'P5'),
      ('P6', isArabic ? '٦ ابتدائي' : 'P6'),
    ];

    final worldLessons = EgyptianCurriculumData.lessonsForWorld(_selectedWorldId)
        .where((l) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return l.titleAr.toLowerCase().contains(q) ||
          l.titleEn.toLowerCase().contains(q);
    }).toList();

    return ParentShell(
      routePath: FanoosRoutes.parentCurriculum,
      titleAr: 'المنهج المصري',
      titleEn: 'Curriculum',
      navIndex: 2,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search box
          FanoosTextField(
            controller: _searchController,
            isArabic: isArabic,
            hintText: isArabic ? 'ابحث عن درس...' : 'Search lessons...',
            prefixIcon: Icons.search_rounded,
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: 14),

          // Step 1: Grade Selector
          Text(
            isArabic ? '١. اختار الصف الدراسي' : '1. Select Grade',
            style: FanoosTypography.parentHeading(isArabic: isArabic, size: 16),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: grades.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final (id, label) = grades[i];
                return FanoosChip(
                  label: label,
                  isArabic: isArabic,
                  selected: _selectedGrade == id,
                  onTap: () => setState(() => _selectedGrade = id),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Step 2: Subject Cards
          Text(
            isArabic ? '٢. اختار المادة' : '2. Select Subject',
            style: FanoosTypography.parentHeading(isArabic: isArabic, size: 16),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: FanoosColors.worlds.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final world = FanoosColors.worlds[index];
                final selected = _selectedWorldId == world.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedWorldId = world.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 132,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected ? world.main : FanoosColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? world.main : FanoosColors.border,
                        width: 2,
                      ),
                      boxShadow: FanoosShadows.softCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isArabic ? world.nameAr : world.nameEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FanoosTypography.parentBody(
                            isArabic: isArabic,
                            size: 14,
                            weight: FontWeight.w800,
                            color: selected ? Colors.white : FanoosColors.text,
                          ),
                        ),
                        Text(
                          _selectedGrade,
                          style: FanoosTypography.numeric(
                            fontSize: 11,
                            color: selected
                                ? Colors.white.withValues(alpha: 0.85)
                                : FanoosColors.mutedText,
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

          // Step 3: Lesson List by Unit with Status Chips + Manage
          Text(
            isArabic ? '٣. دروس الوحدة' : '3. Unit Lessons',
            style: FanoosTypography.parentHeading(isArabic: isArabic, size: 16),
          ),
          const SizedBox(height: 8),
          if (worldLessons.isEmpty)
            FanoosCard(
              child: Text(
                isArabic
                    ? 'لا توجد دروس مطابقة للبحث.'
                    : 'No matching lessons found.',
                textAlign: TextAlign.center,
                style: FanoosTypography.parentBody(
                  isArabic: isArabic,
                  color: FanoosColors.mutedText,
                ),
              ),
            )
          else
            ...worldLessons.map((lesson) {
              final status = appState.curriculumStatusFor(lesson.id);
              final (statusLabel, statusBg, statusFg) = switch (status) {
                CurriculumLessonStatus.available => (
                    isArabic ? 'متاح' : 'Available',
                    FanoosColors.surfaceAlt,
                    FanoosColors.primary,
                  ),
                CurriculumLessonStatus.generated => (
                    isArabic ? 'تم إنشاؤه' : 'Generated',
                    FanoosColors.successLight,
                    FanoosColors.successDark,
                  ),
                CurriculumLessonStatus.pendingReview => (
                    isArabic ? 'قيد المراجعة' : 'Pending Review',
                    FanoosColors.accentLight,
                    FanoosColors.accentDark,
                  ),
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FanoosCard(
                  padding: const EdgeInsets.all(14),
                  shadows: FanoosShadows.softCard,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lesson.title(isArabic),
                              style: FanoosTypography.parentHeading(
                                isArabic: isArabic,
                                size: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: FanoosRadii.chipBorderRadius,
                              ),
                              child: Text(
                                statusLabel,
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 11,
                                  color: statusFg,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FanoosButton(
                        label: isArabic ? 'إدارة' : 'Manage',
                        variant: FanoosButtonVariant.ghost,
                        isChildMode: false,
                        fullWidth: false,
                        isArabic: isArabic,
                        onPressed: () =>
                            _openManageSheet(context, appState, lesson, isArabic),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
