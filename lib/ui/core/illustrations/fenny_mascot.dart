import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The 6 expressive poses of Fenny (فِنّي), the baby fennec fox mascot.
enum FennyPose {
  happy,
  waving,
  thinking,
  cheering,
  sleepy,
  encouraging,
}

extension FennyPoseInfo on FennyPose {
  String label(bool isArabic) => switch (this) {
        FennyPose.happy => isArabic ? 'سعيد' : 'Happy',
        FennyPose.waving => isArabic ? 'بيسلّم' : 'Waving',
        FennyPose.thinking => isArabic ? 'بيفكّر' : 'Thinking',
        FennyPose.cheering => isArabic ? 'بيشجّع' : 'Cheering',
        FennyPose.sleepy => isArabic ? 'نعسان' : 'Sleepy',
        FennyPose.encouraging => isArabic ? 'مُشجّع' : 'Encouraging',
      };
}

/// Reusable flat-vector SVG mascot "Fenny" (فِنّي).
/// Made from clean rounded shapes & soft gradients with zero outlines.
class FennyMascot extends StatelessWidget {
  const FennyMascot({
    super.key,
    this.pose = FennyPose.happy,
    this.size = 160,
  });

  final FennyPose pose;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(
        _buildSvg(pose),
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }

  static String _buildSvg(FennyPose pose) {
    final isTilted = pose == FennyPose.thinking;
    final headTransform = isTilted ? 'transform="rotate(-6 100 95)"' : '';
    final earDrop = pose == FennyPose.sleepy ? 'transform="translate(0,6)"' : '';

    return '''
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <radialGradient id="glowGrad" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#FFB84D" stop-opacity="0.55"/>
      <stop offset="65%" stop-color="#FFB84D" stop-opacity="0.18"/>
      <stop offset="100%" stop-color="#FFB84D" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="furGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FCE0B6"/>
      <stop offset="100%" stop-color="#F5C384"/>
    </linearGradient>
    <linearGradient id="creamGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FFFDF8"/>
      <stop offset="100%" stop-color="#FFF2DC"/>
    </linearGradient>
    <linearGradient id="earInnerGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FFB5AC"/>
      <stop offset="100%" stop-color="#FF948A"/>
    </linearGradient>
    <linearGradient id="scarfGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#7B6EF6"/>
      <stop offset="100%" stop-color="#5849D8"/>
    </linearGradient>
    <linearGradient id="lanternGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#7A6DF5"/>
      <stop offset="100%" stop-color="#5243C7"/>
    </linearGradient>
  </defs>

  <!-- Soft ground shadow -->
  <ellipse cx="100" cy="186" rx="46" ry="8" fill="#6658E8" fill-opacity="0.12"/>

  <!-- Fluffy tail -->
  <path d="M58 158 C30 156, 22 132, 36 118 C48 106, 62 122, 66 144 Z" fill="url(#furGrad)"/>
  <circle cx="35" cy="123" r="10" fill="url(#creamGrad)"/>

  <!-- Body -->
  <ellipse cx="100" cy="152" rx="34" ry="30" fill="url(#furGrad)"/>
  <ellipse cx="100" cy="155" rx="22" ry="22" fill="url(#creamGrad)"/>

  <!-- Feet -->
  <ellipse cx="80" cy="179" rx="12" ry="7" fill="#F2B872"/>
  <ellipse cx="120" cy="179" rx="12" ry="7" fill="#F2B872"/>

  <!-- Scarf trailing tails -->
  <path d="M114 126 C128 134, 134 148, 126 158 C120 162, 113 154, 108 136 Z" fill="url(#scarfGrad)"/>
  <path d="M84 128 C76 138, 76 150, 82 154 C89 156, 94 146, 94 134 Z" fill="#5849D8"/>

  <!-- Head + Ears -->
  <g $headTransform>
    <g $earDrop>
      <!-- Left Big Fennec Ear -->
      <path d="M68 78 C46 58, 22 30, 32 16 C42 4, 72 34, 86 60 Z" fill="url(#furGrad)"/>
      <path d="M66 72 C50 56, 34 34, 40 25 C46 18, 66 40, 78 59 Z" fill="url(#earInnerGrad)"/>
      <!-- Right Big Fennec Ear -->
      <path d="M132 78 C154 58, 178 30, 168 16 C158 4, 128 34, 114 60 Z" fill="url(#furGrad)"/>
      <path d="M134 72 C150 56, 166 34, 160 25 C154 18, 134 40, 122 59 Z" fill="url(#earInnerGrad)"/>
    </g>

    <!-- Head silhouette -->
    <ellipse cx="100" cy="86" rx="44" ry="37" fill="url(#furGrad)"/>
    <!-- Cream cheek & face mask -->
    <ellipse cx="83" cy="94" rx="26" ry="22" fill="url(#creamGrad)"/>
    <ellipse cx="117" cy="94" rx="26" ry="22" fill="url(#creamGrad)"/>
    <ellipse cx="100" cy="98" rx="28" ry="20" fill="url(#creamGrad)"/>

    <!-- Soft blush cheeks -->
    <ellipse cx="68" cy="98" rx="7" ry="4.5" fill="#FF8FA3" fill-opacity="0.45"/>
    <ellipse cx="132" cy="98" rx="7" ry="4.5" fill="#FF8FA3" fill-opacity="0.45"/>

    <!-- Eyes & Mouth per pose -->
    ${_eyesAndMouth(pose)}

    <!-- Cute rounded nose -->
    <ellipse cx="100" cy="93" rx="5.5" ry="4" fill="#29304A"/>
    <ellipse cx="98.5" cy="91.8" rx="1.8" ry="1.1" fill="#FFFFFF" fill-opacity="0.65"/>
  </g>

  <!-- Purple Scarf collar -->
  <rect x="67" y="114" width="66" height="17" rx="8.5" fill="url(#scarfGrad)"/>
  <circle cx="114" cy="122" r="6.5" fill="#7B6EF6"/>

  <!-- Arms & Lantern per pose -->
  ${_armsAndLantern(pose)}

  <!-- Pose-specific ambient accents -->
  ${_poseDecorations(pose)}
</svg>
''';
  }

