import 'package:flutter/material.dart';

/// Color palette for a learning world (base + darker + lighter tints).
@immutable
class FanoosWorldPalette {
  const FanoosWorldPalette({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.main,
    required this.darker,
    required this.lighter,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final Color main;
  final Color darker;
  final Color lighter;
}

/// Exact Fanoos design system color tokens.
abstract final class FanoosColors {
  // Core brand & semantic colors
  static const Color primary = Color(0xFF6658E8);
  static const Color primaryDark = Color(0xFF4B3EC4);
  static const Color primaryLight = Color(0xFFF1F0FF);

  static const Color secondary = Color(0xFF38C9B5);
  static const Color secondaryDark = Color(0xFF259F8F);
  static const Color secondaryLight = Color(0xFFE7FBF7);

  static const Color accent = Color(0xFFFFB84D);
  static const Color accentDark = Color(0xFFD98F24);
  static const Color accentLight = Color(0xFFFFF5E3);

  static const Color background = Color(0xFFFFF9F0);
  static const Color parentBackground = Color(0xFFF7F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1F0FF);

  static const Color text = Color(0xFF29304A);
  static const Color mutedText = Color(0xFF7A809C);

  static const Color success = Color(0xFF4CD08A);
  static const Color successDark = Color(0xFF34A86B);
  static const Color successLight = Color(0xFFEAFBF2);

  // Soft-error (never harsh red)
  static const Color softError = Color(0xFFFF8FA3);
  static const Color softErrorDark = Color(0xFFD96A7E);
  static const Color softErrorLight = Color(0xFFFFF0F3);

  // Neutral / borders derived from palette
  static const Color border = Color(0xFFE5E3F5);
  static const Color disabledBg = Color(0xFFE8E6F2);
  static const Color disabledDark = Color(0xFFCFCBE0);

  // Mascot & illustration tones (flat vector, cream/sand fennec palette)
  static const Color fennyCream = Color(0xFFFFF3DF);
  static const Color fennySand = Color(0xFFFAD8A8);
  static const Color fennyEarInner = Color(0xFFFFC1B6);

  // 5 Curriculum Worlds
  static const FanoosWorldPalette mathKingdom = FanoosWorldPalette(
    id: 'math',
    nameAr: 'مملكة الأرقام',
    nameEn: 'Math Kingdom',
    main: Color(0xFF6658E8),
    darker: Color(0xFF4B3EC4),
    lighter: Color(0xFFF1F0FF),
  );

  static const FanoosWorldPalette sciencePlanet = FanoosWorldPalette(
    id: 'science',
    nameAr: 'كوكب العلوم',
    nameEn: 'Science Planet',
    main: Color(0xFF38C9B5),
    darker: Color(0xFF259F8F),
    lighter: Color(0xFFE7FBF7),
  );

  static const FanoosWorldPalette arabicGarden = FanoosWorldPalette(
    id: 'arabic',
    nameAr: 'حديقة العربي',
    nameEn: 'Arabic Garden',
    main: Color(0xFFFF8A65),
    darker: Color(0xFFDB6540),
    lighter: Color(0xFFFFF0EA),
  );

  static const FanoosWorldPalette englishAdventure = FanoosWorldPalette(
    id: 'english',
    nameAr: 'مغامرة الإنجليزي',
    nameEn: 'English Adventure',
    main: Color(0xFF4DA3FF),
    darker: Color(0xFF2D7FD9),
    lighter: Color(0xFFEBF5FF),
  );

  static const FanoosWorldPalette discoveryWorld = FanoosWorldPalette(
    id: 'discovery',
    nameAr: 'عالم الاكتشاف',
    nameEn: 'Discovery World',
    main: Color(0xFFFFB84D),
    darker: Color(0xFFD98F24),
    lighter: Color(0xFFFFF5E3),
  );

  static const List<FanoosWorldPalette> worlds = [
    mathKingdom,
    sciencePlanet,
    arabicGarden,
    englishAdventure,
    discoveryWorld,
  ];

  static FanoosWorldPalette worldById(String id) {
    return worlds.firstWhere(
      (w) => w.id == id,
      orElse: () => mathKingdom,
    );
  }

  /// Derives a darker tint for 3D chunky button depth from any world/brand color.
  static Color darkerTint(Color color) {
    return Color.lerp(color, text, 0.22)!;
  }

  /// Derives a soft pastel tint for surfaces and pills.
  static Color lighterTint(Color color) {
    return Color.lerp(color, surface, 0.86)!;
  }
}

