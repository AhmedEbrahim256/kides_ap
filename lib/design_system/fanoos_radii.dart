import 'package:flutter/material.dart';

/// Exact border radius tokens for Fanoos.
abstract final class FanoosRadii {
  static const double card = 28.0;
  static const double childButton = 20.0;
  static const double parentButton = 12.0;
  static const double chip = 999.0;
  static const double input = 18.0;
  static const double parentInput = 12.0;

  static final BorderRadius cardBorderRadius = BorderRadius.circular(card);
  static final BorderRadius childButtonBorderRadius =
      BorderRadius.circular(childButton);
  static final BorderRadius parentButtonBorderRadius =
      BorderRadius.circular(parentButton);
  static final BorderRadius chipBorderRadius = BorderRadius.circular(chip);
  static final BorderRadius inputBorderRadius = BorderRadius.circular(input);
  static final BorderRadius parentInputBorderRadius =
      BorderRadius.circular(parentInput);
}

/// Touch target minimums and spacing tokens.
abstract final class FanoosSizes {
  static const double prototypeWidth = 390.0;
  static const double prototypeHeight = 844.0;

  static const double childMinTouch = 56.0;
  static const double parentMinTouch = 44.0;
  static const double childPrimaryButtonHeight = 64.0;
  static const double parentPrimaryButtonHeight = 48.0;
  static const double chunkyPressSink = 4.0;
  static const double chunkyRestElevation = 8.0;
}

