import 'package:flutter/material.dart';
import '../ui/features/child/views/child_explore_screen.dart';
import '../ui/features/child/views/child_game_screen.dart';
import '../ui/features/child/views/child_home_screen.dart';
import '../ui/features/child/views/child_learning_screen.dart';
import '../ui/features/child/views/child_lesson_screen.dart';
import '../ui/features/child/views/child_profile_screen.dart';
import '../ui/features/child/views/child_result_screen.dart';
import '../ui/features/child/views/child_rewards_screen.dart';
import '../ui/features/child/views/child_watch_screen.dart';
import '../ui/features/child/views/child_world_screen.dart';
import '../ui/features/design_system_page/design_system_screen.dart';
import '../ui/features/onboarding/views/child_setup_screen.dart';
import '../ui/features/onboarding/views/level_screen.dart';
import '../ui/features/onboarding/views/pin_setup_screen.dart';
import '../ui/features/onboarding/views/register_screen.dart';
import '../ui/features/onboarding/views/splash_screen.dart';
import '../ui/features/onboarding/views/verify_screen.dart';
import '../ui/features/onboarding/views/welcome_screen.dart';
import '../ui/features/parent/views/parent_child_detail_screen.dart';
import '../ui/features/parent/views/parent_children_screen.dart';
import '../ui/features/parent/views/parent_curriculum_screen.dart';
import '../ui/features/parent/views/parent_gate_screen.dart';
import '../ui/features/parent/views/parent_generate_screen.dart';
import '../ui/features/parent/views/parent_overview_screen.dart';
import '../ui/features/parent/views/parent_reports_screen.dart';
import '../ui/features/parent/views/parent_screentime_screen.dart';
import '../ui/features/parent/views/parent_settings_screen.dart';
import '../ui/features/parent/views/parent_subscription_screen.dart';

/// All named routes in the Fanoos prototype.
abstract final class FanoosRoutes {
  static const String designSystem = '/design-system';

  // Onboarding / Auth
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String register = '/register';
  static const String verify = '/verify';
  static const String childSetup = '/child-setup';
  static const String level = '/level';
  static const String pinSetup = '/pin-setup';

  // Child Experience
  static const String childHome = '/child/home';
  static const String childExplore = '/child/explore';
  static String childWorld(String id) => '/child/world/$id';
  static String childLesson(String id) => '/child/lesson/$id';
  static String childWatch(String id) => '/child/watch/$id';
  static String childGame(String id) => '/child/game/$id';
  static String childResult(String id) => '/child/result/$id';
  static const String childLearning = '/child/learning';
  static const String childRewards = '/child/rewards';
  static const String childProfile = '/child/profile';

  // Parent Experience
  static const String parentGate = '/parent-gate';
  static const String parentOverview = '/parent/overview';
  static const String parentChildren = '/parent/children';
  static String parentChild(String id) => '/parent/child/$id';
  static const String parentCurriculum = '/parent/curriculum';
  static const String parentGenerate = '/parent/generate';
  static const String parentScreentime = '/parent/screentime';
  static const String parentReports = '/parent/reports';
  static const String parentSettings = '/parent/settings';
  static const String parentSubscription = '/parent/subscription';

  /// Complete list of concrete route entries for the prototype explorer.
  static const List<String> allSamplePaths = [
    designSystem,
    splash,
    welcome,
    register,
    verify,
    childSetup,
    level,
    pinSetup,
    childHome,
    childExplore,
    '/child/world/math',
    '/child/lesson/math-addition',
    '/child/watch/math-addition',
    '/child/game/math-addition',
    '/child/result/math-addition',
    childLearning,
    childRewards,
    childProfile,
    parentGate,
    parentOverview,
    parentChildren,
    '/parent/child/adam',
    parentCurriculum,
    parentGenerate,
    parentScreentime,
    parentReports,
    parentSettings,
    parentSubscription,
  ];
}

/// Declarative URL-based router with path parameter (:id) and query parameter support.
abstract final class FanoosRouter {
  static void go(BuildContext context, String path) {
    Navigator.of(context).pushReplacementNamed(path);
  }

