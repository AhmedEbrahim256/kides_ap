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
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/animal_avatars.dart';
import '../widgets/parent_shell.dart';

/// `/parent/children` — Child profile cards with age, grade, level, quick stats,
/// inline Edit sheet, and big "إضافة طفل" button reusing /child-setup?mode=add.
class ParentChildrenScreen extends StatelessWidget {
  const ParentChildrenScreen({super.key});

  void _openEditSheet(
    BuildContext context,
    FanoosAppState appState,
    ChildProfile child,
    bool isArabic,
  ) {
    final nameCtrl = TextEditingController(text: child.nickname);
    FanoosAnimalAvatar selectedAvatar = child.avatar;

    showFanoosBottomSheet(
      context,
      title: isArabic ? 'تعديل ملف ${child.nickname}' : 'Edit ${child.nickname}',
      isArabic: isArabic,
      child: StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FanoosTextField(
                controller: nameCtrl,
                isArabic: isArabic,
                label: isArabic ? 'الاسم' : 'Nickname',
              ),
              const SizedBox(height: 12),
              FanoosAvatarPicker(
                selected: selectedAvatar,
                isArabic: isArabic,
                crossAxisCount: 4,
                onSelected: (a) => setModalState(() => selectedAvatar = a),
              ),
              const SizedBox(height: 14),
              FanoosButton(
                label: isArabic ? 'حفظ التغييرات' : 'Save Changes',
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () {
                  appState.updateChildProfile(
                    child.id,
                    nickname: nameCtrl.text.trim().isEmpty
                        ? child.nickname
                        : nameCtrl.text.trim(),
                    avatar: selectedAvatar,
                  );
                  Navigator.of(sheetCtx).pop();
                  showFanoosToast(
                    context,
                    message: isArabic ? 'تم تحديث الملف!' : 'Profile updated!',
                    isArabic: isArabic,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    return ParentShell(
      routePath: FanoosRoutes.parentChildren,
      titleAr: 'الأطفال',
      titleEn: 'Children',
      navIndex: 1,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...List.generate(appState.children.length, (index) {
            final child = appState.children[index];
            final level = (child.xp ~/ 80) + 1 > 4 ? (child.xp ~/ 80) + 1 : 4;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FanoosCard(
                padding: const EdgeInsets.all(16),
                shadows: FanoosShadows.softCard,
                onTap: () {
                  appState.setActiveChild(index);
                  FanoosRouter.go(context, FanoosRoutes.parentChild(child.id));
                },
                child: Column(
                  children: [
                    Row(
                      children: [
                        AnimalAvatarView(
                          avatar: child.avatar,
                          size: 60,
                          selected: index == appState.activeChildIndex,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      child.nickname,
                                      overflow: TextOverflow.ellipsis,
                                      style: FanoosTypography.parentHeading(
                                        isArabic: isArabic,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FanoosColors.surfaceAlt,
                                      borderRadius: FanoosRadii.chipBorderRadius,
                                    ),
                                    child: Text(
                                      isArabic
                                          ? 'المستوى $level'
                                          : 'Lvl $level',
                                      style: FanoosTypography.caption(
                                        isArabic: isArabic,
                                        size: 11,
                                        color: FanoosColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isArabic
                                    ? '${child.age} سنوات • ${child.gradeLabel(true)}'
                                    : '${child.age} yrs • ${child.gradeLabel(false)}',
                                style: FanoosTypography.parentBody(
                                  isArabic: isArabic,
                                  size: 14,
                                  color: FanoosColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: isArabic ? 'تعديل' : 'Edit',
                          onPressed: () =>
                              _openEditSheet(context, appState, child, isArabic),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: FanoosColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniQuickStat(
                          icon: Icons.auto_awesome_rounded,
                          color: FanoosColors.accentDark,
                          value: '${child.xp} XP',
                        ),
                        _MiniQuickStat(
                          icon: Icons.local_fire_department_rounded,
                          color: FanoosColors.arabicGarden.main,
                          value: isArabic
                              ? '${child.streakDays} أيام'
                              : '${child.streakDays}d',
                        ),
                        _MiniQuickStat(
                          icon: Icons.timer_outlined,
                          color: FanoosColors.secondaryDark,
                          value: isArabic
                              ? '${child.dailyTimeMinutes} د/يوم'
                              : '${child.dailyTimeMinutes}m/d',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          FanoosButton(
            label: isArabic ? 'إضافة طفل' : 'Add Child',
            icon: Icons.person_add_alt_1_rounded,
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              appState.startChildDraft(reset: true);
              FanoosRouter.go(context, '${FanoosRoutes.childSetup}?mode=add');
            },
          ),
        ],
      ),
    );
  }
}

class _MiniQuickStat extends StatelessWidget {
  const _MiniQuickStat({
    required this.icon,
    required this.color,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: FanoosTypography.numeric(
            fontSize: 13,
            color: FanoosColors.text,
          ),
        ),
      ],
    );
  }
}
