import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/onboarding_illustrations.dart';

/// `/level` — Auto-suggests the curriculum level from the child's age while letting
/// the parent choose Toddler, Preschool, Kindergarten, or Primary 1-6.
class LevelScreen extends StatelessWidget {
  const LevelScreen({
    super.key,
    this.addChildMode = false,
  });

  final bool addChildMode;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final (suggestedStage, suggestedGrade) =
        FanoosAppState.suggestLevelForAge(appState.draftAge);

    final stages = [
      (
        stage: FanoosLevelStage.toddler,
        title: isArabic ? 'خطواتي الأولى' : 'Toddler',
        ageRange: isArabic ? '١ – ٣ سنوات' : '1 - 3 years',
        color: FanoosColors.accent,
      ),
      (
        stage: FanoosLevelStage.preschool,
        title: isArabic ? 'تمهيدي (ما قبل المدرسة)' : 'Preschool',
        ageRange: isArabic ? '٣ – ٥ سنوات' : '3 - 5 years',
        color: FanoosColors.arabicGarden.main,
      ),
      (
        stage: FanoosLevelStage.kindergarten,
        title: isArabic ? 'كي جي (KG1 / KG2)' : 'Kindergarten',
        ageRange: isArabic ? '٥ – ٦ سنوات' : '5 - 6 years',
        color: FanoosColors.englishAdventure.main,
      ),
      (
        stage: FanoosLevelStage.primary,
        title: isArabic ? 'المرحلة الابتدائية' : 'Primary School',
        ageRange: isArabic ? 'الصف ١ إلى ٦ ابتدائي' : 'Primary 1 to 6',
        color: FanoosColors.primary,
      ),
    ];

    return Scaffold(
      body: FanoosScenicBackground(
        showHills: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    FanoosIconButton(
                      icon: Icons.arrow_back_rounded,
                      isChildMode: false,
                      onPressed: () {
                        final target = addChildMode
                            ? '${FanoosRoutes.childSetup}?mode=add'
                            : FanoosRoutes.childSetup;
                        FanoosRouter.go(context, target);
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'المرحلة الدراسية' : 'Learning Level',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isArabic
                            ? 'اقترحنا المستوى المناسب لعمر ${appState.draftAge} سنوات'
                            : 'Suggested level for age ${appState.draftAge}',
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 15,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...stages.map((item) {
                        final selected = appState.draftStage == item.stage;
                        final isSuggested = suggestedStage == item.stage;
                        final tint = FanoosColors.lighterTint(item.color);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => appState.updateDraftLevel(
                              item.stage,
                              primaryGrade: item.stage == FanoosLevelStage.primary
                                  ? (appState.draftStage ==
                                          FanoosLevelStage.primary
                                      ? appState.draftPrimaryGrade
                                      : suggestedGrade)
                                  : null,
                            ),
                            borderRadius: FanoosRadii.cardBorderRadius,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: selected ? tint : FanoosColors.surface,
                                borderRadius: FanoosRadii.cardBorderRadius,
                                border: Border.all(
                                  color: selected
                                      ? item.color
                                      : FanoosColors.border,
                                  width: selected ? 2.6 : 1.6,
                                ),
                                boxShadow: selected
                                    ? FanoosShadows.card
                                    : FanoosShadows.softCard,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      LevelStageIllustration(
                                        stage: item.stage,
                                        size: 60,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (isSuggested)
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: FanoosColors.accentLight,
                                                  borderRadius: FanoosRadii
                                                      .chipBorderRadius,
                                                ),
                                                child: Text(
                                                  isArabic
                                                      ? 'مُقترح لطفلك'
                                                      : 'Suggested',
                                                  style: FanoosTypography.caption(
                                                    isArabic: isArabic,
                                                    size: 11,
                                                    color:
                                                        FanoosColors.accentDark,
                                                    weight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            Text(
                                              item.title,
                                              style: FanoosTypography
                                                  .parentHeading(
                                                isArabic: isArabic,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.ageRange,
                                              style:
                                                  FanoosTypography.parentBody(
                                                isArabic: isArabic,
                                                size: 14,
                                                color: FanoosColors.mutedText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        selected
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                        color: selected
                                            ? item.color
                                            : FanoosColors.border,
                                        size: 28,
                                      ),
                                    ],
                                  ),
                                  // Second row of 6 small chips for Primary 1..6
                                  if (item.stage ==
                                      FanoosLevelStage.primary) ...[
                                    const SizedBox(height: 14),
                                    Row(
                                      children: List.generate(6, (idx) {
                                        final grade = idx + 1;
                                        final chipActive =
                                            appState.draftStage ==
                                                    FanoosLevelStage.primary &&
                                                appState.draftPrimaryGrade ==
                                                    grade;
                                        return Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 3),
                                            child: GestureDetector(
                                              onTap: () =>
                                                  appState.updateDraftLevel(
                                                FanoosLevelStage.primary,
                                                primaryGrade: grade,
                                              ),
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                    milliseconds: 180),
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: chipActive
                                                      ? item.color
                                                      : FanoosColors.surface,
                                                  borderRadius: FanoosRadii
                                                      .chipBorderRadius,
                                                  border: Border.all(
                                                    color: chipActive
                                                        ? item.color
                                                        : FanoosColors.border,
                                                    width: 1.8,
                                                  ),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  isArabic
                                                      ? '$grade'
                                                      : 'P$grade',
                                                  style:
                                                      FanoosTypography.numeric(
                                                    fontSize: 15,
                                                    color: chipActive
                                                        ? Colors.white
                                                        : FanoosColors.text,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: FanoosButton(
                  label: addChildMode
                      ? (isArabic ? 'حفظ وإضافة الطفل' : 'Save & Add Child')
                      : (isArabic ? 'التالي: رمز الأمان' : 'Next: Parent PIN'),
                  isArabic: isArabic,
                  onPressed: () {
                    if (addChildMode) {
                      final added =
                          appState.commitDraftChild(addAsNew: true);
                      showFanoosToast(
                        context,
                        message: isArabic
                            ? 'تمت إضافة ${added.nickname} بنجاح!'
                            : '${added.nickname} added!',
                        isArabic: isArabic,
                      );
                      FanoosRouter.go(context, FanoosRoutes.parentChildren);
                    } else {
                      FanoosRouter.go(context, FanoosRoutes.pinSetup);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
