import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_typography.dart';

/// 12 flat-vector animal avatars for Fanoos child profiles.
enum FanoosAnimalAvatar {
  fennec,
  lion,
  bunny,
  owl,
  cat,
  panda,
  koala,
  bear,
  turtle,
  dolphin,
  penguin,
  giraffe,
}

extension FanoosAnimalAvatarInfo on FanoosAnimalAvatar {
  String label(bool isArabic) => switch (this) {
        FanoosAnimalAvatar.fennec => isArabic ? 'فِنّي' : 'Fennec',
        FanoosAnimalAvatar.lion => isArabic ? 'أسد' : 'Lion',
        FanoosAnimalAvatar.bunny => isArabic ? 'أرنوب' : 'Bunny',
        FanoosAnimalAvatar.owl => isArabic ? 'بومة' : 'Owl',
        FanoosAnimalAvatar.cat => isArabic ? 'قطة' : 'Cat',
        FanoosAnimalAvatar.panda => isArabic ? 'باندا' : 'Panda',
        FanoosAnimalAvatar.koala => isArabic ? 'كوالا' : 'Koala',
        FanoosAnimalAvatar.bear => isArabic ? 'دبدوب' : 'Bear',
        FanoosAnimalAvatar.turtle => isArabic ? 'سلحفاة' : 'Turtle',
        FanoosAnimalAvatar.dolphin => isArabic ? 'دولفين' : 'Dolphin',
        FanoosAnimalAvatar.penguin => isArabic ? 'بطريق' : 'Penguin',
        FanoosAnimalAvatar.giraffe => isArabic ? 'زرافة' : 'Giraffe',
      };

  Color get bgColor => switch (this) {
        FanoosAnimalAvatar.fennec => FanoosColors.primaryLight,
        FanoosAnimalAvatar.lion => FanoosColors.accentLight,
        FanoosAnimalAvatar.bunny => FanoosColors.softErrorLight,
        FanoosAnimalAvatar.owl => FanoosColors.primaryLight,
        FanoosAnimalAvatar.cat => FanoosColors.arabicGarden.lighter,
        FanoosAnimalAvatar.panda => FanoosColors.secondaryLight,
        FanoosAnimalAvatar.koala => FanoosColors.englishAdventure.lighter,
        FanoosAnimalAvatar.bear => FanoosColors.accentLight,
        FanoosAnimalAvatar.turtle => FanoosColors.successLight,
        FanoosAnimalAvatar.dolphin => FanoosColors.englishAdventure.lighter,
        FanoosAnimalAvatar.penguin => FanoosColors.secondaryLight,
        FanoosAnimalAvatar.giraffe => FanoosColors.discoveryWorld.lighter,
      };
}

/// Renders one of the 12 flat-vector SVG animal avatars.
class AnimalAvatarView extends StatelessWidget {
  const AnimalAvatarView({
    super.key,
    required this.avatar,
    this.size = 64,
    this.selected = false,
  });

