import 'dart:async';
import 'dart:math' as math;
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
import '../../../core/illustrations/fanoos_logo.dart';

/// `/parent-gate` — Adult verification via 4-digit PIN OR random math question
/// with Arabic digits. 3 wrong attempts lock for 30 seconds.
class ParentGateScreen extends StatefulWidget {
  const ParentGateScreen({super.key});

  @override
  State<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends State<ParentGateScreen> {
  static const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  int _modeTab = 0; // 0 = Math Question, 1 = 4-Digit PIN
  late int _a;
  late int _b;
  String _input = '';
  int _failures = 0;
  int _lockSecondsLeft = 0;
  String? _error;
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    _generateRandomMath();
  }

  void _generateRandomMath() {
    final rng = math.Random();
    _a = 4 + rng.nextInt(6); // 4..9
    _b = 3 + rng.nextInt(6); // 3..8
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    super.dispose();
  }

  String _toArabicDigits(int value) {
    return value
        .toString()
        .split('')
        .map((c) => _arabicDigits[int.parse(c)])
        .join();
  }

  void _onDigitTap(String d) {
    if (_lockSecondsLeft > 0) return;
    final maxLen = _modeTab == 1 ? 4 : 3;
    if (_input.length >= maxLen) return;
    final next = '$_input$d';
    setState(() {
      _input = next;
      _error = null;
    });

    if (_modeTab == 1 && next.length == 4) {
      _verify();
    }
  }

  void _onBackspace() {
    if (_lockSecondsLeft > 0 || _input.isEmpty) return;
    setState(() {
      _input = _input.substring(0, _input.length - 1);
      _error = null;
    });
  }

  void _verify() {
    if (_lockSecondsLeft > 0) return;
    final appState = context.read<FanoosAppState>();
    final isArabic = appState.isArabic;

    final bool ok = _modeTab == 0
        ? int.tryParse(_input) == (_a * _b)
        : _input == appState.parentPin;

    if (ok) {
      FanoosRouter.go(context, FanoosRoutes.parentOverview);
      return;
    }

    _failures++;
    if (_failures >= 3) {
      _startLockout();
      setState(() {
        _input = '';
        _error = isArabic
            ? 'تم القفل مؤقتاً لمدة ٣٠ ثانية بعد ٣ محاولات غير صحيحة'
            : 'Locked for 30s after 3 wrong attempts';
      });
    } else {
      setState(() {
        _input = '';
        _error = isArabic
            ? 'إجابة غير صحيحة، حاول مرة أخرى (${3 - _failures} محاولات متبقية)'
            : 'Incorrect answer, try again (${3 - _failures} tries left)';
      });
    }
  }

