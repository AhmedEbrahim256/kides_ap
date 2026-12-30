import 'package:flutter/material.dart';
import 'fanoos_colors.dart';

/// Soft, colored shadows defined by the Fanoos design system.
abstract final class FanoosShadows {
  /// Primary card shadow: `0 12px 32px rgba(102, 88, 232, 0.15)`
  static final List<BoxShadow> card = [
    BoxShadow(
      color: FanoosColors.primary.withValues(alpha: 0.15),
      offset: const Offset(0, 12),
      blurRadius: 32,
      spreadRadius: 0,
    ),
  ];

  /// Subtle card shadow for parent/secondary surfaces.
  static final List<BoxShadow> softCard = [
    BoxShadow(
      color: FanoosColors.primary.withValues(alpha: 0.08),
      offset: const Offset(0, 8),
      blurRadius: 20,
      spreadRadius: 0,
    ),
  ];

  /// Colored floating shadow for bottom navigation bars and overlays.
  static final List<BoxShadow> navBar = [
    BoxShadow(
      color: FanoosColors.primary.withValues(alpha: 0.14),
      offset: const Offset(0, -4),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  /// Chunky 3D button bottom shadow (`0 8px 0 darker-tint`, or `0 4px 0` when pressed).
  static List<BoxShadow> chunky3D(Color darkerColor, {bool pressed = false}) {
    return [
      BoxShadow(
        color: darkerColor,
        offset: Offset(0, pressed ? 4 : 8),
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  /// Tinted world card shadow.
  static List<BoxShadow> worldCard(Color worldMain) {
    return [
      BoxShadow(
        color: worldMain.withValues(alpha: 0.22),
        offset: const Offset(0, 12),
        blurRadius: 28,
        spreadRadius: 0,
      ),
    ];
  }
}