  final FanoosAnimalAvatar avatar;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.elasticOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: size,
        height: size,
        padding: EdgeInsets.all(selected ? 3 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: avatar.bgColor,
          border: selected
              ? Border.all(color: FanoosColors.primary, width: 3)
              : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: FanoosColors.primary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipOval(
          child: SvgPicture.string(
            _svgFor(avatar),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  static String _svgFor(FanoosAnimalAvatar avatar) {
    final bgHex =
        '#${avatar.bgColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    final inner = switch (avatar) {
      FanoosAnimalAvatar.fennec => '''
        <path d="M28 50 L14 14 L44 34 Z" fill="#F5C384"/>
        <path d="M27 44 L19 22 L39 35 Z" fill="#FF9E94"/>
        <path d="M72 50 L86 14 L56 34 Z" fill="#F5C384"/>
        <path d="M73 44 L81 22 L61 35 Z" fill="#FF9E94"/>
        <circle cx="50" cy="56" r="26" fill="#FCE0B6"/>
        <ellipse cx="50" cy="64" rx="18" ry="13" fill="#FFF7E8"/>
        <circle cx="40" cy="53" r="4.2" fill="#29304A"/>
        <circle cx="60" cy="53" r="4.2" fill="#29304A"/>
        <ellipse cx="50" cy="61" rx="3.5" ry="2.5" fill="#29304A"/>
        <path d="M44 67 Q50 72 56 67" stroke="#29304A" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      ''',
      FanoosAnimalAvatar.lion => '''
        <circle cx="50" cy="53" r="34" fill="#FF9E44"/>
        <circle cx="29" cy="33" r="9" fill="#FFB84D"/>
        <circle cx="71" cy="33" r="9" fill="#FFB84D"/>
        <circle cx="50" cy="55" r="24" fill="#FFD17A"/>
        <ellipse cx="50" cy="64" rx="14" ry="10" fill="#FFF3D6"/>
        <circle cx="41" cy="52" r="4" fill="#29304A"/>
        <circle cx="59" cy="52" r="4" fill="#29304A"/>
        <path d="M46 60 L54 60 L50 64 Z" fill="#29304A"/>
        <path d="M44 68 Q50 72 56 68" stroke="#29304A" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      ''',
      FanoosAnimalAvatar.bunny => '''
        <ellipse cx="38" cy="28" rx="9" ry="22" fill="#FFFFFF"/>
        <ellipse cx="38" cy="28" rx="5" ry="15" fill="#FFB5C2"/>
        <ellipse cx="62" cy="28" rx="9" ry="22" fill="#FFFFFF"/>
        <ellipse cx="62" cy="28" rx="5" ry="15" fill="#FFB5C2"/>
        <circle cx="50" cy="59" r="25" fill="#FFFFFF"/>
        <circle cx="36" cy="63" r="5" fill="#FF8FA3" fill-opacity="0.45"/>
        <circle cx="64" cy="63" r="5" fill="#FF8FA3" fill-opacity="0.45"/>
        <circle cx="41" cy="56" r="4" fill="#29304A"/>
        <circle cx="59" cy="56" r="4" fill="#29304A"/>
        <ellipse cx="50" cy="62" rx="3.5" ry="2.5" fill="#FF8FA3"/>
      ''',
      FanoosAnimalAvatar.owl => '''
        <path d="M26 30 L38 22 L42 36 Z" fill="#6658E8"/>
        <path d="M74 30 L62 22 L58 36 Z" fill="#6658E8"/>
        <circle cx="50" cy="56" r="28" fill="#7B6EF6"/>
        <circle cx="39" cy="52" r="11" fill="#FFFFFF"/>
        <circle cx="61" cy="52" r="11" fill="#FFFFFF"/>
        <circle cx="40" cy="52" r="5" fill="#29304A"/>
        <circle cx="60" cy="52" r="5" fill="#29304A"/>
        <path d="M46 58 L54 58 L50 65 Z" fill="#FFB84D"/>
      ''',
      FanoosAnimalAvatar.cat => '''
        <path d="M25 46 L26 20 L46 34 Z" fill="#FF8A65"/>
        <path d="M75 46 L74 20 L54 34 Z" fill="#FF8A65"/>
        <path d="M28 42 L29 26 L42 35 Z" fill="#FFD1C2"/>
        <path d="M72 42 L71 26 L58 35 Z" fill="#FFD1C2"/>
        <circle cx="50" cy="56" r="26" fill="#FFA485"/>
        <ellipse cx="50" cy="64" rx="16" ry="11" fill="#FFF2EC"/>
        <circle cx="40" cy="53" r="4" fill="#29304A"/>
        <circle cx="60" cy="53" r="4" fill="#29304A"/>
        <ellipse cx="50" cy="60" rx="3.5" ry="2.5" fill="#FF8FA3"/>
      ''',
      FanoosAnimalAvatar.panda => '''
        <circle cx="28" cy="34" r="11" fill="#29304A"/>
        <circle cx="72" cy="34" r="11" fill="#29304A"/>
        <circle cx="50" cy="56" r="27" fill="#FFFFFF"/>
        <ellipse cx="38" cy="53" rx="8" ry="10" transform="rotate(-15 38 53)" fill="#29304A"/>
        <ellipse cx="62" cy="53" rx="8" ry="10" transform="rotate(15 62 53)" fill="#29304A"/>
        <circle cx="39" cy="52" r="3" fill="#FFFFFF"/>
        <circle cx="61" cy="52" r="3" fill="#FFFFFF"/>
        <ellipse cx="50" cy="63" rx="4" ry="2.8" fill="#29304A"/>
      ''',
      FanoosAnimalAvatar.koala => '''
        <circle cx="24" cy="46" r="14" fill="#8D95B2"/>
        <circle cx="24" cy="46" r="8" fill="#E6E9F4"/>
        <circle cx="76" cy="46" r="14" fill="#8D95B2"/>
        <circle cx="76" cy="46" r="8" fill="#E6E9F4"/>
        <circle cx="50" cy="56" r="25" fill="#A5ACC7"/>
        <circle cx="40" cy="53" r="3.8" fill="#29304A"/>
        <circle cx="60" cy="53" r="3.8" fill="#29304A"/>
        <ellipse cx="50" cy="58" rx="5.5" ry="8" fill="#29304A"/>
      ''',
      FanoosAnimalAvatar.bear => '''
        <circle cx="29" cy="33" r="10" fill="#C98A5B"/>
        <circle cx="29" cy="33" r="5.5" fill="#F2CAA7"/>
        <circle cx="71" cy="33" r="10" fill="#C98A5B"/>
        <circle cx="71" cy="33" r="5.5" fill="#F2CAA7"/>
        <circle cx="50" cy="56" r="26" fill="#D99B6C"/>
        <ellipse cx="50" cy="63" rx="14" ry="11" fill="#FCE5CF"/>
        <circle cx="40" cy="52" r="3.8" fill="#29304A"/>
        <circle cx="60" cy="52" r="3.8" fill="#29304A"/>
        <ellipse cx="50" cy="59" rx="4" ry="2.8" fill="#29304A"/>
      ''',
      FanoosAnimalAvatar.turtle => '''
        <circle cx="50" cy="56" r="27" fill="#4CD08A"/>
        <circle cx="50" cy="56" r="19" fill="#38C9B5" fill-opacity="0.35"/>
        <circle cx="36" cy="62" r="5" fill="#FF8FA3" fill-opacity="0.35"/>
        <circle cx="64" cy="62" r="5" fill="#FF8FA3" fill-opacity="0.35"/>
        <circle cx="40" cy="51" r="4.2" fill="#29304A"/>
        <circle cx="60" cy="51" r="4.2" fill="#29304A"/>
        <circle cx="38.8" cy="49.5" r="1.5" fill="#FFFFFF"/>
        <circle cx="58.8" cy="49.5" r="1.5" fill="#FFFFFF"/>
        <path d="M43 62 Q50 68 57 62" stroke="#29304A" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      ''',
      FanoosAnimalAvatar.dolphin => '''
        <path d="M50 18 L57 34 L43 34 Z" fill="#2D7FD9"/>
        <circle cx="50" cy="56" r="26" fill="#4DA3FF"/>
        <ellipse cx="50" cy="65" rx="20" ry="12" fill="#EBF5FF"/>
        <circle cx="39" cy="52" r="4" fill="#29304A"/>
        <circle cx="61" cy="52" r="4" fill="#29304A"/>
        <path d="M43 63 Q50 68 57 63" stroke="#29304A" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      ''',
      FanoosAnimalAvatar.penguin => '''
        <circle cx="50" cy="55" r="27" fill="#29304A"/>
        <ellipse cx="42" cy="58" rx="13" ry="17" fill="#FFFFFF"/>
        <ellipse cx="58" cy="58" rx="13" ry="17" fill="#FFFFFF"/>
        <circle cx="41" cy="52" r="3.8" fill="#29304A"/>
        <circle cx="59" cy="52" r="3.8" fill="#29304A"/>
        <path d="M44 59 L56 59 L50 66 Z" fill="#FFB84D"/>
      ''',
      FanoosAnimalAvatar.giraffe => '''
        <ellipse cx="38" cy="25" rx="4" ry="10" fill="#D98F24"/>
        <circle cx="38" cy="17" r="5" fill="#D98F24"/>
        <ellipse cx="62" cy="25" rx="4" ry="10" fill="#D98F24"/>
        <circle cx="62" cy="17" r="5" fill="#D98F24"/>
        <circle cx="50" cy="56" r="25" fill="#FFD166"/>
        <circle cx="36" cy="44" r="5" fill="#D98F24" fill-opacity="0.45"/>
        <circle cx="63" cy="46" r="4" fill="#D98F24" fill-opacity="0.45"/>
        <ellipse cx="50" cy="65" rx="17" ry="11" fill="#FFF3D1"/>
        <circle cx="40" cy="52" r="3.8" fill="#29304A"/>
        <circle cx="60" cy="52" r="3.8" fill="#29304A"/>
        <circle cx="45" cy="63" r="1.8" fill="#29304A"/>
        <circle cx="55" cy="63" r="1.8" fill="#29304A"/>
      ''',
    };

    return '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <circle cx="50" cy="50" r="50" fill="$bgHex"/>
  $inner
</svg>
''';
  }
}

/// Interactive 12-animal avatar picker grid.
class FanoosAvatarPicker extends StatelessWidget {
  const FanoosAvatarPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.isArabic,
    this.crossAxisCount = 4,
  });

  final FanoosAnimalAvatar selected;
  final ValueChanged<FanoosAnimalAvatar> onSelected;
  final bool isArabic;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: FanoosAnimalAvatar.values.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final avatar = FanoosAnimalAvatar.values[index];
        final isSelected = avatar == selected;
        return InkWell(
          onTap: () => onSelected(avatar),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimalAvatarView(
                avatar: avatar,
                size: 56,
                selected: isSelected,
              ),
              const SizedBox(height: 4),
              Text(
                avatar.label(isArabic),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FanoosTypography.caption(
                  isArabic: isArabic,
                  size: 12,
                  color: isSelected
                      ? FanoosColors.primary
                      : FanoosColors.mutedText,
                  weight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