  static void push(BuildContext context, String path) {
    Navigator.of(context).pushNamed(path);
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final rawName = settings.name ?? FanoosRoutes.designSystem;
    final uri = Uri.tryParse(rawName) ?? Uri(path: FanoosRoutes.designSystem);
    final path = uri.path.isEmpty ? FanoosRoutes.designSystem : uri.path;
    final segments = uri.pathSegments;
    final addChildMode = uri.queryParameters['mode'] == 'add';
    final isReviewMode = uri.queryParameters['mode'] == 'review';

    final Widget screen = _resolveScreen(
      path,
      segments,
      addChildMode: addChildMode,
      isReviewMode: isReviewMode,
    );

    return PageRouteBuilder<void>(
      settings: RouteSettings(name: rawName),
      pageBuilder: (_, _, _) => screen,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );
        return FadeTransition(
          opacity: curved,
          child: child,
        );
      },
    );
  }

  static Widget _resolveScreen(
    String path,
    List<String> segments, {
    bool addChildMode = false,
    bool isReviewMode = false,
  }) {
    // Parameterized child routes: /child/<section>/:id
    if (segments.length == 3 && segments[0] == 'child') {
      final section = segments[1];
      final id = segments[2];
      switch (section) {
        case 'world':
          return ChildWorldScreen(worldId: id);
        case 'lesson':
          return ChildLessonScreen(lessonId: id);
        case 'watch':
          return ChildWatchScreen(lessonId: id);
        case 'game':
          return ChildGameScreen(lessonId: id, isReviewMode: isReviewMode);
        case 'result':
          return ChildResultScreen(lessonId: id);
      }
    }

    // Parameterized parent route: /parent/child/:id
    if (segments.length == 3 &&
        segments[0] == 'parent' &&
        segments[1] == 'child') {
      return ParentChildDetailScreen(childId: segments[2]);
    }

    return switch (path) {
      FanoosRoutes.designSystem => const DesignSystemScreen(),
      // Full Onboarding Flow
      FanoosRoutes.splash => const SplashScreen(),
      FanoosRoutes.welcome => const WelcomeScreen(),
      FanoosRoutes.register => const RegisterScreen(),
      FanoosRoutes.verify => const VerifyScreen(),
      FanoosRoutes.childSetup => ChildSetupScreen(addChildMode: addChildMode),
      FanoosRoutes.level => LevelScreen(addChildMode: addChildMode),
      FanoosRoutes.pinSetup => const PinSetupScreen(),
      // Child
      FanoosRoutes.childHome => const ChildHomeScreen(),
      FanoosRoutes.childExplore => const ChildExploreScreen(),
      FanoosRoutes.childLearning => const ChildLearningScreen(),
      FanoosRoutes.childRewards => const ChildRewardsScreen(),
      FanoosRoutes.childProfile => const ChildProfileScreen(),
      // Parent
      FanoosRoutes.parentGate => const ParentGateScreen(),
      FanoosRoutes.parentOverview => const ParentOverviewScreen(),
      FanoosRoutes.parentChildren => const ParentChildrenScreen(),
      FanoosRoutes.parentCurriculum => const ParentCurriculumScreen(),
      FanoosRoutes.parentGenerate => const ParentGenerateScreen(),
      FanoosRoutes.parentScreentime => const ParentScreentimeScreen(),
      FanoosRoutes.parentReports => const ParentReportsScreen(),
      FanoosRoutes.parentSettings => const ParentSettingsScreen(),
      FanoosRoutes.parentSubscription => const ParentSubscriptionScreen(),
      _ => const DesignSystemScreen(),
    };
  }
}

/// Per-app [NavigatorObserver] that reports the active route name safely
/// after the current frame finishes building.
class FanoosRouteObserver extends NavigatorObserver {
  FanoosRouteObserver({required this.onRouteChanged});

  final ValueChanged<String> onRouteChanged;

  void _sync(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && name.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onRouteChanged(name);
      });
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _sync(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute);
  }
}
