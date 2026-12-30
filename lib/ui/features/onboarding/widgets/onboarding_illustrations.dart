import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../app/app_state.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../core/illustrations/fenny_mascot.dart';

/// Slide 1 illustration: Fenny + a TV-shaped cartoon frame.
class WelcomeTvCartoonIllustration extends StatelessWidget {
  const WelcomeTvCartoonIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      width: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.string(
            _tvFrameSvg,
            width: 280,
            height: 220,
          ),
          const Positioned(
            top: 48,
            child: FennyMascot(
              pose: FennyPose.happy,
              size: 132,
            ),
          ),
        ],
      ),
    );
  }

  static const String _tvFrameSvg = '''
<svg viewBox="0 0 280 220" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="tvBody" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#7B6EF6"/>
      <stop offset="100%" stop-color="#5849D8"/>
    </linearGradient>
    <linearGradient id="tvScreen" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FFFDF9"/>
      <stop offset="100%" stop-color="#F1F0FF"/>
    </linearGradient>
  </defs>
  <!-- Antennas -->
  <path d="M110 34 L88 12" stroke="#6658E8" stroke-width="6" stroke-linecap="round"/>
  <path d="M170 34 L192 12" stroke="#38C9B5" stroke-width="6" stroke-linecap="round"/>
  <circle cx="86" cy="12" r="7" fill="#FFB84D"/>
  <circle cx="194" cy="12" r="7" fill="#38C9B5"/>
  <!-- TV outer shell -->
  <rect x="26" y="34" width="228" height="162" rx="34" fill="url(#tvBody)"/>
  <!-- TV inner screen -->
  <rect x="42" y="48" width="196" height="128" rx="24" fill="url(#tvScreen)"/>
  <!-- Soft pastel hills inside screen -->
  <path d="M42 146 Q100 120 156 146 T238 144 L238 176 L42 176 Z" fill="#E7FBF7"/>
  <!-- TV stand feet -->
  <rect x="74" y="192" width="26" height="14" rx="7" fill="#4B3EC4"/>
  <rect x="180" y="192" width="26" height="14" rx="7" fill="#4B3EC4"/>
  <!-- Control dials -->
  <circle cx="222" cy="154" r="9" fill="#FFB84D"/>
  <circle cx="222" cy="130" r="6" fill="#38C9B5"/>
  <!-- Sparkles -->
  <path d="M22 68 L26 76 L34 79 L26 82 L22 90 L18 82 L10 79 L18 76 Z" fill="#FFB84D"/>
  <circle cx="264" cy="54" r="6" fill="#38C9B5"/>
</svg>
''';
}

/// Slide 2 illustration: Game controller + glowing stars.
class WelcomeGameIllustration extends StatelessWidget {
  const WelcomeGameIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      width: 280,
      child: SvgPicture.string(_gameSvg),
    );
  }

  static const String _gameSvg = '''
<svg viewBox="0 0 280 240" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="padGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#38C9B5"/>
      <stop offset="100%" stop-color="#259F8F"/>
    </linearGradient>
  </defs>
  <!-- Background halo -->
  <circle cx="140" cy="126" r="88" fill="#E7FBF7"/>
  <circle cx="140" cy="126" r="64" fill="#F1F0FF"/>
  <!-- Floating stars -->
  <path d="M62 56 L67 68 L79 72 L67 76 L62 88 L57 76 L45 72 L57 68 Z" fill="#FFB84D"/>
  <path d="M216 48 L220 58 L230 61 L220 64 L216 74 L212 64 L202 61 L212 58 Z" fill="#6658E8"/>
  <path d="M140 28 L145 40 L157 44 L145 48 L140 60 L135 48 L123 44 L135 40 Z" fill="#FFB84D"/>
  <circle cx="48" cy="158" r="7" fill="#FF8A65"/>
  <circle cx="232" cy="166" r="8" fill="#4DA3FF"/>
  <!-- Gamepad handles -->
  <ellipse cx="78" cy="148" rx="34" ry="44" transform="rotate(18 78 148)" fill="url(#padGrad)"/>
  <ellipse cx="202" cy="148" rx="34" ry="44" transform="rotate(-18 202 148)" fill="url(#padGrad)"/>
  <!-- Gamepad bridge -->
  <rect x="74" y="96" width="132" height="72" rx="34" fill="url(#padGrad)"/>
  <!-- Inner white faceplate -->
  <rect x="88" y="108" width="104" height="44" rx="22" fill="#FFF9F0" fill-opacity="0.22"/>
  <!-- D-Pad -->
  <rect x="72" y="122" width="32" height="12" rx="6" fill="#FFF9F0"/>
  <rect x="82" y="112" width="12" height="32" rx="6" fill="#FFF9F0"/>
  <!-- Action buttons -->
  <circle cx="196" cy="116" r="8" fill="#FFB84D"/>
  <circle cx="212" cy="130" r="8" fill="#FF8FA3"/>
  <circle cx="180" cy="130" r="8" fill="#4DA3FF"/>
  <circle cx="196" cy="144" r="8" fill="#4CD08A"/>
  <!-- Center play star -->
  <circle cx="140" cy="130" r="14" fill="#6658E8"/>
  <path d="M136 123 L148 130 L136 137 Z" fill="#FFFFFF"/>
</svg>
''';
}

