import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/illustrations/fanoos_logo.dart';

/// Shared calm, cleaner professional shell for all Parent Dashboard routes.
/// Background #F7F7FB, white cards, primary purple accent, 14-16px typography.
class ParentShell extends StatelessWidget {
  const ParentShell({
    super.key,
    required this.routePath,
    required this.titleAr,
    required this.titleEn,
    required this.body,
    this.navIndex,
    this.backRoute,
    this.showChildModeSwitch = true,
  });

  final String routePath;
  final String titleAr;
  final String titleEn;
  final Widget body;
  final int? navIndex;
  final String? backRoute;
  final bool showChildModeSwitch;

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.parentOverview,
      1 => FanoosRoutes.parentChildren,
      2 => FanoosRoutes.parentCurriculum,
      3 => FanoosRoutes.parentReports,
      _ => FanoosRoutes.parentSettings,
    };
    if (target != routePath) {
      FanoosRouter.go(context, target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;

    return Scaffold(
      backgroundColor: FanoosColors.parentBackground,
      appBar: AppBar(
        backgroundColor: FanoosColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: backRoute != null
            ? IconButton(
                tooltip: isArabic ? 'رجوع' : 'Back',
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: FanoosColors.text,
                ),
                onPressed: () => FanoosRouter.go(context, backRoute!),
              )
            : const Padding(
                padding: EdgeInsetsDirectional.only(start: 12),
                child: Center(
                  child: FanoosLogo(size: 32, showWordmark: false),
                ),
              ),
        title: Text(
          isArabic ? titleAr : titleEn,
          style: FanoosTypography.parentHeading(
            isArabic: isArabic,
            size: 19,
          ),
        ),
        actions: [
          if (showChildModeSwitch)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: TextButton.icon(
                onPressed: () =>
                    FanoosRouter.go(context, FanoosRoutes.childHome),
                style: TextButton.styleFrom(
                  backgroundColor: FanoosColors.surfaceAlt,
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                ),
                icon: const Icon(
                  Icons.child_care_rounded,
                  size: 18,
                  color: FanoosColors.primary,
                ),
                label: Text(
                  isArabic ? 'وضع الطفل' : 'Child',
                  style: FanoosTypography.caption(
                    isArabic: isArabic,
                    size: 12,
                    color: FanoosColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: FanoosColors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: body,
            ),
          ),
          if (navIndex != null)
            FanoosParentBottomNav(
              currentIndex: navIndex!,
              isArabic: isArabic,
              onTap: (i) => _onNavTap(context, i),
            ),
        ],
      ),
    );
  }
}
