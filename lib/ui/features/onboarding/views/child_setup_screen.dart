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
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/onboarding_illustrations.dart';

/// `/child-setup` — 3-step child profile wizard (reusable for "Add another child").
class ChildSetupScreen extends StatefulWidget {
  const ChildSetupScreen({
    super.key,
    this.addChildMode = false,
  });

  final bool addChildMode;

  @override
  State<ChildSetupScreen> createState() => _ChildSetupScreenState();
}

class _ChildSetupScreenState extends State<ChildSetupScreen> {
  final TextEditingController _nicknameController = TextEditingController();
  int _step = 1; // 1..3
  String? _nicknameError;

  @override
  void initState() {
    super.initState();
    final state = context.read<FanoosAppState>();
    _nicknameController.text = state.draftNickname;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step > 1) {
      setState(() => _step--);
      return;
    }
    if (widget.addChildMode) {
      FanoosRouter.go(context, FanoosRoutes.parentChildren);
    } else {
      FanoosRouter.go(context, FanoosRoutes.verify);
    }
  }

  void _handleNext() {
    final appState = context.read<FanoosAppState>();
    final isArabic = appState.isArabic;

    if (_step == 1) {
      final name = _nicknameController.text.trim();
      if (name.isEmpty) {
        setState(() {
          _nicknameError = isArabic
              ? 'اكتب اسم أو لقب طفلك يا بطل'
              : "Please enter your child's nickname";
        });
        return;
      }
      appState.updateDraftBasics(nickname: name);
      setState(() {
        _nicknameError = null;
        _step = 2;
      });
      return;
    }

    if (_step == 2) {
      setState(() => _step = 3);
      return;
    }

    // Step 3 complete -> go to /level (keeping mode=add if adding child)
    final target = widget.addChildMode
        ? '${FanoosRoutes.level}?mode=add'
        : FanoosRoutes.level;
    FanoosRouter.go(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final stepLabel = isArabic
        ? 'خطوة $_step من ٣'
        : 'Step $_step of 3';

    return Scaffold(
      body: FanoosScenicBackground(
        showHills: false,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar + progress bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        FanoosIconButton(
                          icon: Icons.arrow_back_rounded,
                          isChildMode: false,
                          onPressed: _handleBack,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.addChildMode
                                    ? (isArabic
                                        ? 'إضافة طفل جديد'
                                        : 'Add Another Child')
                                    : (isArabic
                                        ? 'تجهيز ملف البطل'
                                        : 'Child Profile'),
                                style: FanoosTypography.parentHeading(
                                  isArabic: isArabic,
                                  size: 18,
                                ),
                              ),
                              Text(
                                stepLabel,
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 13,
                                  color: FanoosColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FanoosLinearProgress(
                      progress: _step / 3.0,
                      height: 10,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: switch (_step) {
                      1 => _buildStep1(appState, isArabic),
                      2 => _buildStep2(appState, isArabic),
                      _ => _buildStep3(appState, isArabic),
                    },
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: FanoosButton(
                  label: _step == 3
                      ? (isArabic ? 'التالي: المرحلة الدراسية' : 'Next: Level')
                      : (isArabic ? 'التالي' : 'Next'),
                  isArabic: isArabic,
                  onPressed: _handleNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(FanoosAppState appState, bool isArabic) {
    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isArabic ? 'اسم البطل وعمره كام؟' : "What's their name & age?",
          style: FanoosTypography.childHeading(isArabic: isArabic, size: 28),
        ),
        const SizedBox(height: 14),
        FanoosCard(
          child: FanoosTextField(
            controller: _nicknameController,
            isArabic: isArabic,
            isChildMode: true,
            label: isArabic ? 'الاسم أو اللقب' : 'Nickname',
            hintText: isArabic ? 'مثال: آدم أو لوجي' : 'e.g. Adam or Lojy',
            prefixIcon: Icons.face_rounded,
            errorText: _nicknameError,
            onChanged: (v) {
              appState.updateDraftBasics(nickname: v);
              if (_nicknameError != null) {
                setState(() => _nicknameError = null);
              }
            },
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isArabic ? 'اختار العمر (بالسنوات)' : 'Pick Age (Years)',
          style: FanoosTypography.childBody(
            isArabic: isArabic,
            size: 20,
            weight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final age = index + 1;
            final selected = appState.draftAge == age;
            return GestureDetector(
              onTap: () => appState.updateDraftBasics(age: age),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: selected ? FanoosColors.primary : FanoosColors.surface,
                  borderRadius: FanoosRadii.childButtonBorderRadius,
                  border: Border.all(
                    color: selected
                        ? FanoosColors.primaryDark
                        : FanoosColors.border,
                    width: 2,
                  ),
                  boxShadow: selected
                      ? FanoosShadows.chunky3D(FanoosColors.primaryDark)
                      : FanoosShadows.softCard,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$age',
                  style: FanoosTypography.numeric(
                    fontSize: 22,
                    color: selected ? Colors.white : FanoosColors.text,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStep2(FanoosAppState appState, bool isArabic) {
    return Column(
      key: const ValueKey('step2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isArabic ? 'اختار شخصيتك المفضلة!' : 'Choose Your Animal Avatar!',
          style: FanoosTypography.childHeading(isArabic: isArabic, size: 28),
        ),
        const SizedBox(height: 6),
        Text(
          isArabic
              ? 'الشخصية دي هتظهر في ملفك ومع فِنّي'
              : 'This friend appears on your profile & journey',
          style: FanoosTypography.parentBody(
            isArabic: isArabic,
            color: FanoosColors.mutedText,
          ),
        ),
        const SizedBox(height: 16),
        FanoosCard(
          child: FanoosAvatarPicker(
            selected: appState.draftAvatar,
            onSelected: appState.updateDraftAvatar,
            isArabic: isArabic,
            crossAxisCount: 3, // 3x4 grid for 12 animals
          ),
        ),
      ],
    );
  }

  Widget _buildStep3(FanoosAppState appState, bool isArabic) {
    const timeOptions = [15, 30, 45, 60];

    return Column(
      key: const ValueKey('step3'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isArabic ? 'بتحب تتعلّم إزاي؟' : 'How do you love to learn?',
          style: FanoosTypography.childHeading(isArabic: isArabic, size: 28),
        ),
        const SizedBox(height: 6),
        Text(
          isArabic
              ? 'اختار كل الحاجات اللي بتحبها (تقدر تختار أكتر من حاجة)'
              : 'Pick all the activities you enjoy!',
          style: FanoosTypography.parentBody(
            isArabic: isArabic,
            color: FanoosColors.mutedText,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: LearningPreference.values.map((pref) {
            final selected = appState.draftPreferences.contains(pref);
            return InkWell(
              onTap: () => appState.toggleDraftPreference(pref),
              borderRadius: FanoosRadii.childButtonBorderRadius,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? FanoosColors.primaryLight
                      : FanoosColors.surface,
                  borderRadius: FanoosRadii.childButtonBorderRadius,
                  border: Border.all(
                    color: selected
                        ? FanoosColors.primary
                        : FanoosColors.border,
                    width: 2.2,
                  ),
                  boxShadow: selected ? FanoosShadows.softCard : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LearningPrefIllustration(pref: pref, size: 40),
                    const SizedBox(width: 10),
                    Text(
                      pref.label(isArabic),
                      style: FanoosTypography.childBody(
                        isArabic: isArabic,
                        size: 20,
                        weight: FontWeight.w800,
                        color: selected
                            ? FanoosColors.primary
                            : FanoosColors.text,
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: FanoosColors.primary,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        Text(
          isArabic ? 'الوقت اليومي المفضل' : 'Preferred Daily Time',
          style: FanoosTypography.childBody(
            isArabic: isArabic,
            size: 20,
            weight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: timeOptions.map((mins) {
            final selected = appState.draftDailyMinutes == mins;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => appState.updateDraftDailyMinutes(mins),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    constraints: const BoxConstraints(
                      minHeight: FanoosSizes.childMinTouch,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? FanoosColors.secondary
                          : FanoosColors.surface,
                      borderRadius: FanoosRadii.childButtonBorderRadius,
                      border: Border.all(
                        color: selected
                            ? FanoosColors.secondaryDark
                            : FanoosColors.border,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isArabic ? '$mins د' : '${mins}m',
                      style: FanoosTypography.numeric(
                        fontSize: 17,
                        color: selected ? Colors.white : FanoosColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
