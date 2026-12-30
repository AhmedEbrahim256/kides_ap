import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';

/// `/verify` — 4-digit OTP verification, 00:30 resend timer, and success checkmark animation.
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  Timer? _countdownTimer;
  Timer? _successNavTimer;
  int _secondsLeft = 30;
  String _otp = '';
  String? _otpError;
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    setState(() => _secondsLeft = 30);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _successNavTimer?.cancel();
    super.dispose();
  }

  void _verifyCode([String? code]) {
    final isArabic = context.read<FanoosAppState>().isArabic;
    final current = code ?? _otp;
    if (current.length < 4) {
      setState(() {
        _otpError = isArabic
            ? 'اكتب الـ ٤ أرقام كاملين يا بطل'
            : 'Please enter all 4 digits';
      });
      return;
    }

    _countdownTimer?.cancel();
    setState(() {
      _otpError = null;
      _verified = true;
    });

    context.read<FanoosAppState>().startChildDraft(reset: true);
    _successNavTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      FanoosRouter.go(context, FanoosRoutes.childSetup);
    });
  }

  String _formatTimer(int seconds) {
    final s = seconds.toString().padLeft(2, '0');
    return '00:$s';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final contact = appState.parentContact.isEmpty
        ? (isArabic ? 'رقمك المسجل' : 'your contact')
        : appState.parentContact;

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
                      onPressed: () =>
                          FanoosRouter.go(context, FanoosRoutes.register),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: FennyMascot(pose: FennyPose.thinking, size: 120),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isArabic ? 'تأكيد الكود' : 'Verify Code',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isArabic
                            ? 'بعتنالك كود من ٤ أرقام على $contact'
                            : 'We sent a 4-digit code to $contact',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FanoosCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 24,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _verified
                              ? Column(
                                  key: const ValueKey('verified'),
                                  children: [
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0.4, end: 1.0),
                                      duration:
                                          const Duration(milliseconds: 380),
                                      curve: Curves.elasticOut,
                                      builder: (context, scale, child) {
                                        return Transform.scale(
                                          scale: scale,
                                          child: child,
                                        );
                                      },
                                      child: Container(
                                        width: 84,
                                        height: 84,
                                        decoration: const BoxDecoration(
                                          color: FanoosColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          size: 50,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      isArabic
                                          ? 'تم التحقق بنجاح!'
                                          : 'Verified Successfully!',
                                      style: FanoosTypography.parentHeading(
                                        isArabic: isArabic,
                                        size: 20,
                                        color: FanoosColors.successDark,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  key: const ValueKey('otp-input'),
                                  children: [
                                    FanoosOtpField(
                                      length: 4,
                                      onChanged: (v) {
                                        setState(() {
                                          _otp = v;
                                          if (_otpError != null) {
                                            _otpError = null;
                                          }
                                        });
                                      },
                                      onCompleted: _verifyCode,
                                    ),
                                    if (_otpError != null) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        _otpError!,
                                        style: FanoosTypography.caption(
                                          isArabic: isArabic,
                                          size: 13,
                                          color: FanoosColors.softErrorDark,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 18),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (_secondsLeft > 0) ...[
                                          Flexible(
                                            child: Text(
                                              isArabic
                                                  ? 'إعادة الإرسال خلال '
                                                  : 'Resend in ',
                                              style:
                                                  FanoosTypography.parentBody(
                                                isArabic: isArabic,
                                                size: 14,
                                                color: FanoosColors.mutedText,
                                              ),
                                            ),
                                          ),
                                          Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              _formatTimer(_secondsLeft),
                                              style: FanoosTypography.numeric(
                                                fontSize: 15,
                                                color: FanoosColors.primary,
                                              ),
                                            ),
                                          ),
                                        ] else
                                          TextButton(
                                            onPressed: () {
                                              _startTimer();
                                              showFanoosToast(
                                                context,
                                                message: isArabic
                                                    ? 'تم إرسال كود جديد!'
                                                    : 'New code sent!',
                                                isArabic: isArabic,
                                                type: FanoosToastType.info,
                                              );
                                            },
                                            child: Text(
                                              isArabic
                                                  ? 'إعادة إرسال الكود'
                                                  : 'Resend Code',
                                              style:
                                                  FanoosTypography.parentBody(
                                                isArabic: isArabic,
                                                size: 14,
                                                weight: FontWeight.w800,
                                                color: FanoosColors.primary,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (!_verified)
                        FanoosButton(
                          label: isArabic ? 'تأكيد الكود' : 'Verify Code',
                          isArabic: isArabic,
                          onPressed: _verifyCode,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
