import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/illustrations/fanoos_logo.dart';
import '../../../core/illustrations/scenic_background.dart';
import '../widgets/onboarding_illustrations.dart';

/// `/welcome` — 3-slide onboarding carousel with animated dots, Skip, and "يلا نبدأ".
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextSlide() {
    if (_currentSlide < 2) {
      _pageController.animateToPage(
        _currentSlide + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      FanoosRouter.go(context, FanoosRoutes.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<FanoosAppState>().isArabic;

    final slides = [
      (
        title: isArabic ? 'كل درس بقى كرتون!' : 'Every lesson is a cartoon!',
        subtitle: isArabic
            ? 'شرح المنهج المصري في حلقات كرتون ممتعة وقصيرة مع فِنّي.'
            : 'The Egyptian school curriculum turned into fun cartoon episodes with Fenny.',
        illustration: const WelcomeTvCartoonIllustration(),
        accent: FanoosColors.primary,
      ),
      (
        title: isArabic ? 'العب وإنت بتذاكر' : 'Play while you study',
        subtitle: isArabic
            ? 'ألعاب تفاعلية وتحديات ذكية بتثبت المعلومة وتكسبك نجوم!'
            : 'Interactive mini-games and smart challenges that turn study into stars!',
        illustration: const WelcomeGameIllustration(),
        accent: FanoosColors.secondary,
      ),
      (
        title: isArabic
            ? 'إنت المتحكم يا بابا وماما'
            : "You're in control, Mom & Dad",
        subtitle: isArabic
            ? 'تقارير أسبوعية، أوراق عمل جاهزة، وتحكم كامل في وقت الشاشة.'
            : 'Weekly progress reports, instant worksheets, and full screen-time controls.',
        illustration: const WelcomeParentShieldIllustration(),
        accent: FanoosColors.accent,
      ),
    ];

    final activeAccent = slides[_currentSlide].accent;

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: activeAccent,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Logo + Skip button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    if (_currentSlide > 0)
                      FanoosIconButton(
                        icon: Icons.arrow_back_rounded,
                        isChildMode: false,
                        onPressed: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOut,
                          );
                        },
                      )
                    else
                      const FanoosLogo(size: 38, showWordmark: true),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          FanoosRouter.go(context, FanoosRoutes.register),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(56, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: FanoosRadii.chipBorderRadius,
                        ),
                      ),
                      child: Text(
                        isArabic ? 'تخطي' : 'Skip',
                        style: FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 15,
                          weight: FontWeight.w800,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3-slide PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentSlide = index),
                  itemBuilder: (context, index) {
                    final slide = slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          slide.illustration,
                          const SizedBox(height: 24),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: FanoosTypography.childHeading(
                              isArabic: isArabic,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: FanoosTypography.childBody(
                              isArabic: isArabic,
                              size: 20,
                              color: FanoosColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Dots indicator + CTA button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(slides.length, (index) {
                        final active = index == _currentSlide;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 28 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: active
                                ? activeAccent
                                : FanoosColors.border,
                            borderRadius: FanoosRadii.chipBorderRadius,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    FanoosButton(
                      label: _currentSlide == 2
                          ? (isArabic ? 'يلا نبدأ' : "Let's Start")
                          : (isArabic ? 'التالي' : 'Next'),
                      isArabic: isArabic,
                      color: _currentSlide == 2
                          ? FanoosColors.primary
                          : activeAccent,
                      icon: _currentSlide == 2
                          ? Icons.rocket_launch_rounded
                          : Icons.arrow_forward_rounded,
                      onPressed: _nextSlide,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
