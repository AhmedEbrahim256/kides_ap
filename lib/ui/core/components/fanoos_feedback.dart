import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';
import '../illustrations/fenny_mascot.dart';
import 'fanoos_buttons.dart';
import 'fanoos_indicators.dart';

/// Mascot speech bubble with Fenny pose + rounded bubble tail.
class MascotSpeechBubble extends StatelessWidget {
  const MascotSpeechBubble({
    super.key,
    required this.message,
    required this.isArabic,
    this.pose = FennyPose.happy,
    this.mascotSize = 92,
    this.bubbleColor = FanoosColors.surface,
  });

  final String message;
  final bool isArabic;
  final FennyPose pose;
  final double mascotSize;
  final Color bubbleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FennyMascot(pose: pose, size: mascotSize),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(24),
                topEnd: const Radius.circular(24),
                bottomEnd: const Radius.circular(24),
                bottomStart: const Radius.circular(8),
              ),
              boxShadow: FanoosShadows.card,
            ),
            child: Text(
              message,
              style: FanoosTypography.childBody(
                isArabic: isArabic,
                size: 20,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum FanoosToastType {
  success,
  info,
  error,
  reward,
}

/// Floating / inline toast banner adhering to Fanoos colors.
class FanoosToastBanner extends StatelessWidget {
  const FanoosToastBanner({
    super.key,
    required this.message,
    required this.isArabic,
    this.type = FanoosToastType.success,
    this.onDismiss,
  });

  final String message;
  final bool isArabic;
  final FanoosToastType type;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (type) {
      FanoosToastType.success => (
          FanoosColors.success,
          Colors.white,
          Icons.check_circle_rounded,
        ),
      FanoosToastType.info => (
          FanoosColors.primary,
          Colors.white,
          Icons.info_rounded,
        ),
      FanoosToastType.error => (
          FanoosColors.softError,
          Colors.white,
          Icons.favorite_rounded,
        ),
      FanoosToastType.reward => (
          FanoosColors.accent,
          FanoosColors.text,
          Icons.auto_awesome_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: FanoosRadii.childButtonBorderRadius,
        boxShadow: FanoosShadows.card,
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: FanoosTypography.parentBody(
                isArabic: isArabic,
                size: 15,
                weight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              borderRadius: FanoosRadii.chipBorderRadius,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(Icons.close_rounded, color: fg, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}

/// Helper to show a soft floating toast inside the current ScaffoldMessenger.
void showFanoosToast(
  BuildContext context, {
  required String message,
  required bool isArabic,
  FanoosToastType type = FanoosToastType.success,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: Colors.transparent,
      duration: const Duration(milliseconds: 2400),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: EdgeInsets.zero,
      content: FanoosToastBanner(
        message: message,
        isArabic: isArabic,
        type: type,
        onDismiss: () => messenger.hideCurrentSnackBar(),
      ),
    ),
  );
}

/// Empty state widget with Fenny (thinking/sleepy) + CTA.
class FanoosEmptyState extends StatelessWidget {
  const FanoosEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isArabic,
    this.pose = FennyPose.thinking,
    this.ctaLabel,
    this.onCta,
  });

  final String title;
  final String subtitle;
  final bool isArabic;
  final FennyPose pose;
  final String? ctaLabel;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.cardBorderRadius,
        boxShadow: FanoosShadows.softCard,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FennyMascot(pose: pose, size: 120),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: FanoosTypography.childHeading(
              isArabic: isArabic,
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: FanoosTypography.childBody(
              isArabic: isArabic,
              size: 20,
              color: FanoosColors.mutedText,
            ),
          ),
          if (ctaLabel != null && onCta != null) ...[
            const SizedBox(height: 20),
            FanoosButton(
              label: ctaLabel!,
              onPressed: onCta,
              isArabic: isArabic,
              variant: FanoosButtonVariant.secondary,
            ),
          ],
        ],
      ),
    );
  }
}

/// Gentle non-flashing loading skeleton placeholder.
class FanoosLoadingSkeleton extends StatefulWidget {
  const FanoosLoadingSkeleton({
    super.key,
    this.rows = 3,
  });

  final int rows;

