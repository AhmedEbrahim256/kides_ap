import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/illustrations/fanoos_logo.dart';
import '../../../core/illustrations/fenny_mascot.dart';

/// `/splash` — Purple-to-teal soft gradient with layered hills, twinkling stars,
/// big lantern logo, Fenny waving, loading dots, auto-navigates to `/welcome` after 2.5s.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Timer? _navTimer;
  late final AnimationController _dotsController;
  late final AnimationController _starsController;

  @override
  void initState() {
    super.initState();
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _navTimer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      FanoosRouter.go(context, FanoosRoutes.welcome);
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _dotsController.dispose();
    _starsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<FanoosAppState>().isArabic;

    return Scaffold(
      body: Stack(
        children: [
          // Soft purple-to-teal gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  FanoosColors.primary.withValues(alpha: 0.92),
                  Color.lerp(FanoosColors.primary, FanoosColors.secondary, 0.55)!,
                  FanoosColors.secondary.withValues(alpha: 0.9),
                ],
              ),
            ),
          ),

          // Layered soft hills & twinkling stars
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _starsController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _SplashBackdropPainter(
                      twinkle: _starsController.value,
                    ),
                  );
                },
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Big lantern logo on a soft cream glow pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: FanoosColors.background.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(FanoosRadii.card),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const FanoosLogo(
                      size: 76,
                      showWordmark: true,
                      showEnglishSubtitle: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const FennyMascot(pose: FennyPose.waving, size: 176),
                  const SizedBox(height: 14),
                  Text(
                    isArabic
                        ? 'أهلاً بيك يا بطل في عالم فانوس!'
                        : 'Welcome, champ, to Fanoos!',
                    textAlign: TextAlign.center,
                    style: FanoosTypography.childBody(
                      isArabic: isArabic,
                      size: 22,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(flex: 2),
                  // Gentle 3-dot loader
                  AnimatedBuilder(
                    animation: _dotsController,
                    builder: (context, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final phase =
                              (_dotsController.value - index * 0.2) % 1.0;
                          final scale = phase < 0.5
                              ? 0.8 + phase * 0.8
                              : 1.2 - (phase - 0.5) * 0.8;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Transform.scale(
                              scale: scale.clamp(0.75, 1.25),
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: index == 1
                                      ? FanoosColors.accent
                                      : Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: () {
                      _navTimer?.cancel();
                      FanoosRouter.go(context, FanoosRoutes.welcome);
                    },
                    child: Text(
                      isArabic ? 'تخطي الانتظار' : 'Continue',
                      style: FanoosTypography.parentBody(
                        isArabic: isArabic,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackdropPainter extends CustomPainter {
  const _SplashBackdropPainter({required this.twinkle});

  final double twinkle;

  @override
  void paint(Canvas canvas, Size size) {
    // Twinkling stars
    final stars = [
      (Offset(size.width * 0.14, size.height * 0.12), 8.0, 0.0),
      (Offset(size.width * 0.84, size.height * 0.16), 10.0, 0.4),
      (Offset(size.width * 0.25, size.height * 0.26), 6.0, 0.7),
      (Offset(size.width * 0.76, size.height * 0.34), 7.5, 0.2),
      (Offset(size.width * 0.12, size.height * 0.48), 5.5, 0.6),
      (Offset(size.width * 0.88, size.height * 0.52), 6.5, 0.9),
    ];

    for (final (pos, r, offset) in stars) {
      final pulse = 0.45 + 0.55 * (((twinkle + offset) % 1.0));
      final paint = Paint()
        ..color = FanoosColors.accent.withValues(alpha: pulse * 0.85)
        ..style = PaintingStyle.fill;
      _drawStar(canvas, pos, r * (0.85 + pulse * 0.2), paint);
    }

    // Layered soft hills at the bottom
    final backHill = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.70,
        size.width * 0.68,
        size.height * 0.79,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.84,
        size.width,
        size.height * 0.76,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    final frontHill = Path()
      ..moveTo(0, size.height * 0.89)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.84,
        size.width * 0.58,
        size.height * 0.90,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.94,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r * 0.3, center.dy - r * 0.3)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx + r * 0.3, center.dy + r * 0.3)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r * 0.3, center.dy + r * 0.3)
      ..lineTo(center.dx - r, center.dy)
      ..lineTo(center.dx - r * 0.3, center.dy - r * 0.3)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter oldDelegate) =>
      oldDelegate.twinkle != twinkle;
}