  void _startLockout() {
    _lockTimer?.cancel();
    setState(() => _lockSecondsLeft = 30);
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockSecondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _lockSecondsLeft = 0;
          _failures = 0;
          _error = null;
        });
      } else {
        setState(() => _lockSecondsLeft--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    final mathPrompt = isArabic
        ? '${_toArabicDigits(_a)} × ${_toArabicDigits(_b)} = ؟'
        : '$_a × $_b = ?';

    return Scaffold(
      backgroundColor: FanoosColors.parentBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  FanoosIconButton(
                    icon: Icons.arrow_back_rounded,
                    isChildMode: false,
                    onPressed: () =>
                        FanoosRouter.go(context, FanoosRoutes.childHome),
                  ),
                  const Spacer(),
                  const FanoosLogo(size: 32, showWordmark: true),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: FanoosColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: FanoosColors.primary,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isArabic ? 'بوابة ولي الأمر' : 'Parent Gate',
                      textAlign: TextAlign.center,
                      style: FanoosTypography.parentHeading(
                        isArabic: isArabic,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? 'تحقق سريع للتأكد إنك ولي الأمر'
                          : 'Quick check to verify you are an adult',
                      textAlign: TextAlign.center,
                      style: FanoosTypography.parentBody(
                        isArabic: isArabic,
                        size: 14,
                        color: FanoosColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FanoosTabs(
                      tabs: isArabic
                          ? ['سؤال حسابي', 'الرقم السري (PIN)']
                          : ['Math Question', '4-Digit PIN'],
                      selectedIndex: _modeTab,
                      isArabic: isArabic,
                      onChanged: (i) {
                        setState(() {
                          _modeTab = i;
                          _input = '';
                          _error = null;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    FanoosCard(
                      padding: const EdgeInsets.all(18),
                      shadows: FanoosShadows.softCard,
                      child: Column(
                        children: [
                          if (_modeTab == 0) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: FanoosColors.parentBackground,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                mathPrompt,
                                style: FanoosTypography.parentHeading(
                                  isArabic: isArabic,
                                  size: 24,
                                  color: FanoosColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: 140,
                              height: 46,
                              decoration: BoxDecoration(
                                color: FanoosColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _input.isEmpty ? '—' : _input,
                                style: FanoosTypography.numeric(
                                  fontSize: 24,
                                  color: FanoosColors.text,
                                ),
                              ),
                            ),
                          ] else ...[
                            Text(
                              isArabic
                                  ? 'أدخل الرقم السري المكون من ٤ أرقام'
                                  : 'Enter your 4-digit parent PIN',
                              style: FanoosTypography.parentBody(
                                isArabic: isArabic,
                                size: 14,
                                color: FanoosColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(4, (i) {
                                  final filled = i < _input.length;
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: filled
                                          ? FanoosColors.primary
                                          : FanoosColors.surface,
                                      border: Border.all(
                                        color: filled
                                            ? FanoosColors.primary
                                            : FanoosColors.border,
                                        width: 2,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                          if (_lockSecondsLeft > 0) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: FanoosColors.softErrorLight,
                                borderRadius: FanoosRadii.chipBorderRadius,
                              ),
                              child: Text(
                                '00:${_lockSecondsLeft.toString().padLeft(2, '0')}',
                                style: FanoosTypography.numeric(
                                  fontSize: 15,
                                  color: FanoosColors.softErrorDark,
                                ),
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 13,
                                color: FanoosColors.softErrorDark,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          // Custom Number Pad (always LTR)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: SizedBox(
                              width: 256,
                              child: GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 3,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.45,
                                children: [
                                  for (int d = 1; d <= 9; d++)
                                    _GatePadBtn(
                                      label: '$d',
                                      disabled: _lockSecondsLeft > 0,
                                      onTap: () => _onDigitTap('$d'),
                                    ),
                                  _GatePadBtn(
                                    icon: Icons.refresh_rounded,
                                    disabled: _lockSecondsLeft > 0,
                                    onTap: () => setState(() {
                                      _generateRandomMath();
                                      _input = '';
                                      _error = null;
                                    }),
                                  ),
                                  _GatePadBtn(
                                    label: '0',
                                    disabled: _lockSecondsLeft > 0,
                                    onTap: () => _onDigitTap('0'),
                                  ),
                                  _GatePadBtn(
                                    icon: Icons.backspace_outlined,
                                    disabled: _lockSecondsLeft > 0,
                                    onTap: _onBackspace,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_modeTab == 0) ...[
                            const SizedBox(height: 14),
                            FanoosButton(
                              label: isArabic ? 'تحقق والدخول' : 'Verify & Enter',
                              isChildMode: false,
                              isArabic: isArabic,
                              variant: _lockSecondsLeft > 0
                                  ? FanoosButtonVariant.disabled
                                  : FanoosButtonVariant.primary,
                              onPressed: _lockSecondsLeft > 0 ? null : _verify,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GatePadBtn extends StatelessWidget {
  const _GatePadBtn({
    this.label,
    this.icon,
    required this.onTap,
    this.disabled = false,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: FanoosRadii.parentButtonBorderRadius,
      child: Container(
        decoration: BoxDecoration(
          color: disabled
              ? FanoosColors.disabledBg
              : FanoosColors.parentBackground,
          borderRadius: FanoosRadii.parentButtonBorderRadius,
          border: Border.all(color: FanoosColors.border),
        ),
        alignment: Alignment.center,
        child: label != null
            ? Text(
                label!,
                style: FanoosTypography.numeric(
                  fontSize: 20,
                  color: disabled ? FanoosColors.mutedText : FanoosColors.text,
                ),
              )
            : Icon(
                icon,
                size: 20,
                color: FanoosColors.mutedText,
              ),
      ),
    );
  }
}