/// Slide 3 illustration: Shield + Parent Dashboard preview.
class WelcomeParentShieldIllustration extends StatelessWidget {
  const WelcomeParentShieldIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      width: 280,
      child: SvgPicture.string(_shieldDashSvg),
    );
  }

  static const String _shieldDashSvg = '''
<svg viewBox="0 0 280 240" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="shieldGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#6658E8"/>
      <stop offset="100%" stop-color="#38C9B5"/>
    </linearGradient>
  </defs>
  <circle cx="140" cy="122" r="88" fill="#F1F0FF"/>
  <!-- Dashboard card -->
  <rect x="44" y="60" width="176" height="132" rx="26" fill="#FFFFFF"/>
  <!-- Header pill -->
  <rect x="64" y="80" width="84" height="14" rx="7" fill="#F1F0FF"/>
  <!-- Bar chart -->
  <rect x="66" y="138" width="18" height="34" rx="9" fill="#6658E8"/>
  <rect x="94" y="120" width="18" height="52" rx="9" fill="#38C9B5"/>
  <rect x="122" y="108" width="18" height="64" rx="9" fill="#FFB84D"/>
  <rect x="150" y="128" width="18" height="44" rx="9" fill="#4DA3FF"/>
  <!-- Floating Shield Badge -->
  <path d="M204 54 L242 70 V106 C242 134 222 152 204 160 C186 152 166 134 166 106 V70 Z" fill="url(#shieldGrad)"/>
  <path d="M190 106 L200 116 L220 94" stroke="#FFFFFF" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
  <!-- Sparkles -->
  <circle cx="48" cy="48" r="6" fill="#FFB84D"/>
  <circle cx="238" cy="182" r="7" fill="#38C9B5"/>
</svg>
''';
}

/// Bespoke flat-vector illustration for each stage card in `/level`.
class LevelStageIllustration extends StatelessWidget {
  const LevelStageIllustration({
    super.key,
    required this.stage,
    this.size = 64,
  });

  final FanoosLevelStage stage;
  final double size;