  @override
  State<FanoosLoadingSkeleton> createState() => _FanoosLoadingSkeletonState();
}

class _FanoosLoadingSkeletonState extends State<FanoosLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          FanoosColors.surfaceAlt,
          FanoosColors.border,
          _controller.value * 0.55,
        )!;

        return Column(
          children: List.generate(widget.rows, (index) {
            return Container(
              margin: EdgeInsets.only(bottom: index == widget.rows - 1 ? 0 : 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FanoosColors.surface,
                borderRadius: FanoosRadii.cardBorderRadius,
                boxShadow: FanoosShadows.softCard,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 16,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: FanoosRadii.chipBorderRadius,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 12,
                          width: 140,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: FanoosRadii.chipBorderRadius,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

/// Rewarding Success State with cheering Fenny, stars, and XP chip.
class FanoosSuccessState extends StatelessWidget {
  const FanoosSuccessState({
    super.key,
    required this.isArabic,
    this.title,
    this.subtitle,
    this.stars = 3,
    this.xpEarned = 50,
    this.ctaLabel,
    this.onCta,
  });

  final bool isArabic;
  final String? title;
  final String? subtitle;
  final int stars;
  final int xpEarned;
  final String? ctaLabel;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.cardBorderRadius,
        border: Border.all(
          color: FanoosColors.success.withValues(alpha: 0.45),
          width: 2,
        ),
        boxShadow: FanoosShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FennyMascot(pose: FennyPose.cheering, size: 132),
          const SizedBox(height: 10),
          FanoosStarRating(stars: stars, size: 34),
          const SizedBox(height: 10),
          Text(
            title ?? (isArabic ? 'برافو عليك!' : 'Awesome Job!'),
            textAlign: TextAlign.center,
            style: FanoosTypography.childHeading(
              isArabic: isArabic,
              size: 30,
              color: FanoosColors.successDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle ??
                (isArabic
                    ? 'خلصت الدرس بنجاح يا بطل!'
                    : 'You finished the lesson like a star!'),
            textAlign: TextAlign.center,
            style: FanoosTypography.childBody(
              isArabic: isArabic,
              size: 20,
              color: FanoosColors.mutedText,
            ),
          ),
          const SizedBox(height: 14),
          FanoosXpChip(xp: xpEarned),
          if (ctaLabel != null && onCta != null) ...[
            const SizedBox(height: 20),
            FanoosButton(
              label: ctaLabel!,
              onPressed: onCta,
              isArabic: isArabic,
              color: FanoosColors.success,
            ),
          ],
        ],
      ),
    );
  }
}

/// Gentle child-friendly Error State using soft-error #FF8FA3 (never harsh red).
class FanoosErrorState extends StatelessWidget {
  const FanoosErrorState({
    super.key,
    required this.isArabic,
    this.title,
    this.subtitle,
    this.retryLabel,
    this.onRetry,
  });

  final bool isArabic;
  final String? title;
  final String? subtitle;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.cardBorderRadius,
        border: Border.all(
          color: FanoosColors.softError.withValues(alpha: 0.6),
          width: 2,
        ),
        boxShadow: FanoosShadows.softCard,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FennyMascot(pose: FennyPose.encouraging, size: 120),
          const SizedBox(height: 10),
          Text(
            title ?? (isArabic ? 'جرّب تاني يا بطل' : 'Try again, champ!'),
            textAlign: TextAlign.center,
            style: FanoosTypography.childHeading(
              isArabic: isArabic,
              size: 28,
              color: FanoosColors.softErrorDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle ??
                (isArabic
                    ? 'ولا يهمك، كل محاولة بتقرّبك من الصح'
                    : 'No worries! Every try gets you closer.'),
            textAlign: TextAlign.center,
            style: FanoosTypography.childBody(
              isArabic: isArabic,
              size: 20,
              color: FanoosColors.mutedText,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            FanoosButton(
              label: retryLabel ?? (isArabic ? 'حاول تاني' : 'Try Again'),
              onPressed: onRetry,
              isArabic: isArabic,
              color: FanoosColors.softError,
            ),
          ],
        ],
      ),
    );
  }
}