  static String _eyesAndMouth(FennyPose pose) {
    switch (pose) {
      case FennyPose.happy:
        return '''
          <circle cx="81" cy="82" r="8.5" fill="#29304A"/>
          <circle cx="78" cy="79" r="3" fill="#FFFFFF"/>
          <circle cx="84" cy="85" r="1.4" fill="#FFFFFF"/>
          <circle cx="119" cy="82" r="8.5" fill="#29304A"/>
          <circle cx="116" cy="79" r="3" fill="#FFFFFF"/>
          <circle cx="122" cy="85" r="1.4" fill="#FFFFFF"/>
          <path d="M90 101 Q100 111 110 101 Q100 106 90 101 Z" fill="#FF8A80"/>
          <ellipse cx="100" cy="105" rx="5" ry="2.6" fill="#FF6F7D"/>
        ''';
      case FennyPose.waving:
        return '''
          <circle cx="81" cy="82" r="8.5" fill="#29304A"/>
          <circle cx="78" cy="79" r="3" fill="#FFFFFF"/>
          <path d="M111 83 Q119 74 127 83 Q119 79 111 83 Z" fill="#29304A"/>
          <path d="M91 101 Q100 109 109 101 Q100 105 91 101 Z" fill="#29304A"/>
        ''';
      case FennyPose.thinking:
        return '''
          <circle cx="81" cy="82" r="8" fill="#29304A"/>
          <circle cx="83" cy="79" r="2.8" fill="#FFFFFF"/>
          <circle cx="119" cy="82" r="8" fill="#29304A"/>
          <circle cx="121" cy="79" r="2.8" fill="#FFFFFF"/>
          <!-- Raised brow -->
          <ellipse cx="81" cy="69" rx="7" ry="2.2" fill="#D99B5E"/>
          <ellipse cx="119" cy="71" rx="7" ry="2.2" fill="#D99B5E"/>
          <!-- Small curious mouth -->
          <circle cx="103" cy="103" r="3.5" fill="#29304A"/>
        ''';
      case FennyPose.cheering:
        return '''
          <path d="M72 84 Q81 73 90 84 Q81 78 72 84 Z" fill="#29304A"/>
          <path d="M110 84 Q119 73 128 84 Q119 78 110 84 Z" fill="#29304A"/>
          <path d="M88 99 Q100 115 112 99 Z" fill="#FF6F7D"/>
          <ellipse cx="100" cy="107" rx="6" ry="3" fill="#FF8FA3"/>
        ''';
      case FennyPose.sleepy:
        return '''
          <path d="M73 83 Q81 89 89 83 Q81 86 73 83 Z" fill="#29304A"/>
          <path d="M111 83 Q119 89 127 83 Q119 86 111 83 Z" fill="#29304A"/>
          <ellipse cx="100" cy="103" rx="4.5" ry="3.5" fill="#FF8FA3"/>
        ''';
      case FennyPose.encouraging:
        return '''
          <circle cx="81" cy="82" r="8.5" fill="#29304A"/>
          <circle cx="78" cy="79" r="3" fill="#FFFFFF"/>
          <circle cx="84" cy="85" r="1.4" fill="#FFFFFF"/>
          <circle cx="119" cy="82" r="8.5" fill="#29304A"/>
          <circle cx="116" cy="79" r="3" fill="#FFFFFF"/>
          <circle cx="122" cy="85" r="1.4" fill="#FFFFFF"/>
          <path d="M90 100 Q100 109 110 100 Q100 105 90 100 Z" fill="#29304A"/>
        ''';
    }
  }

