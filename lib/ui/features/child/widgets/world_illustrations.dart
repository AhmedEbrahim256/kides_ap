import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../design_system/fanoos_colors.dart';

/// Unique flat-vector illustrated scene + character for each of the 5 worlds:
/// - Math: Lion King with crown
/// - Science: Astronaut Cat
/// - Arabic: Bird in a garden
/// - English: Pirate Parrot
/// - Discovery: Explorer Turtle
class WorldSceneIllustration extends StatelessWidget {
  const WorldSceneIllustration({
    super.key,
    required this.worldId,
    this.width = 160,
    this.height = 110,
  });

  final String worldId;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: SvgPicture.string(
        _svgForWorld(worldId),
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }

  static String _svgForWorld(String worldId) {
    return switch (worldId) {
      'math' => '''
<svg viewBox="0 0 180 120" xmlns="http://www.w3.org/2000/svg">
  <!-- Soft background hill & floating math shapes -->
  <path d="M0 96 Q45 72 95 92 T180 86 L180 120 L0 120 Z" fill="#FFFFFF" fill-opacity="0.22"/>
  <circle cx="34" cy="30" r="14" fill="#FFB84D" fill-opacity="0.35"/>
  <rect x="132" y="20" width="22" height="22" rx="7" transform="rotate(14 143 31)" fill="#FFFFFF" fill-opacity="0.25"/>
  <path d="M24 72 L36 52 L48 72 Z" fill="#38C9B5" fill-opacity="0.7"/>
  <!-- Lion King with Golden Crown -->
  <g transform="translate(92,62)">
    <!-- Mane -->
    <circle cx="0" cy="4" r="34" fill="#FF9E44"/>
    <circle cx="-22" cy="-16" r="10" fill="#FFB84D"/>
    <circle cx="22" cy="-16" r="10" fill="#FFB84D"/>
    <!-- Golden Crown -->
    <path d="M-18 -24 L-14 -42 L-4 -30 L0 -45 L4 -30 L14 -42 L18 -24 Z" fill="#FFB84D"/>
    <circle cx="0" cy="-31" r="3" fill="#FFF9F0"/>
    <!-- Face -->
    <circle cx="0" cy="6" r="24" fill="#FFD17A"/>
    <ellipse cx="0" cy="14" rx="13" ry="9" fill="#FFF3D6"/>
    <circle cx="-9" cy="2" r="3.8" fill="#29304A"/>
    <circle cx="9" cy="2" r="3.8" fill="#29304A"/>
    <circle cx="-10" cy="1" r="1.3" fill="#FFFFFF"/>
    <circle cx="8" cy="1" r="1.3" fill="#FFFFFF"/>
    <path d="M-4 10 L4 10 L0 14 Z" fill="#29304A"/>
    <path d="M-6 17 Q0 22 6 17" stroke="#29304A" stroke-width="2.2" stroke-linecap="round" fill="none"/>
  </g>
</svg>
''',
      'science' => '''
<svg viewBox="0 0 180 120" xmlns="http://www.w3.org/2000/svg">
  <!-- Ringed planet & stars -->
  <circle cx="34" cy="34" r="16" fill="#FFB84D" fill-opacity="0.85"/>
  <ellipse cx="34" cy="36" rx="26" ry="6" transform="rotate(-18 34 36)" fill="none" stroke="#FFF9F0" stroke-width="3.5" stroke-opacity="0.7"/>
  <circle cx="146" cy="26" r="4" fill="#FFB84D"/>
  <circle cx="158" cy="54" r="3" fill="#FFFFFF" fill-opacity="0.7"/>
  <path d="M0 98 Q60 76 120 96 T180 90 L180 120 L0 120 Z" fill="#FFFFFF" fill-opacity="0.2"/>
  <!-- Astronaut Cat -->
  <g transform="translate(96,64)">
    <!-- Space suit body -->
    <rect x="-20" y="18" width="40" height="26" rx="13" fill="#FFFFFF"/>
    <rect x="-10" y="25" width="20" height="10" rx="5" fill="#6658E8"/>
    <!-- Glass Helmet -->
    <circle cx="0" cy="0" r="31" fill="#EBF5FF" fill-opacity="0.55"/>
    <!-- Cat ears & head -->
    <path d="M-19 -6 L-22 -25 L-6 -15 Z" fill="#FF8A65"/>
    <path d="M19 -6 L22 -25 L6 -15 Z" fill="#FF8A65"/>
    <circle cx="0" cy="2" r="22" fill="#FFA485"/>
    <ellipse cx="0" cy="9" rx="13" ry="8" fill="#FFF2EC"/>
    <circle cx="-8" cy="-1" r="3.6" fill="#29304A"/>
    <circle cx="8" cy="-1" r="3.6" fill="#29304A"/>
    <ellipse cx="0" cy="6" rx="3" ry="2" fill="#FF8FA3"/>
    <!-- Helmet glare -->
    <path d="M-20 -14 Q-12 -24 2 -22" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round" fill="none"/>
  </g>
</svg>
''',
      'arabic' => '''
<svg viewBox="0 0 180 120" xmlns="http://www.w3.org/2000/svg">
  <!-- Sunny garden bushes & flowers -->
  <circle cx="30" cy="28" r="14" fill="#FFB84D" fill-opacity="0.9"/>
  <circle cx="38" cy="100" r="32" fill="#4CD08A" fill-opacity="0.75"/>
  <circle cx="144" cy="102" r="36" fill="#38C9B5" fill-opacity="0.65"/>
  <circle cx="90" cy="108" r="34" fill="#4CD08A" fill-opacity="0.85"/>
  <circle cx="38" cy="84" r="7" fill="#FFF9F0"/>
  <circle cx="38" cy="84" r="3" fill="#FFB84D"/>
  <circle cx="146" cy="84" r="7" fill="#FFF9F0"/>
  <circle cx="146" cy="84" r="3" fill="#FF8FA3"/>
  <!-- Cute Bird in Garden -->
  <g transform="translate(92,58)">
    <!-- Wing & tail -->
    <path d="M-28 4 L-44 -6 L-34 14 Z" fill="#4DA3FF"/>
    <ellipse cx="0" cy="6" rx="26" ry="22" fill="#FFF9F0"/>
    <ellipse cx="-6" cy="8" rx="14" ry="11" fill="#4DA3FF"/>
    <!-- Head crest -->
    <circle cx="8" cy="-16" r="6" fill="#FFB84D"/>
    <!-- Eye & Beak -->
    <circle cx="13" cy="-2" r="4" fill="#29304A"/>
    <circle cx="14" cy="-3.5" r="1.4" fill="#FFFFFF"/>
    <path d="M24 0 L35 4 L24 9 Z" fill="#FFB84D"/>
    <circle cx="8" cy="6" r="4.5" fill="#FF8FA3" fill-opacity="0.45"/>
  </g>
</svg>
''',
      'english' => '''
<svg viewBox="0 0 180 120" xmlns="http://www.w3.org/2000/svg">
  <!-- Sea waves & sunny island -->
  <path d="M0 90 Q30 78 60 90 T120 90 T180 90 L180 120 L0 120 Z" fill="#FFFFFF" fill-opacity="0.26"/>
  <circle cx="144" cy="28" r="13" fill="#FFB84D" fill-opacity="0.9"/>
  <circle cx="34" cy="36" r="12" fill="#FFFFFF" fill-opacity="0.25"/>
  <!-- Pirate Parrot -->
  <g transform="translate(92,62)">
    <!-- Body -->
    <ellipse cx="0" cy="14" rx="22" ry="26" fill="#4CD08A"/>
    <ellipse cx="-14" cy="14" rx="11" ry="18" transform="rotate(14 -14 14)" fill="#38C9B5"/>
    <!-- Head -->
    <circle cx="2" cy="-12" r="20" fill="#4CD08A"/>
    <!-- Pirate Bandana Hat -->
    <path d="M-20 -18 Q2 -36 24 -18 L20 -10 L-16 -10 Z" fill="#6658E8"/>
    <circle cx="2" cy="-22" r="4" fill="#FFB84D"/>
    <!-- Eye & Cute Patch -->
    <circle cx="-6" cy="-10" r="5" fill="#FFFFFF"/>
    <circle cx="-5" cy="-10" r="2.6" fill="#29304A"/>
    <circle cx="10" cy="-10" r="5.5" fill="#29304A"/>
    <!-- Curved Parrot Beak -->
    <path d="M12 -4 Q26 -4 24 8 Q16 8 10 4 Z" fill="#FFB84D"/>
  </g>
</svg>
''',
      _ => '''
<svg viewBox="0 0 180 120" xmlns="http://www.w3.org/2000/svg">
  <!-- Pyramids & Desert Sun -->
  <circle cx="144" cy="28" r="14" fill="#FFF9F0" fill-opacity="0.5"/>
  <path d="M12 96 L48 44 L84 96 Z" fill="#FFFFFF" fill-opacity="0.26"/>
  <path d="M108 96 L138 56 L168 96 Z" fill="#FFFFFF" fill-opacity="0.22"/>
  <path d="M0 96 Q90 82 180 96 L180 120 L0 120 Z" fill="#FFFFFF" fill-opacity="0.24"/>
  <!-- Explorer Turtle -->
  <g transform="translate(90,66)">
    <!-- Shell -->
    <path d="M-28 16 C-28 -8, 28 -8, 28 16 Z" fill="#38C9B5"/>
    <circle cx="0" cy="4" r="9" fill="#259F8F"/>
    <!-- Feet -->
    <ellipse cx="-16" cy="20" rx="8" ry="5" fill="#4CD08A"/>
    <ellipse cx="14" cy="20" rx="8" ry="5" fill="#4CD08A"/>
    <!-- Head -->
    <circle cx="24" cy="2" r="15" fill="#4CD08A"/>
    <!-- Explorer Hat -->
    <ellipse cx="24" cy="-9" rx="18" ry="5" fill="#6658E8"/>
    <path d="M12 -10 C12 -22, 36 -22, 36 -10 Z" fill="#7B6EF6"/>
    <!-- Eyes & Smile -->
    <circle cx="28" cy="0" r="3.4" fill="#29304A"/>
    <circle cx="29" cy="-1.2" r="1.2" fill="#FFFFFF"/>
    <path d="M25 8 Q31 12 36 8" stroke="#29304A" stroke-width="2" stroke-linecap="round" fill="none"/>
  </g>
</svg>
''',
    };
  }
}

