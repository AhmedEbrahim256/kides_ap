import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_typography.dart';

/// Fanoos brand logo: rounded purple lantern with a star flame + "فانوس".
class FanoosLogo extends StatelessWidget {
  const FanoosLogo({
    super.key,
    this.size = 48,
    this.showWordmark = true,
    this.showEnglishSubtitle = false,
  });

  final double size;
  final bool showWordmark;
  final bool showEnglishSubtitle;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(_lanternSvg),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'فانوس',
              style: FanoosTypography.childHeading(
                isArabic: true,
                size: size * 0.62 < 28 ? 28 : (size * 0.62).clamp(28.0, 40.0),
                color: FanoosColors.primary,
              ).copyWith(height: 1.05),
            ),
            if (showEnglishSubtitle)
              Text(
                'Fanoos',
                style: FanoosTypography.caption(
                  isArabic: false,
                  size: 13,
                  color: FanoosColors.mutedText,
                  weight: FontWeight.w800,
                ),
              ),
          ],
        ),
      ],
    );
  }

  static const String _lanternSvg = '''
<svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="logoLantern" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#7B6EF6"/>
      <stop offset="100%" stop-color="#5849D8"/>
    </linearGradient>
    <radialGradient id="logoGlow" cx="50%" cy="55%" r="50%">
      <stop offset="0%" stop-color="#FFB84D" stop-opacity="0.45"/>
      <stop offset="100%" stop-color="#FFB84D" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="40" cy="44" r="36" fill="url(#logoGlow)"/>
  <!-- Top ring -->
  <ellipse cx="40" cy="11" rx="9" ry="6" fill="#4B3EC4"/>
  <ellipse cx="40" cy="11" rx="5" ry="3" fill="#FFF9F0"/>
  <!-- Dome -->
  <path d="M23 22 C23 15, 57 15, 57 22 Z" fill="#4B3EC4"/>
  <!-- Lantern Body -->
  <rect x="18" y="21" width="44" height="40" rx="16" fill="url(#logoLantern)"/>
  <!-- Inner Warm Window -->
  <rect x="25" y="27" width="30" height="28" rx="11" fill="#FFF5DF"/>
  <!-- Star Flame -->
  <path d="M40 31 L43.5 38 L51 41 L43.5 44 L40 51 L36.5 44 L29 41 L36.5 38 Z" fill="#FFB84D"/>
  <circle cx="40" cy="41" r="3.2" fill="#FFF9F0"/>
  <!-- Base -->
  <rect x="23" y="60" width="34" height="7" rx="3.5" fill="#4B3EC4"/>
  <rect x="28" y="66" width="24" height="5" rx="2.5" fill="#6658E8"/>
</svg>
''';
}

