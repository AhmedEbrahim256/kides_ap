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
import '../widgets/parent_shell.dart';

/// `/parent/subscription` — Transparent 3-plan subscription cards (Free, Monthly, Yearly
/// with "الأوفر" tag), feature comparison table, current plan status, and clear cancel option.
class ParentSubscriptionScreen extends StatelessWidget {
  const ParentSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final current = appState.subscriptionPlan;

    final plans = [
      (
        plan: FanoosSubscriptionPlan.free,
        title: isArabic ? 'الباقة المجانية' : 'Free Plan',
        price: isArabic ? '٠ ج.م / شهر' : '0 EGP / mo',
        desc: isArabic
            ? 'دروس مختارة من المنهج لمتابعة طفلك'
            : 'Selected curriculum lessons for 1 child',
        badge: null,
      ),
      (
        plan: FanoosSubscriptionPlan.monthly,
        title: isArabic ? 'الباقة الشهرية' : 'Monthly Plan',
        price: isArabic ? '١٤٩ ج.م / شهر' : '149 EGP / mo',
        desc: isArabic
            ? 'كل العوالم + أوراق العمل + إنشاء دروس بالذكاء الاصطناعي'
            : 'All 5 worlds + A4 worksheets + AI lessons',
        badge: null,
      ),
      (
        plan: FanoosSubscriptionPlan.yearly,
        title: isArabic ? 'الباقة السنوية' : 'Yearly Plan',
        price: isArabic ? '٩٩٩ ج.م / سنة' : '999 EGP / yr',
        desc: isArabic
            ? 'نفس المميزات كاملة لـ ٤ أطفال بتوفير ٤٤٪'
            : 'Full access for up to 4 children — save 44%',
        badge: isArabic ? 'الأوفر' : 'Best Value',
      ),
    ];

    final comparisonRows = [
      (isArabic ? 'العوالم الخمسة كاملة' : 'All 5 Worlds', false, true, true),
      (isArabic ? 'أوراق عمل A4' : 'A4 Worksheets', false, true, true),
      (isArabic ? 'إنشاء دروس ذكية' : 'AI Lesson Gen', false, true, true),
      (isArabic ? 'تعدد الأطفال' : 'Multiple Kids', false, true, true),
      (isArabic ? 'بدون نت (أوفلاين)' : 'Offline Mode', false, true, true),
    ];

    return ParentShell(
      routePath: FanoosRoutes.parentSubscription,
      titleAr: 'الاشتراك',
      titleEn: 'Subscription',
      backRoute: FanoosRoutes.parentSettings,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 3 Plan Cards
          ...plans.map((p) {
            final isCurrent = current == p.plan;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FanoosCard(
                padding: const EdgeInsets.all(16),
                color: isCurrent ? FanoosColors.surfaceAlt : FanoosColors.surface,
                border: Border.all(
                  color: isCurrent ? FanoosColors.primary : FanoosColors.border,
                  width: isCurrent ? 2.4 : 1.4,
                ),
                shadows: FanoosShadows.softCard,
                onTap: () {
                  appState.setSubscriptionPlan(p.plan);
                  showFanoosToast(
                    context,
                    message: isArabic
                        ? 'تم تفعيل ${p.title}'
                        : 'Switched to ${p.title}',
                    isArabic: isArabic,
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.title,
                            style: FanoosTypography.parentHeading(
                              isArabic: isArabic,
                              size: 18,
                            ),
                          ),
                        ),
                        if (p.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FanoosColors.accent,
                              borderRadius: FanoosRadii.chipBorderRadius,
                            ),
                            child: Text(
                              p.badge!,
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 12,
                                color: FanoosColors.text,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        if (isCurrent) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FanoosColors.primary,
                              borderRadius: FanoosRadii.chipBorderRadius,
                            ),
                            child: Text(
                              isArabic ? 'خطتك الحالية' : 'Current',
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 11,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.price,
                      style: FanoosTypography.parentHeading(
                        isArabic: isArabic,
                        size: 20,
                        color: FanoosColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.desc,
                      style: FanoosTypography.parentBody(
                        isArabic: isArabic,
                        size: 14,
                        color: FanoosColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          // Feature Comparison Table
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'مقارنة المميزات' : 'Feature Comparison',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(flex: 2, child: SizedBox.shrink()),
                    Expanded(
                      child: Text(
                        isArabic ? 'مجانية' : 'Free',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        isArabic ? 'شهرية' : 'Monthly',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        isArabic ? 'سنوية' : 'Yearly',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.caption(
                          isArabic: isArabic,
                          size: 12,
                          color: FanoosColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                for (final row in comparisonRows) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            row.$1,
                            style: FanoosTypography.parentBody(
                              isArabic: isArabic,
                              size: 13,
                            ),
                          ),
                        ),
                        Expanded(child: _CheckMarkIcon(included: row.$2)),
                        Expanded(child: _CheckMarkIcon(included: row.$3)),
                        Expanded(child: _CheckMarkIcon(included: row.$4)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Clear Cancel Option (No dark patterns)
          if (current != FanoosSubscriptionPlan.free)
            FanoosButton(
              label: isArabic ? 'إلغاء الاشتراك بوضوح' : 'Cancel Subscription',
              variant: FanoosButtonVariant.ghost,
              color: FanoosColors.softErrorDark,
              isChildMode: false,
              isArabic: isArabic,
              onPressed: () => showFanoosModalDialog(
                context,
                title: isArabic ? 'إلغاء الاشتراك؟' : 'Cancel Subscription?',
                body: isArabic
                    ? 'يمكنك الإلغاء في أي وقت والرجوع للباقة المجانية فوراً بدون أي شروط.'
                    : 'Cancel anytime and return to Free immediately.',
                isArabic: isArabic,
                isChildMode: false,
                pose: null,
                primaryLabel: isArabic ? 'تأكيد الإلغاء' : 'Confirm Cancel',
                secondaryLabel: isArabic ? 'رجوع' : 'Keep Plan',
                onPrimary: () {
                  appState.setSubscriptionPlan(FanoosSubscriptionPlan.free);
                  showFanoosToast(
                    context,
                    message: isArabic
                        ? 'تم الرجوع للباقة المجانية'
                        : 'Reverted to Free plan',
                    isArabic: isArabic,
                    type: FanoosToastType.info,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CheckMarkIcon extends StatelessWidget {
  const _CheckMarkIcon({required this.included});

  final bool included;

  @override
  Widget build(BuildContext context) {
    return Icon(
      included ? Icons.check_circle_rounded : Icons.remove_rounded,
      size: 18,
      color: included ? FanoosColors.success : FanoosColors.border,
    );
  }
}