/// Flat-vector treasure chest for Chapter Checkpoints on the Journey Map.
class TreasureChestSvg extends StatelessWidget {
  const TreasureChestSvg({
    super.key,
    this.size = 44,
    this.locked = false,
  });

  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final bodyColor = locked ? '#C7C3D9' : '#FFB84D';
    final bandColor = locked ? '#9A95B0' : '#D98F24';
    final lockColor = locked ? '#7A809C' : '#6658E8';

    final svg = '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
  <path d="M10 28 C10 14, 54 14, 54 28 Z" fill="$bandColor"/>
  <rect x="8" y="26" width="48" height="26" rx="8" fill="$bodyColor"/>
  <rect x="8" y="24" width="48" height="7" rx="3.5" fill="$bandColor"/>
  <rect x="26" y="22" width="12" height="16" rx="5" fill="$lockColor"/>
  <circle cx="32" cy="30" r="3" fill="#FFF9F0"/>
</svg>
''';

    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(svg),
    );
  }
}

/// Colorful flat-vector icon badge for the 7 Quick Games on `/child/explore`.
class QuickGameIllustration extends StatelessWidget {
  const QuickGameIllustration({
    super.key,
    required this.gameId,
    required this.world,
    this.size = 56,
  });

  final String gameId;
  final FanoosWorldPalette world;
  final double size;

  @override
  Widget build(BuildContext context) {
    final iconData = switch (gameId) {
      'game-balloons' => Icons.celebration_rounded,
      'game-memory' => Icons.grid_view_rounded,
      'game-letters' => Icons.abc_rounded,
      'game-colors' => Icons.palette_rounded,
      'game-senses' => Icons.visibility_rounded,
      'game-shapes' => Icons.category_rounded,
      _ => Icons.explore_rounded,
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [world.main, world.darker],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(iconData, color: Colors.white, size: size * 0.54),
    );
  }
}

