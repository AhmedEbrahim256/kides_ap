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
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../widgets/parent_shell.dart';

/// `/parent/screentime` — Daily limit slider (15-120 min) with per-day override,
/// scheduled sessions, quiet hours, break reminder & lock toggles, and sleepy Fenny
/// time-over preview ("خلصنا النهاردة، أشوفك بكرة!").
class ParentScreentimeScreen extends StatefulWidget {
  const ParentScreentimeScreen({super.key});

  @override
  State<ParentScreentimeScreen> createState() =>
      _ParentScreentimeScreenState();
}

class _ParentScreentimeScreenState extends State<ParentScreentimeScreen> {
  int _selectedDayIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final days = isArabic
        ? ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة']
        : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final shortDays = isArabic
        ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
        : ['S', 'S', 'M', 'T', 'W', 'T', 'F'];

    final dayLimit = appState.perDayLimits[_selectedDayIndex];
    final timeFormatted = appState.scheduledSessionTime.format(context);

    return ParentShell(
      routePath: FanoosRoutes.parentScreentime,
      titleAr: 'وقت الشاشة',
      titleEn: 'Screen Time',
      backRoute: FanoosRoutes.parentOverview,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Daily limit + Per-day override
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الحد اليومي العام' : 'Default Daily Limit',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 6),
                FanoosSlider(
                  value: appState.dailyScreenTimeMinutes,
                  min: 15,
                  max: 120,
                  divisions: 7,
                  isArabic: isArabic,
                  valueLabel: isArabic
                      ? '${appState.dailyScreenTimeMinutes.round()} دقيقة'
                      : '${appState.dailyScreenTimeMinutes.round()} min',
                  onChanged: appState.setScreenTimeLimit,
                ),
                const Divider(height: 20),
                Text(
                  isArabic
                      ? 'تخصيص يوم محدد (${days[_selectedDayIndex]})'
                      : 'Per-Day Override (${days[_selectedDayIndex]})',
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final selected = i == _selectedDayIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDayIndex = i),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: selected
                              ? FanoosColors.primary
                              : FanoosColors.parentBackground,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          shortDays[i],
                          style: FanoosTypography.caption(
                            isArabic: isArabic,
                            size: 12,
                            color: selected ? Colors.white : FanoosColors.text,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                FanoosSlider(
                  value: dayLimit,
                  min: 15,
                  max: 120,
                  divisions: 7,
                  activeColor: FanoosColors.secondary,
                  isArabic: isArabic,
                  valueLabel: isArabic
                      ? '${dayLimit.round()} د'
                      : '${dayLimit.round()}m',
                  onChanged: (v) =>
                      appState.setPerDayLimit(_selectedDayIndex, v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Scheduled Learning Sessions
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'جلسات التعلم المجدولة' : 'Scheduled Sessions',
                  style: FanoosTypography.parentHeading(
                    isArabic: isArabic,
                    size: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(7, (i) {
                    final active = appState.scheduledSessionDays.contains(i);
                    return FanoosChip(
                      label: days[i],
                      isArabic: isArabic,
                      selected: active,
                      onTap: () => appState.toggleScheduledDay(i),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: FanoosColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic ? 'وقت البدء: $timeFormatted' : 'Start: $timeFormatted',
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FanoosButton(
                      label: isArabic ? 'تغيير الوقت' : 'Pick Time',
                      variant: FanoosButtonVariant.ghost,
                      isChildMode: false,
                      fullWidth: false,
                      isArabic: isArabic,
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: appState.scheduledSessionTime,
                        );
                        if (picked != null) {
                          appState.setScheduledTime(picked);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quiet Hours, Break Reminder, Lock After Limit toggles
          FanoosCard(
            padding: const EdgeInsets.all(16),
            shadows: FanoosShadows.softCard,
            child: Column(
              children: [
                _ToggleRow(
                  title: isArabic
                      ? 'ساعات الهدوء (٨ م – ٧ ص)'
                      : 'Quiet Hours (8 PM – 7 AM)',
                  value: appState.quietHoursEnabled,
                  isArabic: isArabic,
                  onChanged: appState.setQuietHours,
                ),
                const Divider(height: 16),
                _ToggleRow(
                  title: isArabic ? 'تذكير بالراحة' : 'Break Reminder',
                  value: appState.breakReminderEnabled,
                  isArabic: isArabic,
                  onChanged: appState.setBreakReminder,
                ),
                const Divider(height: 16),
                _ToggleRow(
                  title: isArabic ? 'قفل بعد انتهاء الوقت' : 'Lock After Limit',
                  value: appState.lockAfterLimitEnabled,
                  isArabic: isArabic,
                  onChanged: appState.setLockAfterLimit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Preview of what child sees when time is over
          FanoosCard(
            color: FanoosColors.background,
            padding: const EdgeInsets.all(18),
            shadows: FanoosShadows.softCard,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FanoosColors.surfaceAlt,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    isArabic
                        ? 'معاينة شاشة الطفل عند انتهاء الوقت'
                        : 'Child Time-Over Screen Preview',
                    style: FanoosTypography.caption(
                      isArabic: isArabic,
                      size: 12,
                      color: FanoosColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const FennyMascot(pose: FennyPose.sleepy, size: 112),
                const SizedBox(height: 8),
                Text(
                  isArabic
                      ? 'خلصنا النهاردة، أشوفك بكرة!'
                      : "We're done for today, see you tomorrow!",
                  textAlign: TextAlign.center,
                  style: FanoosTypography.childHeading(
                    isArabic: isArabic,
                    size: 28,
                    color: FanoosColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.value,
    required this.isArabic,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final bool isArabic;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: FanoosTypography.parentBody(
              isArabic: isArabic,
              size: 15,
              weight: FontWeight.w700,
            ),
          ),
        ),
        FanoosToggle(value: value, onChanged: onChanged),
      ],
    );
  }
}
