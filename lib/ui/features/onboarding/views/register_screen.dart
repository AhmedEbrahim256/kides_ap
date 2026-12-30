import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/fanoos_logo.dart';
import '../../../core/illustrations/scenic_background.dart';

/// `/register` — Parent account registration with Phone/Email toggle,
/// password strength meter, terms checkbox, and soft-error validation.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  int _contactTab = 0; // 0 = Phone, 1 = Email
  bool _acceptedTerms = false;

  String? _nameError;
  String? _contactError;
  String? _passwordError;
  String? _termsError;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  int _passwordStrength(String pass) {
    if (pass.isEmpty) return 0;
    int score = 0;
    if (pass.length >= 6) score++;
    if (RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(pass) &&
        RegExp(r'[0-9]').hasMatch(pass)) {
      score++;
    }
    if (pass.length >= 8 && RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(pass)) {
      score++;
    }
    return score.clamp(1, 3);
  }

  void _submit() {
    final appState = context.read<FanoosAppState>();
    final isArabic = appState.isArabic;

    final name = _nameController.text.trim();
    final contact = _contactController.text.trim();
    final password = _passwordController.text;

    String? nameErr;
    String? contactErr;
    String? passErr;
    String? termsErr;

    if (name.length < 2) {
      nameErr = isArabic
          ? 'من فضلك اكتب اسم ولي الأمر'
          : 'Please enter parent name';
    }

    if (_contactTab == 0) {
      final digits = contact.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 10) {
        contactErr = isArabic
            ? 'من فضلك اكتب رقم موبايل صحيح (١٠ أرقام على الأقل)'
            : 'Please enter a valid mobile number';
      }
    } else {
      if (!contact.contains('@') || !contact.contains('.')) {
        contactErr = isArabic
            ? 'من فضلك اكتب بريد إلكتروني صحيح'
            : 'Please enter a valid email address';
      }
    }

    if (password.length < 6) {
      passErr = isArabic
          ? 'كلمة المرور لازم تكون ٦ حروف أو أرقام على الأقل'
          : 'Password must be at least 6 characters';
    }

    if (!_acceptedTerms) {
      termsErr = isArabic
          ? 'وافق على الشروط والخصوصية للمتابعة'
          : 'Please accept Terms & Privacy to continue';
    }

    setState(() {
      _nameError = nameErr;
      _contactError = contactErr;
      _passwordError = passErr;
      _termsError = termsErr;
    });

    if (nameErr != null ||
        contactErr != null ||
        passErr != null ||
        termsErr != null) {
      return;
    }

    appState.setParentRegistration(name: name, contact: contact);
    FanoosRouter.go(context, FanoosRoutes.verify);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<FanoosAppState>().isArabic;
    final strength = _passwordStrength(_passwordController.text);

    final (strengthColor, strengthLabel) = switch (strength) {
      0 => (FanoosColors.border, ''),
      1 => (FanoosColors.softError, isArabic ? 'ضعيفة' : 'Weak'),
      2 => (FanoosColors.accent, isArabic ? 'متوسطة' : 'Medium'),
      _ => (FanoosColors.success, isArabic ? 'قوية' : 'Strong'),
    };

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
                          FanoosRouter.go(context, FanoosRoutes.welcome),
                    ),
                    const Spacer(),
                    const FanoosLogo(size: 36, showWordmark: true),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isArabic ? 'حساب ولي الأمر' : 'Parent Account',
                        style: FanoosTypography.parentHeading(
                          isArabic: isArabic,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic
                            ? 'أنشئ حسابك لمتابعة تعلم طفلك خطوة بخطوة.'
                            : "Create your account to follow your child's progress.",
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FanoosCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FanoosTextField(
                              controller: _nameController,
                              isArabic: isArabic,
                              label: isArabic ? 'الاسم بالكامل' : 'Full Name',
                              hintText: isArabic
                                  ? 'مثال: أمينة محمد'
                                  : 'e.g. Amina Mohamed',
                              prefixIcon: Icons.person_outline_rounded,
                              errorText: _nameError,
                              onChanged: (_) {
                                if (_nameError != null) {
                                  setState(() => _nameError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 14),
                            FanoosTabs(
                              tabs: isArabic
                                  ? ['رقم الموبايل', 'البريد الإلكتروني']
                                  : ['Phone', 'Email'],
                              selectedIndex: _contactTab,
                              isArabic: isArabic,
                              onChanged: (i) {
                                setState(() {
                                  _contactTab = i;
                                  _contactError = null;
                                  _contactController.clear();
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            FanoosTextField(
                              controller: _contactController,
                              isArabic: isArabic,
                              keyboardType: _contactTab == 0
                                  ? TextInputType.phone
                                  : TextInputType.emailAddress,
                              label: _contactTab == 0
                                  ? (isArabic ? 'رقم الموبايل' : 'Mobile Number')
                                  : (isArabic
                                      ? 'البريد الإلكتروني'
                                      : 'Email Address'),
                              hintText: _contactTab == 0
                                  ? '01012345678'
                                  : 'parent@example.com',
                              prefixIcon: _contactTab == 0
                                  ? Icons.phone_android_rounded
                                  : Icons.email_outlined,
                              errorText: _contactError,
                              onChanged: (_) {
                                if (_contactError != null) {
                                  setState(() => _contactError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 14),
                            FanoosPasswordField(
                              controller: _passwordController,
                              isArabic: isArabic,
                              label: isArabic ? 'كلمة المرور' : 'Password',
                              errorText: _passwordError,
                              onChanged: (_) => setState(() {
                                if (_passwordError != null) {
                                  _passwordError = null;
                                }
                              }),
                            ),
                            const SizedBox(height: 10),
                            // Password strength meter
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: List.generate(3, (index) {
                                      final filled = strength > index;
                                      return Expanded(
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                              milliseconds: 240),
                                          height: 7,
                                          margin: EdgeInsetsDirectional.only(
                                            end: index < 2 ? 6 : 0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: filled
                                                ? strengthColor
                                                : FanoosColors.surfaceAlt,
                                            borderRadius:
                                                FanoosRadii.chipBorderRadius,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                if (strengthLabel.isNotEmpty) ...[
                                  const SizedBox(width: 10),
                                  Text(
                                    strengthLabel,
                                    style: FanoosTypography.caption(
                                      isArabic: isArabic,
                                      size: 13,
                                      color: strength == 1
                                          ? FanoosColors.softErrorDark
                                          : strengthColor,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Terms & Privacy checkbox (44px+ touch target)
                            InkWell(
                              onTap: () => setState(() {
                                _acceptedTerms = !_acceptedTerms;
                                _termsError = null;
                              }),
                              borderRadius: FanoosRadii.parentButtonBorderRadius,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: FanoosSizes.parentMinTouch,
                                ),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: _acceptedTerms
                                            ? FanoosColors.primary
                                            : FanoosColors.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _termsError != null
                                              ? FanoosColors.softError
                                              : (_acceptedTerms
                                                  ? FanoosColors.primary
                                                  : FanoosColors.border),
                                          width: 2,
                                        ),
                                      ),
                                      child: _acceptedTerms
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 18,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        isArabic
                                            ? 'أوافق على الشروط والأحكام وسياسة الخصوصية'
                                            : 'I agree to the Terms & Privacy Policy',
                                        style: FanoosTypography.parentBody(
                                          isArabic: isArabic,
                                          size: 14,
                                          color: FanoosColors.text,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_termsError != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                _termsError!,
                                style: FanoosTypography.caption(
                                  isArabic: isArabic,
                                  size: 13,
                                  color: FanoosColors.softErrorDark,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      FanoosButton(
                        label: isArabic ? 'إنشاء الحساب' : 'Create Account',
                        isArabic: isArabic,
                        onPressed: _submit,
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
                                  ? 'بياناتك وبيانات طفلك في أمان'
                                  : "Your & your child's data is safe",
                              textAlign: TextAlign.center,
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 13,
                                color: FanoosColors.mutedText,
                              ),
                            ),
                          ),
                        ],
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