  static String _lanternGroup({
    required double cx,
    required double cy,
    bool dim = false,
  }) {
    final glowOpacity = dim ? '0.45' : '1.0';
    return '''
      <g transform="translate($cx,$cy)">
        <circle cx="0" cy="14" r="24" fill="url(#glowGrad)" opacity="$glowOpacity"/>
        <!-- Handle -->
        <path d="M-7 0 Q0 -10 7 0" fill="none" stroke="none"/>
        <ellipse cx="0" cy="-3" rx="6" ry="4" fill="#4B3EC4"/>
        <ellipse cx="0" cy="-2" rx="3.5" ry="2.5" fill="#FFF9F0"/>
        <!-- Cap -->
        <rect x="-10" y="0" width="20" height="5" rx="2.5" fill="url(#lanternGrad)"/>
        <!-- Body -->
        <rect x="-12" y="4" width="24" height="22" rx="9" fill="url(#lanternGrad)"/>
        <!-- Glowing window -->
        <rect x="-8" y="8" width="16" height="14" rx="6" fill="#FFE29A" opacity="$glowOpacity"/>
        <!-- Inner star flame -->
        <path d="M0 10 L2 14 L6 15 L2 16.5 L0 20.5 L-2 16.5 L-6 15 L-2 14 Z" fill="#FFB84D"/>
        <!-- Base -->
        <rect x="-9" y="25" width="18" height="4.5" rx="2.2" fill="#4B3EC4"/>
      </g>
    ''';
  }

