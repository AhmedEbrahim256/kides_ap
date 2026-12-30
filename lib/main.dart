import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'app/app_state.dart';
import 'app/router.dart';
import 'design_system/fanoos_colors.dart';
import 'design_system/fanoos_radii.dart';
import 'design_system/fanoos_shadows.dart';
import 'design_system/fanoos_theme.dart';
import 'design_system/fanoos_typography.dart';

void main() {
  runApp(const FanoosApp());
}

/// Root widget for the Fanoos (فانوس) interactive mobile prototype.
class FanoosApp extends StatefulWidget {
  const FanoosApp({
    super.key,
    this.initialRoute = FanoosRoutes.splash,
  });

  final String initialRoute;

  @override
  State<FanoosApp> createState() => _FanoosAppState();
}

class _FanoosAppState extends State<FanoosApp> {
  final FanoosAppState _appState = FanoosAppState();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final ValueNotifier<String> _currentRouteNotifier;
  late final FanoosRouteObserver _routeObserver;

  @override
  void initState() {
    super.initState();
    _currentRouteNotifier = ValueNotifier<String>(widget.initialRoute);
    _routeObserver = FanoosRouteObserver(
      onRouteChanged: (name) {
        if (mounted && _currentRouteNotifier.value != name) {
          _currentRouteNotifier.value = name;
        }
      },
    );
  }

  @override
  void dispose() {
    _currentRouteNotifier.dispose();
    _appState.dispose();
    super.dispose();
  }