  @override
  Widget build(BuildContext context) {
    final svg = switch (stage) {
      FanoosLevelStage.toddler => '''
        <svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
          <rect x="10" y="44" width="26" height="24" rx="7" fill="#FFB84D"/>
          <rect x="42" y="44" width="26" height="24" rx="7" fill="#38C9B5"/>
          <rect x="26" y="16" width="28" height="24" rx="7" fill="#6658E8"/>
          <circle cx="40" cy="28" r="5" fill="#FFF9F0"/>
        </svg>
      ''',
      FanoosLevelStage.preschool => '''
        <svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
          <circle cx="40" cy="42" r="28" fill="#FFF0EA"/>
          <path d="M40 16 L58 58 L22 58 Z" fill="#FF8A65"/>
          <circle cx="54" cy="26" r="10" fill="#FFB84D"/>
          <rect x="16" y="48" width="20" height="18" rx="6" fill="#38C9B5"/>
        </svg>
      ''',
      FanoosLevelStage.kindergarten => '''
        <svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
          <rect x="18" y="22" width="44" height="46" rx="16" fill="#4DA3FF"/>
          <rect x="28" y="12" width="24" height="14" rx="7" fill="#2D7FD9"/>
          <rect x="24" y="40" width="32" height="18" rx="8" fill="#FFF9F0"/>
          <path d="M40 24 L43 30 L49 32 L43 34 L40 40 L37 34 L31 32 L37 30 Z" fill="#FFB84D"/>
        </svg>
      ''',
      FanoosLevelStage.primary => '''
        <svg viewBox="0 0 80 80" xmlns="http://www.w3.org/2000/svg">
          <rect x="12" y="24" width="28" height="40" rx="8" fill="#6658E8"/>
          <rect x="40" y="24" width="28" height="40" rx="8" fill="#7B6EF6"/>
          <rect x="18" y="32" width="16" height="4" rx="2" fill="#FFF9F0"/>
          <rect x="18" y="41" width="14" height="4" rx="2" fill="#FFF9F0"/>
          <path d="M40 10 L48 26 L32 26 Z" fill="#FFB84D"/>
          <circle cx="56" cy="40" r="7" fill="#38C9B5"/>
        </svg>
      ''',
    };

    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(svg),
    );
  }
}

/// Flat-vector SVG icon for learning preference chips in Step 3 of `/child-setup`.
class LearningPrefIllustration extends StatelessWidget {
  const LearningPrefIllustration({
    super.key,
    required this.pref,
    this.size = 38,
  });

  final LearningPreference pref;
  final double size;

  @override
  Widget build(BuildContext context) {
    final svg = switch (pref) {
      LearningPreference.cartoons => '''
        <svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
          <rect x="6" y="10" width="36" height="28" rx="10" fill="#6658E8"/>
          <rect x="10" y="14" width="28" height="20" rx="6" fill="#FFF9F0"/>
          <path d="M21 19 L30 24 L21 29 Z" fill="#FFB84D"/>
        </svg>
      ''',
      LearningPreference.games => '''
        <svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
          <rect x="6" y="14" width="36" height="22" rx="11" fill="#38C9B5"/>
          <rect x="13" y="22" width="10" height="4" rx="2" fill="#FFF9F0"/>
          <rect x="16" y="19" width="4" height="10" rx="2" fill="#FFF9F0"/>
          <circle cx="32" cy="22" r="3" fill="#FFB84D"/>
          <circle cx="36" cy="27" r="3" fill="#FF8FA3"/>
        </svg>
      ''',
      LearningPreference.stories => '''
        <svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
          <rect x="8" y="10" width="16" height="28" rx="5" fill="#FF8A65"/>
          <rect x="24" y="10" width="16" height="28" rx="5" fill="#FFB84D"/>
          <circle cx="24" cy="24" r="4" fill="#FFF9F0"/>
        </svg>
      ''',
      LearningPreference.songs => '''
        <svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
          <circle cx="16" cy="34" r="7" fill="#4DA3FF"/>
          <circle cx="33" cy="30" r="7" fill="#6658E8"/>
          <rect x="20" y="12" width="5" height="22" rx="2.5" fill="#4DA3FF"/>
          <rect x="37" y="9" width="5" height="21" rx="2.5" fill="#6658E8"/>
          <path d="M20 12 L42 8 L42 14 L20 18 Z" fill="#38C9B5"/>
        </svg>
      ''',
      LearningPreference.drawing => '''
        <svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
          <circle cx="24" cy="25" r="16" fill="#FFB84D"/>
          <circle cx="18" cy="20" r="3.5" fill="#FF8FA3"/>
          <circle cx="28" cy="18" r="3.5" fill="#6658E8"/>
          <circle cx="32" cy="27" r="3.5" fill="#38C9B5"/>
          <circle cx="18" cy="30" r="3.5" fill="#FFF9F0"/>
        </svg>
      ''',
    };

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FanoosColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SvgPicture.string(svg),
    );
  }
}