  static String _armsAndLantern(FennyPose pose) {
    switch (pose) {
      case FennyPose.happy:
        return '''
          <!-- Left relaxed arm -->
          <ellipse cx="66" cy="144" rx="10" ry="15" transform="rotate(24 66 144)" fill="url(#furGrad)"/>
          <!-- Right arm holding lantern -->
          <ellipse cx="136" cy="140" rx="10" ry="15" transform="rotate(-28 136 140)" fill="url(#furGrad)"/>
          ${_lanternGroup(cx: 152, cy: 138)}
        ''';
      case FennyPose.waving:
        return '''
          <!-- Raised waving left arm -->
          <ellipse cx="56" cy="116" rx="10" ry="16" transform="rotate(-38 56 116)" fill="url(#furGrad)"/>
          <circle cx="48" cy="103" r="8" fill="url(#creamGrad)"/>
          <!-- Right arm holding lantern -->
          <ellipse cx="136" cy="142" rx="10" ry="15" transform="rotate(-24 136 142)" fill="url(#furGrad)"/>
          ${_lanternGroup(cx: 153, cy: 140)}
        ''';
      case FennyPose.thinking:
        return '''
          <!-- Left paw near chin -->
          <ellipse cx="76" cy="128" rx="9" ry="14" transform="rotate(38 76 128)" fill="url(#furGrad)"/>
          <circle cx="84" cy="116" r="7.5" fill="url(#creamGrad)"/>
          <!-- Right arm holding lantern -->
          <ellipse cx="136" cy="142" rx="10" ry="15" transform="rotate(-25 136 142)" fill="url(#furGrad)"/>
          ${_lanternGroup(cx: 152, cy: 140)}
        ''';
      case FennyPose.cheering:
        return '''
          <!-- Left arm raised high -->
          <ellipse cx="58" cy="114" rx="10" ry="16" transform="rotate(-44 58 114)" fill="url(#furGrad)"/>
          <circle cx="48" cy="100" r="8" fill="url(#creamGrad)"/>
          <!-- Right arm raised holding lantern -->
          <ellipse cx="142" cy="114" rx="10" ry="16" transform="rotate(44 142 114)" fill="url(#furGrad)"/>
          <circle cx="152" cy="100" r="8" fill="url(#creamGrad)"/>
          ${_lanternGroup(cx: 158, cy: 84)}
        ''';
      case FennyPose.sleepy:
        return '''
          <!-- Cozy tucked arms holding dim lantern -->
          <ellipse cx="72" cy="146" rx="10" ry="14" transform="rotate(18 72 146)" fill="url(#furGrad)"/>
          <ellipse cx="130" cy="146" rx="10" ry="14" transform="rotate(-18 130 146)" fill="url(#furGrad)"/>
          ${_lanternGroup(cx: 146, cy: 146, dim: true)}
        ''';
      case FennyPose.encouraging:
        return '''
          <!-- Left encouraging paw forward -->
          <ellipse cx="58" cy="134" rx="10" ry="15" transform="rotate(48 58 134)" fill="url(#furGrad)"/>
          <circle cx="47" cy="126" r="8.5" fill="url(#creamGrad)"/>
          <!-- Right arm holding lantern -->
          <ellipse cx="136" cy="142" rx="10" ry="15" transform="rotate(-26 136 142)" fill="url(#furGrad)"/>
          ${_lanternGroup(cx: 153, cy: 140)}
        ''';
    }
  }

  static String _poseDecorations(FennyPose pose) {
    switch (pose) {
      case FennyPose.cheering:
        return '''
          <circle cx="30" cy="54" r="5" fill="#FFB84D"/>
          <circle cx="172" cy="48" r="4.5" fill="#38C9B5"/>
          <path d="M98 22 L101 28 L107 30 L101 32 L98 38 L95 32 L89 30 L95 28 Z" fill="#FFB84D"/>
          <circle cx="24" cy="92" r="3.5" fill="#FF8FA3"/>
        ''';
      case FennyPose.thinking:
        return '''
          <circle cx="150" cy="40" r="4" fill="#6658E8" fill-opacity="0.35"/>
          <circle cx="160" cy="28" r="6.5" fill="#6658E8" fill-opacity="0.3"/>
          <circle cx="174" cy="18" r="9.5" fill="#6658E8" fill-opacity="0.22"/>
        ''';
      case FennyPose.sleepy:
        return '''
          <circle cx="144" cy="36" r="5" fill="#6658E8" fill-opacity="0.25"/>
          <circle cx="158" cy="24" r="7" fill="#6658E8" fill-opacity="0.2"/>
        ''';
      case FennyPose.encouraging:
        return '''
          <path d="M35 92 C35 87, 42 86, 44 91 C46 86, 53 87, 53 92 C53 98, 44 103, 44 103 C44 103, 35 98, 35 92 Z" fill="#FF8FA3" fill-opacity="0.85"/>
        ''';
      case FennyPose.happy:
      case FennyPose.waving:
        return '''
          <path d="M32 68 L34 73 L39 75 L34 77 L32 82 L30 77 L25 75 L30 73 Z" fill="#FFB84D" fill-opacity="0.8"/>
        ''';
    }
  }
}

