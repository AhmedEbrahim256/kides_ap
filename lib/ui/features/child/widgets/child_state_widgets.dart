import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_inputs.dart';
import '../../../core/illustrations/fenny_mascot.dart';

/// Previewable async view states required on Child Learning / Rewards / Profile.
enum ChildViewState {
  ready,
  loading,
  empty,
  offlineError,
}

/// Compact pill bar allowing reviewers to preview Loading / Empty / Offline Error states.
class ChildViewStateToggleBar extends StatelessWidget {
  const ChildViewStateToggleBar({
    super.key,
    required this.current,
    required this.onChanged,
    required this.isArabic,
  });

  final ChildViewState current;
  final ValueChanged<ChildViewState> onChanged;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (ChildViewState.ready, isArabic ? 'عادي' : 'Ready'),
      (ChildViewState.loading, isArabic ? 'تحميل' : 'Loading'),
      (ChildViewState.empty, isArabic ? 'فارغ' : 'Empty'),
      (ChildViewState.offlineError, isArabic ? 'أوفلاين' : 'Offline'),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items.map((item) {
        final (state, label) = item;
        return FanoosChip(
          label: label,
          isArabic: isArabic,
          selected: current == state,
          onTap: () => onChanged(state),
        );
      }).toList(),
    );
  }
}

/// Renders Ready content or Loading Skeleton / Empty State / Offline Error ("مفيش إنترنت يا صديقي")
/// with Fenny in a fitting pose.
class ChildAsyncStateBody extends StatelessWidget {
  const ChildAsyncStateBody({
    super.key,
    required this.state,
    required this.isArabic,
    required this.readyChild,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyPose,
    required this.onRetry,
    this.emptyCtaLabel,
    this.onEmptyCta,
  });

  final ChildViewState state;
  final bool isArabic;
  final Widget readyChild;
  final String emptyTitle;
  final String emptySubtitle;
  final FennyPose emptyPose;
  final VoidCallback onRetry;
  final String? emptyCtaLabel;
  final VoidCallback? onEmptyCta;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ChildViewState.ready => readyChild,
      ChildViewState.loading => Column(
          children: [
            MascotSpeechBubble(
              pose: FennyPose.thinking,
              isArabic: isArabic,
              mascotSize: 80,
              message: isArabic
                  ? 'ثانية واحدة بنجهز حاجاتك الحلوة...'
                  : 'Getting your awesome stuff ready...',
            ),
            const SizedBox(height: 14),
            const FanoosLoadingSkeleton(rows: 3),
          ],
        ),
      ChildViewState.empty => FanoosEmptyState(
          title: emptyTitle,
          subtitle: emptySubtitle,
          isArabic: isArabic,
          pose: emptyPose,
          ctaLabel: emptyCtaLabel,
          onCta: onEmptyCta,
        ),
      ChildViewState.offlineError => FanoosErrorState(
          isArabic: isArabic,
          title: isArabic ? 'مفيش إنترنت يا صديقي' : 'No internet, friend!',
          subtitle: isArabic
              ? 'اتأكد من الواي فاي وجرّب تاني، أو افتح دروسك المحملة!'
              : 'Check your Wi-Fi and try again, or open downloaded lessons!',
          retryLabel: isArabic ? 'جرّب تاني' : 'Try Again',
          onRetry: onRetry,
        ),
    };
  }
}

/// Badge metadata model for `/child/rewards`.
class FanoosBadgeItem {
  const FanoosBadgeItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.hintAr,
    required this.hintEn,
    required this.color,
    required this.iconKind,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String hintAr;
  final String hintEn;
  final Color color;
  final String iconKind;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String hint(bool isArabic) => isArabic ? hintAr : hintEn;
}

/// Fenny wearable accessory item unlocked strictly with stars earned from learning.
class FennyAccessoryItem {
  const FennyAccessoryItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.starCost,
    required this.kind,
    required this.color,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final int starCost;
  final String kind; // 'hat' or 'scarf'
  final Color color;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

/// Flat-vector SVG badge artwork (vivid when earned, soft silhouette when unearned).
class BadgeVectorArtwork extends StatelessWidget {
  const BadgeVectorArtwork({
    super.key,
    required this.badge,
    required this.earned,
    this.size = 64,
  });

  final FanoosBadgeItem badge;
  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hex = earned
        ? '#${badge.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}'
        : '#D8D5E8';
    final innerHex = earned ? '#FFB84D' : '#F1F0FF';

    final centerShape = switch (badge.iconKind) {
      'rocket' => '<path d="M40 20 L50 44 L40 39 L30 44 Z" fill="$innerHex"/>',
      'flame' =>
        '<path d="M40 20 C46 28, 50 34, 48 44 C46 50, 34 50, 32 44 C30 35, 36 28, 40 20 Z" fill="$innerHex"/>',
      'book' =>
        '<rect x="26" y="25" width="28" height="26" rx="6" fill="$innerHex"/>',
      _ =>
        '<path d="M40 20 L45 31 L57 33 L48 41 L50 53 L40 47 L30 53 L32 41 L23 33 L35 31 Z" fill="$innerHex"/>',
    };

    final svg = '''
<svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
  <circle cx="40" cy="40" r="34" fill="$hex"/>
  <circle cx="40" cy="40" r="26" fill="#FFFFFF" fill-opacity="0.24"/>
  $centerShape
</svg>
''';

    return Opacity(
      opacity: earned ? 1.0 : 0.72,
      child: SizedBox(
        width: size,
        height: size,
        child: SvgPicture.string(svg),
      ),
    );
  }
}

/// Flat-vector SVG artwork for Fenny's hats & scarves unlocked with stars.
class FennyAccessoryArtwork extends StatelessWidget {
  const FennyAccessoryArtwork({
    super.key,
    required this.item,
    this.size = 56,
  });

  final FennyAccessoryItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hex =
        '#${item.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    final svg = item.kind == 'hat'
        ? '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 42 L18 18 L32 30 L46 18 L52 42 Z" fill="$hex"/>
  <rect x="10" y="40" width="44" height="10" rx="5" fill="$hex"/>
  <circle cx="32" cy="30" r="4" fill="#FFF9F0"/>
</svg>
'''
        : '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
  <rect x="12" y="18" width="40" height="14" rx="7" fill="$hex"/>
  <path d="M36 28 L48 48 L36 52 L28 32 Z" fill="$hex"/>
  <circle cx="24" cy="25" r="3" fill="#FFF9F0"/>
</svg>
''';

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FanoosColors.lighterTint(item.color),
        borderRadius: BorderRadius.circular(FanoosRadii.childButton),
      ),
      child: SvgPicture.string(svg),
    );
  }
}
