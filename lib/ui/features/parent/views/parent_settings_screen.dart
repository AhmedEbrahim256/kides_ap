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
import '../widgets/parent_shell.dart';

/// `/parent/settings` — Child profiles, notifications, live AR/EN RTL/LTR language toggle,
/// privacy controls (no ads, no chat, no external links, export/delete data), change PIN,
/// subscription entry, help, and logout.
class ParentSettingsScreen extends StatelessWidget {
  const ParentSettingsScreen({super.key});

  void _openChangePinSheet(
    BuildContext context,
    FanoosAppState appState,
    bool isArabic,
  ) {
    final pinCtrl = TextEditingController();
    showFanoosBottomSheet(
      context,
      title: isArabic ? 'تغيير الرقم السري' : 'Change Parent PIN',
      isArabic: isArabic,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FanoosTextField(
            controller: pinCtrl,
            isArabic: isArabic,
            keyboardType: TextInputType.number,
            label: isArabic ? 'الرقم السري الجديد (٤ أرقام)' : 'New 4-Digit PIN',
            hintText: '1234',
          ),
          const SizedBox(height: 14),
          FanoosButton(
            label: isArabic ? 'حفظ الرقم السري' : 'Save PIN',
            isChildMode: false,
            isArabic: isArabic,
            onPressed: () {
              final pin = pinCtrl.text.trim();
              if (pin.length == 4) {
                appState.setParentPin(pin);
                Navigator.of(context).pop();
                showFanoosToast(
                  context,
                  message: isArabic
                      ? 'تم تغيير الرقم السري بنجاح!'
                      : 'PIN updated successfully!',
                  isArabic: isArabic,
                );
              }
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

    return ParentShell(
      routePath: FanoosRoutes.parentSettings,
      titleAr: 'الإعدادات',
      titleEn: 'Settings',
      navIndex: 4,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Child Profiles + Language
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              children: [
                _SettingsNavRow(
                  icon: Icons.family_restroom_rounded,
                  title: isArabic ? 'ملفات الأطفال' : 'Child Profiles',
                  subtitle: isArabic
                      ? '${appState.children.length} طفل مسجل'
                      : '${appState.children.length} child profile(s)',
                  isArabic: isArabic,
                  onTap: () =>
                      FanoosRouter.go(context, FanoosRoutes.parentChildren),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(
                      Icons.translate_rounded,
                      color: FanoosColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'اللغة (العربية RTL / English LTR)'
                                : 'Language (Arabic RTL / English LTR)',
                            style: FanoosTypography.parentBody(
                              isArabic: isArabic,
                              size: 14,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            isArabic ? 'الحالية: العربية' : 'Current: English',
                            style: FanoosTypography.caption(
                              isArabic: isArabic,
                              size: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FanoosToggle(
                      value: !isArabic,
                      onChanged: (_) => appState.toggleLanguage(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Notifications Toggles
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'التنبيهات' : 'Notifications',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsToggle(
                  label: isArabic ? 'ملخص التقرير الأسبوعي' : 'Weekly Report',
                  value: appState.weeklyReportNotif,
                  isArabic: isArabic,
                  onChanged: (v) =>
                      appState.setNotificationPrefs(weeklyReport: v),
                ),
                _SettingsToggle(
                  label: isArabic ? 'تذكير وقت المذاكرة' : 'Study Reminders',
                  value: appState.studyReminderNotif,
                  isArabic: isArabic,
                  onChanged: (v) =>
                      appState.setNotificationPrefs(studyReminder: v),
                ),
                _SettingsToggle(
                  label: isArabic ? 'إشعارات الإنجازات' : 'Achievement Alerts',
                  value: appState.achievementNotif,
                  isArabic: isArabic,
                  onChanged: (v) =>
                      appState.setNotificationPrefs(achievement: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Privacy & Child Safety Controls
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الخصوصية والأمان' : 'Privacy & Child Safety',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FanoosChip(
                      label: isArabic ? 'بدون إعلانات ✓' : 'No Ads ✓',
                      isArabic: isArabic,
                      selected: true,
                      color: FanoosColors.success,
                    ),
                    FanoosChip(
                      label: isArabic ? 'بدون دردشة ✓' : 'No Chat ✓',
                      isArabic: isArabic,
                      selected: true,
                      color: FanoosColors.success,
                    ),
                    FanoosChip(
                      label:
                          isArabic ? 'بدون روابط خارجية ✓' : 'No External Links ✓',
                      isArabic: isArabic,
                      selected: true,
                      color: FanoosColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FanoosButton(
                        label: isArabic ? 'تصدير البيانات' : 'Export Data',
                        variant: FanoosButtonVariant.ghost,
                        isChildMode: false,
                        isArabic: isArabic,
                        onPressed: () => showFanoosToast(
                          context,
                          message: isArabic
                              ? 'تم تجهيز ملف تصدير البيانات!'
                              : 'Data export archive ready!',
                          isArabic: isArabic,
                          type: FanoosToastType.info,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FanoosButton(
                        label: isArabic ? 'حذف البيانات' : 'Delete Data',
                        variant: FanoosButtonVariant.ghost,
                        color: FanoosColors.softErrorDark,
                        isChildMode: false,
                        isArabic: isArabic,
                        onPressed: () => showFanoosModalDialog(
                          context,
                          title: isArabic
                              ? 'حذف بيانات الحساب؟'
                              : 'Delete account data?',
                          body: isArabic
                              ? 'يمكنك إلغاء الطلب أو تأكيد مسح بيانات التدريب.'
                              : 'This will remove saved progress data.',
                          isArabic: isArabic,
                          isChildMode: false,
                          pose: null,
                          primaryLabel: isArabic ? 'إلغاء' : 'Cancel',
                          secondaryLabel: isArabic ? 'تأكيد الحذف' : 'Delete',
                          onPrimary: () {},
                          onSecondary: () {
                            Navigator.of(context).pop();
                            showFanoosToast(
                              context,
                              message: isArabic
                                  ? 'تم استلام طلب حذف البيانات'
                                  : 'Data deletion request logged',
                              isArabic: isArabic,
                              type: FanoosToastType.info,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Security, Subscription, Help, Logout
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              children: [
                _SettingsNavRow(
                  icon: Icons.lock_outline_rounded,
                  title: isArabic ? 'تغيير الرقم السري' : 'Change Parent PIN',
                  subtitle: '••••',
                  isArabic: isArabic,
                  onTap: () => _openChangePinSheet(context, appState, isArabic),
                ),
                const Divider(height: 18),
                _SettingsNavRow(
                  icon: Icons.workspace_premium_rounded,
                  title: isArabic ? 'الاشتراك والباقات' : 'Subscription Plan',
                  subtitle: switch (appState.subscriptionPlan) {
                    FanoosSubscriptionPlan.free =>
                      isArabic ? 'الباقة المجانية' : 'Free Plan',
                    FanoosSubscriptionPlan.monthly =>
                      isArabic ? 'الباقة الشهرية' : 'Monthly Plan',
                    FanoosSubscriptionPlan.yearly =>
                      isArabic ? 'الباقة السنوية' : 'Yearly Plan',
                  },
                  isArabic: isArabic,
                  onTap: () => FanoosRouter.go(
                    context,
                    FanoosRoutes.parentSubscription,
                  ),
                ),
                const Divider(height: 18),
                _SettingsNavRow(
                  icon: Icons.help_outline_rounded,
                  title: isArabic ? 'المساعدة والدعم' : 'Help & Support',
                  subtitle: 'support@fanoos.app',
                  isArabic: isArabic,
                  onTap: () => showFanoosModalDialog(
                    context,
                    title: isArabic ? 'فريق دعم فانوس' : 'Fanoos Support',
                    body: isArabic
                        ? 'راسلنا في أي وقت على support@fanoos.app'
                        : 'Reach us anytime at support@fanoos.app',
                    isArabic: isArabic,
                    isChildMode: false,
                    pose: null,
                    primaryLabel: isArabic ? 'حسناً' : 'OK',
                    onPrimary: () {},
                  ),
                ),
                const Divider(height: 18),
                _SettingsNavRow(
                  icon: Icons.logout_rounded,
                  title: isArabic ? 'تسجيل الخروج' : 'Logout',
                  subtitle: isArabic ? 'العودة لشاشة البداية' : 'Exit account',
                  color: FanoosColors.softErrorDark,
                  isArabic: isArabic,
                  onTap: () => FanoosRouter.go(context, FanoosRoutes.welcome),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isArabic,
    required this.onTap,
    this.color = FanoosColors.primary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isArabic;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: FanoosSizes.parentMinTouch),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FanoosTypography.parentBody(
                      isArabic: isArabic,
                      size: 15,
                      weight: FontWeight.w700,
                      color: color == FanoosColors.softErrorDark
                          ? FanoosColors.softErrorDark
                          : FanoosColors.text,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: FanoosTypography.caption(
                      isArabic: isArabic,
                      size: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: FanoosColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  const _SettingsToggle({
    required this.label,
    required this.value,
    required this.isArabic,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final bool isArabic;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 14,
              weight: FontWeight.w600,
            ),
          ),
        ),
        FanoosToggle(value: value, onChanged: onChanged),
      ],
    );
  }
}
