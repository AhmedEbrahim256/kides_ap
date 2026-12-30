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
import '../../../core/illustrations/animal_avatars.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';

/// `/pin-setup` — Create & confirm a 4-digit Parent PIN via custom number pad,
/// then show the cheering Fenny + Child Avatar celebration welcome screen!
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _firstPin = '';
  String _confirmPin = '';
  bool _isConfirmPhase = false;
  bool _completed = false;
  String? _error;

  String get _activePin => _isConfirmPhase ? _confirmPin : _firstPin;

  void _onDigitTap(String digit) {
    if (_completed) return;
    final appState = context.read<FanoosAppState>();
    final isArabic = appState.isArabic;

    setState(() => _error = null);

    if (!_isConfirmPhase) {
      if (_firstPin.length >= 4) return;
      final next = '$_firstPin$digit';
      setState(() => _firstPin = next);
      if (next.length == 4) {
        Future.delayed(const Duration(milliseconds: 220), () {
          if (!mounted) return;
          setState(() => _isConfirmPhase = true);
        });
      }
      return;
    }

    if (_confirmPin.length >= 4) return;
    final nextConfirm = '$_confirmPin$digit';
    setState(() => _confirmPin = nextConfirm);

    if (nextConfirm.length == 4) {
      if (nextConfirm == _firstPin) {
        appState.setParentPin(_firstPin);
        appState.commitDraftChild(addAsNew: false);
        Future.delayed(const Duration(milliseconds: 220), () {
          if (!mounted) return;
          setState(() => _completed = true);
        });
      } else {
        setState(() {
          _error = isArabic
              ? 'الرقمين مش متطابقين، جرّب تاني'
              : "PINs don't match, try again";
          _confirmPin = '';
        });
      }
    }
  }

  void _onBackspace() {
    if (_completed) return;
    setState(() {
      _error = null;
      if (_isConfirmPhase) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          _isConfirmPhase = false;
        }
      } else if (_firstPin.isNotEmpty) {
        _firstPin = _firstPin.substring(0, _firstPin.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    if (_completed) {
      return _buildWelcomeCelebration(appState, isArabic);
    }

    return Scaffold(
      body: FanoosScenicBackground(
        showHills: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    FanoosIconButton(
                      icon: Icons.arrow_back_rounded,
                      isChildMode: false,
                      onPressed: () {
                        if (_isConfirmPhase) {
                          setState(() {
                            _isConfirmPhase = false;
                            _confirmPin = '';
                            _error = null;
                          });
                        } else {
                          FanoosRouter.go(context, FanoosRoutes.level);
                        }
                      },
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: FanoosColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: FanoosColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isConfirmPhase
                            ? (isArabic
                                ? 'أكّد الرقم السري'
                                : 'Confirm Parent PIN')
                            : (isArabic
                                ? 'اختار رقم سري للأهل'
                                : 'Create Parent PIN'),
                        textAlign: TextAlign.center,
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shield_rounded,
                            size: 18,
                            color: FanoosColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isArabic
                                  ? 'الرقم ده بيحمي لوحة الأهل'
                                  : 'This PIN protects the Parent Dashboard',
                              textAlign: TextAlign.center,
                              style: FanoosTypography.parentBody(
                                isArabic: isArabic,
                                size: 14,
                                color: FanoosColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // 4 PIN Dots (forced LTR for digit progression)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            final filled = index < _activePin.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _error != null
                                    ? FanoosColors.softError
                                    : (filled
                                        ? FanoosColors.primary
                                        : FanoosColors.surface),
                                border: Border.all(
                                  color: _error != null
                                      ? FanoosColors.softError
                                      : (filled
                                          ? FanoosColors.primary
                                          : FanoosColors.border),
                                  width: 2.5,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 24,
                        child: _error != null
                            ? Text(
                                _error!,
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 13,
                                  color: FanoosColors.softErrorDark,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 12),

                      // Custom Number Pad (always LTR 1-9, 0)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SizedBox(
                          width: 280,
                          child: GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 3,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 14,
                            childAspectRatio: 1.25,
                            children: [
                              for (int d = 1; d <= 9; d++)
                                _PinKeyButton(
                                  label: '$d',
                                  onTap: () => _onDigitTap('$d'),
                                ),
                              const SizedBox.shrink(),
                              _PinKeyButton(
                                label: '0',
                                onTap: () => _onDigitTap('0'),
                              ),
                              _PinKeyButton(
                                icon: Icons.backspace_outlined,
                                onTap: _onBackspace,
                              ),
                            ],
                          ),
                        ),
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

  Widget _buildWelcomeCelebration(FanoosAppState appState, bool isArabic) {
    final nickname = appState.childName;

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: FanoosColors.success,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                FanoosCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const FennyMascot(
                            pose: FennyPose.cheering,
                            size: 136,
                          ),
                          const SizedBox(width: 8),
                          AnimalAvatarView(
                            avatar: appState.selectedAvatar,
                            size: 88,
                            selected: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        isArabic ? 'أهلاً يا $nickname!' : 'Welcome, $nickname!',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.childHero(
                          isArabic: isArabic,
                          color: FanoosColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic
                            ? 'عالم فانوس جاهز لمغامرتك! يلا نبدأ أول درس!'
                            : 'Fanoos is ready for your adventure! Let’s play!',
                        textAlign: TextAlign.center,
                        style: FanoosTypography.childBody(
                          isArabic: isArabic,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                FanoosButton(
                  label: isArabic ? 'يلا نلعب!' : "Let's Play!",
                  icon: Icons.rocket_launch_rounded,
                  isArabic: isArabic,
                  color: FanoosColors.success,
                  onPressed: () =>
                      FanoosRouter.go(context, FanoosRoutes.childHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinKeyButton extends StatefulWidget {
  const _PinKeyButton({
    this.label,
    this.icon,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  State<_PinKeyButton> createState() => _PinKeyButtonState();
}

class _PinKeyButtonState extends State<_PinKeyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          color: _pressed ? FanoosColors.primaryLight : FanoosColors.surface,
          borderRadius: BorderRadius.circular(FanoosRadii.childButton),
          border: Border.all(color: FanoosColors.border, width: 1.5),
          boxShadow: _pressed ? null : FanoosShadows.softCard,
        ),
        alignment: Alignment.center,
        child: widget.label != null
            ? Text(
                widget.label!,
                style: FanoosTypography.numeric(
                  fontSize: 24,
                  color: FanoosColors.text,
                ),
              )
            : Icon(
                widget.icon,
                color: FanoosColors.mutedText,
                size: 24,
              ),
      ),
    );
  }
}