  void _navigateExternal(String path) {
    _navigatorKey.currentState?.pushReplacementNamed(path);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FanoosAppState>.value(
      value: _appState,
      child: Consumer<FanoosAppState>(
        builder: (context, state, _) {
          return MaterialApp(
            title: 'فانوس | Fanoos',
            debugShowCheckedModeBanner: false,
            navigatorKey: _navigatorKey,
            navigatorObservers: [_routeObserver],
            locale: state.locale,
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: FanoosTheme.build(isArabic: state.isArabic),
            initialRoute: widget.initialRoute,
            onGenerateRoute: FanoosRouter.onGenerateRoute,
            builder: (context, child) {
              return Directionality(
                textDirection: state.textDirection,
                child: FanoosMobileFrame(
                  outerOverlay: _PrototypeCompactTopBar(appState: state),
                  sideNavigator: _PrototypeSideNavigator(
                    appState: state,
                    currentRouteListenable: _currentRouteNotifier,
                    onSelectRoute: _navigateExternal,
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RouteEntry {
  const _RouteEntry(this.label, this.path);
  final String label;
  final String path;
}

const _groupedPrototypeRoutes = <String, List<_RouteEntry>>{
  'Onboarding': [
    _RouteEntry('Splash', FanoosRoutes.splash),
    _RouteEntry('Welcome', FanoosRoutes.welcome),
    _RouteEntry('Register', FanoosRoutes.register),
    _RouteEntry('Verify OTP', FanoosRoutes.verify),
    _RouteEntry('Child Setup', FanoosRoutes.childSetup),
    _RouteEntry('Level', FanoosRoutes.level),
    _RouteEntry('PIN Setup', FanoosRoutes.pinSetup),
  ],
  'Child': [
    _RouteEntry('Home', FanoosRoutes.childHome),
    _RouteEntry('Explore', FanoosRoutes.childExplore),
    _RouteEntry('World Map', '/child/world/math'),
    _RouteEntry('Lesson Hub', '/child/lesson/math-addition'),
    _RouteEntry('Watch Video', '/child/watch/math-addition'),
    _RouteEntry('Game', '/child/game/math-addition'),
    _RouteEntry('Review Quiz', '/child/game/math-addition?mode=review'),
    _RouteEntry('Result', '/child/result/math-addition'),
    _RouteEntry('My Learning', FanoosRoutes.childLearning),
    _RouteEntry('Rewards', FanoosRoutes.childRewards),
    _RouteEntry('Profile', FanoosRoutes.childProfile),
  ],
  'Parent': [
    _RouteEntry('Parent Gate', FanoosRoutes.parentGate),
    _RouteEntry('Overview', FanoosRoutes.parentOverview),
    _RouteEntry('Children', FanoosRoutes.parentChildren),
    _RouteEntry('Child Progress', '/parent/child/adam'),
    _RouteEntry('Curriculum', FanoosRoutes.parentCurriculum),
    _RouteEntry('AI Generate', FanoosRoutes.parentGenerate),
    _RouteEntry('Screen Time', FanoosRoutes.parentScreentime),
    _RouteEntry('Reports', FanoosRoutes.parentReports),
    _RouteEntry('Settings', FanoosRoutes.parentSettings),
    _RouteEntry('Subscription', FanoosRoutes.parentSubscription),
  ],
  'System': [
    _RouteEntry('Design System', FanoosRoutes.designSystem),
  ],
};

/// Compact switch bar above the 390x844 phone frame on medium viewports (460-780px).
class _PrototypeCompactTopBar extends StatelessWidget {
  const _PrototypeCompactTopBar({required this.appState});

  final FanoosAppState appState;

  @override
  Widget build(BuildContext context) {
    final modes = [
      (PrototypeAgeMode.auto, 'Auto'),
      (PrototypeAgeMode.toddler, 'Toddler 1-3'),
      (PrototypeAgeMode.preschool, 'Preschool 4-5'),
      (PrototypeAgeMode.primary, 'Primary 6-12'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.chipBorderRadius,
        border: Border.all(color: FanoosColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (mode, label) in modes)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                onTap: () => appState.setPrototypeAgeMode(mode),
                borderRadius: FanoosRadii.chipBorderRadius,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: appState.ageModeOverride == mode
                        ? FanoosColors.primary
                        : FanoosColors.surfaceAlt,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    label,
                    style: FanoosTypography.caption(
                      isArabic: false,
                      size: 11,
                      color: appState.ageModeOverride == mode
                          ? Colors.white
                          : FanoosColors.text,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 4),
          InkWell(
            onTap: appState.toggleLanguage,
            borderRadius: FanoosRadii.chipBorderRadius,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: FanoosColors.secondaryLight,
                borderRadius: FanoosRadii.chipBorderRadius,
              ),
              child: Text(
                appState.isArabic ? 'AR' : 'EN',
                style: FanoosTypography.caption(
                  isArabic: false,
                  size: 11,
                  color: FanoosColors.secondaryDark,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full Prototype Navigator panel placed OUTSIDE the 390x844 phone frame on desktop.
class _PrototypeSideNavigator extends StatelessWidget {
  const _PrototypeSideNavigator({
    required this.appState,
    required this.currentRouteListenable,
    required this.onSelectRoute,
  });

  final FanoosAppState appState;
  final ValueNotifier<String> currentRouteListenable;
  final ValueChanged<String> onSelectRoute;

  @override
  Widget build(BuildContext context) {
    final modes = [
      (PrototypeAgeMode.auto, 'Auto'),
      (PrototypeAgeMode.toddler, 'Toddler 1-3'),
      (PrototypeAgeMode.preschool, 'Preschool 4-5'),
      (PrototypeAgeMode.primary, 'Primary 6-12'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: FanoosRadii.cardBorderRadius,
        border: Border.all(color: FanoosColors.border),
        boxShadow: FanoosShadows.softCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header + Language switch
          Row(
            children: [
              Expanded(
                child: Text(
                  'Fanoos Navigator',
                  style: FanoosTypography.parentHeading(
                    isArabic: false,
                    size: 17,
                    color: FanoosColors.primary,
                  ),
                ),
              ),
              InkWell(
                onTap: appState.toggleLanguage,
                borderRadius: FanoosRadii.chipBorderRadius,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: FanoosColors.secondary,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    appState.isArabic ? 'AR (RTL)' : 'EN (LTR)',
                    style: FanoosTypography.caption(
                      isArabic: false,
                      size: 11,
                      color: Colors.white,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Age-Mode Switch
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: modes.map((m) {
              final active = appState.ageModeOverride == m.$1;
              return InkWell(
                onTap: () => appState.setPrototypeAgeMode(m.$1),
                borderRadius: FanoosRadii.chipBorderRadius,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: active ? FanoosColors.primary : FanoosColors.surfaceAlt,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    m.$2,
                    style: FanoosTypography.caption(
                      isArabic: false,
                      size: 11,
                      color: active ? Colors.white : FanoosColors.text,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Divider(height: 18),
          // Grouped List of all screens
          Expanded(
            child: ValueListenableBuilder<String>(
              valueListenable: currentRouteListenable,
              builder: (context, currentPath, _) {
                return ListView(
                  children: _groupedPrototypeRoutes.entries.map((group) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.key,
                            style: FanoosTypography.caption(
                              isArabic: false,
                              size: 12,
                              color: FanoosColors.mutedText,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: group.value.map((entry) {
                              final active = currentPath == entry.path;
                              return InkWell(
                                onTap: () => onSelectRoute(entry.path),
                                borderRadius: FanoosRadii.chipBorderRadius,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? FanoosColors.primary
                                        : FanoosColors.parentBackground,
                                    borderRadius: FanoosRadii.chipBorderRadius,
                                    border: Border.all(
                                      color: active
                                          ? FanoosColors.primary
                                          : FanoosColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    entry.label,
                                    style: FanoosTypography.caption(
                                      isArabic: false,
                                      size: 11,
                                      color: active
                                          ? Colors.white
                                          : FanoosColors.text,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
