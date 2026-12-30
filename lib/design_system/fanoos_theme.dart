import 'package:flutter/material.dart';
import 'fanoos_colors.dart';
import 'fanoos_radii.dart';
import 'fanoos_typography.dart';

/// Builds the Material ThemeData aligned with Fanoos tokens.
abstract final class FanoosTheme {
  static ThemeData build({required bool isArabic}) {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: FanoosColors.background,
      colorScheme: const ColorScheme.light(
        primary: FanoosColors.primary,
        onPrimary: Colors.white,
        secondary: FanoosColors.secondary,
        onSecondary: Colors.white,
        tertiary: FanoosColors.accent,
        surface: FanoosColors.surface,
        onSurface: FanoosColors.text,
        error: FanoosColors.softError,
        onError: Colors.white,
      ),
      fontFamily: isArabic ? 'Cairo' : 'Nunito',
      textTheme: TextTheme(
        displaySmall: FanoosTypography.childHero(isArabic: isArabic),
        headlineMedium: FanoosTypography.childHeading(isArabic: isArabic),
        titleLarge: FanoosTypography.parentHeading(isArabic: isArabic),
        bodyLarge: FanoosTypography.childBody(isArabic: isArabic),
        bodyMedium: FanoosTypography.parentBody(isArabic: isArabic),
        labelLarge: FanoosTypography.childButton(isArabic: isArabic),
      ),
      dividerColor: FanoosColors.border,
      splashColor: FanoosColors.primary.withValues(alpha: 0.08),
      focusColor: FanoosColors.primary.withValues(alpha: 0.18),
      highlightColor: Colors.transparent,
    );
  }
}

/// Constrains desktop/tablet previews into a centered 390x844 mobile-first
/// prototype viewport while placing the Prototype Navigator OUTSIDE the frame.
class FanoosMobileFrame extends StatelessWidget {
  const FanoosMobileFrame({
    super.key,
    required this.child,
    this.outerOverlay,
    this.sideNavigator,
  });

  final Widget child;
  final Widget? outerOverlay;
  final Widget? sideNavigator;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideViewport = constraints.maxWidth > 460;
        if (!isWideViewport) {
          return child;
        }

        final showSidePanel =
            sideNavigator != null && constraints.maxWidth >= 780;

        final targetHeight =
            constraints.maxHeight < FanoosSizes.prototypeHeight + (showSidePanel ? 32 : 84)
                ? (constraints.maxHeight - (showSidePanel ? 24 : 76))
                    .clamp(520.0, FanoosSizes.prototypeHeight)
                : FanoosSizes.prototypeHeight;

        final phoneBox = Container(
          width: FanoosSizes.prototypeWidth,
          height: targetHeight,
          decoration: BoxDecoration(
            color: FanoosColors.background,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: FanoosColors.text.withValues(alpha: 0.14),
              width: 6,
            ),
            boxShadow: [
              BoxShadow(
                color: FanoosColors.primary.withValues(alpha: 0.18),
                blurRadius: 48,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: Size(FanoosSizes.prototypeWidth, targetHeight),
            ),
            child: child,
          ),
        );

        return ColoredBox(
          color: const Color(0xFFEEEAF8),
          child: Center(
            child: showSidePanel
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      phoneBox,
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 310,
                        height: targetHeight,
                        child: Material(
                          color: Colors.transparent,
                          child: sideNavigator!,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (outerOverlay != null) ...[
                        Material(
                          color: Colors.transparent,
                          child: outerOverlay!,
                        ),
                        const SizedBox(height: 10),
                      ],
                      phoneBox,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
