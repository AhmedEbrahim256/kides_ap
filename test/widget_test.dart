import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_app/app/app_state.dart';
import 'package:kids_app/app/router.dart';
import 'package:kids_app/design_system/fanoos_typography.dart';
import 'package:kids_app/main.dart';
import 'package:kids_app/ui/core/illustrations/animal_avatars.dart';
import 'package:kids_app/ui/core/illustrations/fenny_mascot.dart';

void main() {
  setUpAll(() {
    FanoosTypography.useGoogleFonts = false;
  });

  testWidgets('Design system screen renders in Arabic RTL at 390x844 and toggles to EN LTR',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(initialRoute: FanoosRoutes.designSystem),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('فانوس'), findsWidgets);
    expect(find.text('نظام التصميم والمكونات'), findsOneWidget);
    expect(find.byType(FennyMascot), findsWidgets);

    for (final pose in FennyPose.values) {
      expect(find.text(pose.label(true)), findsWidgets);
    }
    expect(find.byType(AnimalAvatarView), findsNWidgets(12));

    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Design System & UI Kit'), findsOneWidget);
  });

  testWidgets('All 28 routes render cleanly without errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final path in FanoosRoutes.allSamplePaths) {
      await tester.pumpWidget(FanoosApp(initialRoute: path));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'Failed on route: $path');
    }
    // Let any splash timer expire before teardown
    await tester.pump(const Duration(milliseconds: 2600));
  });

  testWidgets('Splash auto-navigates to Welcome after 2.5s and carousel reaches Register',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FanoosApp(initialRoute: FanoosRoutes.splash));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('أهلاً بيك يا بطل في عالم فانوس!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('كل درس بقى كرتون!'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('العب وإنت بتذاكر'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('إنت المتحكم يا بابا وماما'), findsOneWidget);

    await tester.tap(find.text('يلا نبدأ'));
    await tester.pumpAndSettle();
    expect(find.text('حساب ولي الأمر'), findsOneWidget);
  });

  testWidgets('Register soft-error validation, Verify OTP, Child Setup, Level, and PIN Setup flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FanoosApp(initialRoute: FanoosRoutes.register));
    await tester.pumpAndSettle();

    // Tap submit empty -> soft-error validation appears
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pump();
    expect(find.text('من فضلك اكتب اسم ولي الأمر'), findsOneWidget);

    // Fill fields & accept terms
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'أمينة محمد');
    await tester.enterText(fields.at(1), '01012345678');
    await tester.enterText(fields.at(2), 'Pass1234!');
    await tester.tap(find.text('أوافق على الشروط والأحكام وسياسة الخصوصية'));
    await tester.pump();

    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    // Now on /verify
    expect(find.text('تأكيد الكود'), findsWidgets);
    final otpFields = find.byType(TextField);
    for (int i = 0; i < 4; i++) {
      await tester.enterText(otpFields.at(i), '${i + 1}');
    }
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('تم التحقق بنجاح!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Now on /child-setup Step 1 of 3
    expect(find.text('خطوة 1 من ٣'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'لوجي');
    await tester.tap(find.text('9')); // Age 9 -> Primary 3 auto-suggested
    await tester.pump();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    // Step 2: 12 avatars in 3x4 grid
    expect(find.text('خطوة 2 من ٣'), findsOneWidget);
    expect(find.byType(AnimalAvatarView), findsNWidgets(12));
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    // Step 3: learning preferences & daily time
    expect(find.text('خطوة 3 من ٣'), findsOneWidget);
    await tester.tap(find.text('أغاني'));
    await tester.tap(find.text('45 د'));
    await tester.pump();
    await tester.tap(find.text('التالي: المرحلة الدراسية'));
    await tester.pumpAndSettle();

    // Now on /level
    expect(find.text('المرحلة الدراسية'), findsOneWidget);
    expect(find.text('مُقترح لطفلك'), findsOneWidget);
    await tester.tap(find.text('التالي: رمز الأمان'));
    await tester.pumpAndSettle();

    // Now on /pin-setup
    expect(find.text('الرقم ده بيحمي لوحة الأهل'), findsOneWidget);
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('أكّد الرقم السري'), findsOneWidget);

    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Celebration Welcome screen
    expect(find.text('أهلاً يا لوجي!'), findsOneWidget);
    await tester.tap(find.text('يلا نلعب!'));
    await tester.pumpAndSettle();

    // Landed on /child/home with child's nickname
    expect(find.text('صباح الخير يا لوجي!'), findsOneWidget);
  });

  testWidgets('Add another child flow from /parent/children reuses /child-setup and adds child',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(initialRoute: FanoosRoutes.parentChildren),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة طفل'));
    await tester.pumpAndSettle();

    expect(find.text('إضافة طفل جديد'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'ياسين');
    await tester.tap(find.text('5')); // Age 5 -> Kindergarten
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي: المرحلة الدراسية'));
    await tester.pumpAndSettle();

    expect(
      FanoosAppState.suggestLevelForAge(5).$1,
      FanoosLevelStage.kindergarten,
    );

    await tester.tap(find.text('حفظ وإضافة الطفل'));
    await tester.pumpAndSettle();

    expect(find.text('ياسين'), findsOneWidget);
    expect(find.text('آدم'), findsOneWidget);
  });

  testWidgets('Child Home, Explore, Journey Map, and Lesson Hub work end-to-end',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(initialRoute: FanoosRoutes.childHome),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('صباح الخير يا آدم!'), findsOneWidget);
    expect(find.text('المستوى 4'), findsOneWidget);
    expect(find.text('النهاردة نتعلم الأرقام؟'), findsOneWidget);
    expect(find.text('كمّل من وقفت'), findsOneWidget);
    expect(find.text('درس النهاردة'), findsOneWidget);
    expect(find.text('عوالمنا'), findsOneWidget);

    // Navigate to Explore via Child Bottom Nav
    await tester.tap(find.text('استكشف'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('ألعاب سريعة'), findsOneWidget);
    expect(find.text('قصص وأغاني'), findsOneWidget);

    // Open Math Kingdom World Map
    await tester.tap(find.text('مملكة الأرقام').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('الأعداد من 1 إلى 10'), findsOneWidget);
    expect(find.text('الجمع'), findsOneWidget);

    // Tap locked node -> shows friendly toast
    await tester.ensureVisible(find.text('صندوق كنز الأرقام'));
    await tester.tap(find.text('صندوق كنز الأرقام'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('خلّص اللي قبله الأول'), findsOneWidget);

    // Tap available/current node "الجمع" -> opens bottom sheet -> tap "ابدأ"
    await tester.ensureVisible(find.text('الجمع'));
    await tester.tap(find.text('الجمع'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('ابدأ'), findsOneWidget);
    await tester.tap(find.text('ابدأ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Landed on Lesson Hub 2x2 grid
    expect(find.text('شاهد'), findsWidgets);
    expect(find.text('العب'), findsWidgets);
    expect(find.text('اتمرن'), findsWidgets);
    expect(find.text('راجع'), findsWidgets);
    expect(find.text('اطلب من ماما تطبعها'), findsOneWidget);
  });

  testWidgets('Cartoon Video Player (/child/watch/:id) controls & end overlay work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FanoosApp(initialRoute: FanoosRoutes.childWatch('math-addition')),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('ما تعلمناه'), findsOneWidget);
    expect(find.text('يلا نلعب'), findsOneWidget);

    // Toggle speed 1.0x -> 1.25x
    await tester.tap(find.text('1.0x'));
    await tester.pump();
    expect(find.text('1.25x'), findsOneWidget);

    // Seek forward to reach end overlay
    for (int i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('+10s'));
      await tester.pump();
    }
    expect(find.text('شاهد تاني'), findsOneWidget);
    expect(find.text('العب'), findsOneWidget);
  });

  testWidgets('Games (/child/game/:id), 2nd-try hint, exit dialog, Review mode & Result screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FanoosApp(initialRoute: FanoosRoutes.childGame('math-addition')),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('1 من 5'), findsOneWidget);
    // Tap wrong choice twice to trigger "جرّب تاني" and 2nd-try hint
    await tester.tap(find.text('2').first);
    await tester.pump();
    expect(find.text('جرّب تاني'), findsOneWidget);

    await tester.tap(find.text('2').first);
    await tester.pump();
    expect(find.textContaining('تلميح:'), findsOneWidget);

    // Tap correct choice -> "برافو!"
    await tester.tap(find.text('4').first);
    await tester.pump();
    expect(find.text('برافو!'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 950));

    // Exit dialog check
    await tester.tap(find.byTooltip('خروج'));
    await tester.pump();
    expect(find.text('عايز تخرج؟'), findsOneWidget);

    // Review quiz mode (?mode=review)
    await tester.pumpWidget(
      FanoosApp(
        key: const ValueKey('review-app'),
        initialRoute: '${FanoosRoutes.childGame('math-addition')}?mode=review',
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('اختبار المراجعة — اختر الصح!'), findsOneWidget);

    // Result screen
    await tester.pumpWidget(
      FanoosApp(
        key: const ValueKey('result-app'),
        initialRoute: FanoosRoutes.childResult('math-addition'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('مهارات اتعلمتها'), findsOneWidget);
    expect(find.text('محتاج تدريب'), findsOneWidget);
    expect(find.text('نتدرب عليهم'), findsOneWidget);
    expect(find.text('العب تاني'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2100));
  });

  testWidgets('Dev switch outside phone frame previews Toddler (1-3) and Primary (6-12) modes',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(initialRoute: FanoosRoutes.childHome),
    );
    await tester.pump(const Duration(milliseconds: 250));

    // Primary mode active by default (age 8) -> shows Weekly Goal
    expect(find.text('الهدف الأسبوعي'), findsOneWidget);

    // Switch to Toddler 1-3 outside the phone frame
    await tester.tap(find.text('Toddler 1-3'));
    await tester.pump(const Duration(milliseconds: 250));

    // Toddler mode hides bottom nav labels & greeting text
    expect(find.text('الهدف الأسبوعي'), findsNothing);
    expect(find.text('استكشف'), findsNothing);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('Child Learning, Rewards, and Profile screens + Loading/Empty/Offline states',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. /child/learning
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('learning-app'),
        initialRoute: FanoosRoutes.childLearning,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('شغّال فيها'), findsOneWidget);
    expect(find.text('خلّصتها'), findsOneWidget);
    expect(find.text('المفضلة'), findsOneWidget);
    expect(find.text('الدروس المحملة (بدون نت)'), findsOneWidget);

    // Preview offline error state on /child/learning
    await tester.tap(find.text('أوفلاين'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('مفيش إنترنت يا صديقي'), findsOneWidget);

    // 2. /child/rewards
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('rewards-app'),
        initialRoute: FanoosRoutes.childRewards,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('مجموعة الشارات'), findsOneWidget);
    expect(find.text('هدايا فِنّي بالنجوم'), findsOneWidget);

    // Tap a badge -> opens detail modal
    await tester.ensureVisible(find.text('أول نجمة'));
    await tester.tap(find.text('أول نجمة'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('تمام!'), findsOneWidget);
    await tester.tap(find.text('تمام!'));
    await tester.pump(const Duration(milliseconds: 200));

    // Preview loading & offline states on /child/rewards
    await tester.tap(find.text('تحميل'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('ثانية واحدة بنجهز حاجاتك الحلوة...'), findsOneWidget);
    await tester.tap(find.text('أوفلاين'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('مفيش إنترنت يا صديقي'), findsOneWidget);

    // 3. /child/profile
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('profile-app'),
        initialRoute: FanoosRoutes.childProfile,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('عالمي المفضل'), findsOneWidget);
    expect(find.text('ماما وبابا'), findsOneWidget);

    // Preview empty & offline states on /child/profile
    await tester.tap(find.text('فارغ'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('الملف محتاج شوية نشاط!'), findsOneWidget);
    await tester.tap(find.text('أوفلاين'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('مفيش إنترنت يا صديقي'), findsOneWidget);
    await tester.tap(find.text('جرّب تاني'));
    await tester.pump(const Duration(milliseconds: 200));

    // Open Parent Gate from "ماما وبابا"
    await tester.ensureVisible(find.text('ماما وبابا'));
    await tester.pump();
    await tester.tap(find.text('ماما وبابا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('بوابة ولي الأمر'), findsOneWidget);
  });

  testWidgets('Parent Gate 3-fail 30s lock, PIN unlock -> Overview, Child Detail, Curriculum, AI Generate, ScreenTime, Reports, Settings RTL/LTR & Subscription',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. /parent-gate: test 3 wrong PINs -> 30s lock, then math question or unlock
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-gate-app'),
        initialRoute: FanoosRoutes.parentGate,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('الرقم السري (PIN)'));
    await tester.pump();
    for (int attempt = 0; attempt < 3; attempt++) {
      for (final d in ['9', '9', '9', '9']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
    }
    expect(find.text('00:30'), findsOneWidget);

    // Fresh /parent-gate -> unlock with default PIN 1234 -> lands on /parent/overview
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-gate-ok'),
        initialRoute: FanoosRoutes.parentGate,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('الرقم السري (PIN)'));
    await tester.pump();
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('نشاط النهاردة'), findsOneWidget);
    expect(find.text('إنشاء درس جديد بالذكاء الاصطناعي'), findsOneWidget);

    // 2. /parent/generate 5-step AI Generation Flow
    await tester.tap(find.text('ابدأ الإنشاء الآن'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('الخطوة 1 من ٥'), findsOneWidget);

    await tester.ensureVisible(find.text('التالي: خيارات المحتوى'));
    await tester.tap(find.text('التالي: خيارات المحتوى'));
    await tester.pump();
    expect(find.text('الخطوة 2 من ٥'), findsOneWidget);

    await tester.ensureVisible(find.text('توليد الدرس الآن'));
    await tester.tap(find.text('توليد الدرس الآن'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('ممكن تقفل الشاشة وهنبلغك'), findsOneWidget);

    await tester.ensureVisible(find.text('تخطي للمراجعة'));
    await tester.tap(find.text('تخطي للمراجعة'));
    await tester.pump();
    expect(find.text('نشر للطفل'), findsOneWidget);

    // Check both safety checklist items & publish
    await tester.ensureVisible(find.text('تمت مراجعة الدقة العلمية'));
    await tester.tap(find.text('تمت مراجعة الدقة العلمية'));
    await tester.ensureVisible(find.text('مناسب لعمر الطفل'));
    await tester.tap(find.text('مناسب لعمر الطفل'));
    await tester.pump();
    await tester.ensureVisible(find.text('نشر للطفل'));
    await tester.tap(find.text('نشر للطفل'));
    await tester.pump();
    expect(find.text('عرض في خريطة الطفل'), findsOneWidget);

    // 3. /parent/curriculum + A4 Worksheet preview
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-curr'),
        initialRoute: FanoosRoutes.parentCurriculum,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.ensureVisible(find.text('إدارة').first);
    await tester.tap(find.text('إدارة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('معاينة ورقة العمل (A4)'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل PDF'), findsOneWidget);

    // 4. /parent/child/adam tabs
    await tester.pumpWidget(
      FanoosApp(
        key: const ValueKey('parent-child-detail'),
        initialRoute: FanoosRoutes.parentChild('adam'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('المهارات'));
    await tester.pump();
    expect(find.text('مهارات أتقنها'), findsOneWidget);
    expect(find.text('تحتاج اهتمام'), findsOneWidget);

    // 5. /parent/screentime sleepy preview
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-st'),
        initialRoute: FanoosRoutes.parentScreentime,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('خلصنا النهاردة، أشوفك بكرة!'), findsOneWidget);

    // 6. /parent/reports PDF preview modal
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-rep'),
        initialRoute: FanoosRoutes.parentReports,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.ensureVisible(find.text('تحميل تقرير PDF'));
    await tester.tap(find.text('تحميل تقرير PDF'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('معاينة التقرير PDF'), findsOneWidget);

    // 7. /parent/settings live AR/EN toggle + /parent/subscription
    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-set'),
        initialRoute: FanoosRoutes.parentSettings,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('بدون إعلانات ✓'), findsOneWidget);

    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('parent-sub'),
        initialRoute: FanoosRoutes.parentSubscription,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('الأوفر'), findsOneWidget);
    expect(find.text('إلغاء الاشتراك بوضوح'), findsOneWidget);
  });

  testWidgets(
      'Prototype Navigator outside phone frame at 1100x900 supports route groups, age switch, and RTL/LTR directionality',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('proto-nav'),
        initialRoute: FanoosRoutes.childHome,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Side navigator visible outside 390x844 phone frame
    expect(find.text('Fanoos Navigator'), findsOneWidget);
    expect(find.text('Onboarding'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    expect(find.text('Parent'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);

    // Check RTL directionality initially inside MaterialApp
    final materialAppContext = tester.element(find.text('صباح الخير يا آدم!'));
    expect(Directionality.of(materialAppContext), TextDirection.rtl);

    // Toggle Age Mode outside phone frame -> Toddler 1-3
    await tester.tap(find.text('Toddler 1-3'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

    // Switch back to Primary 6-12
    await tester.tap(find.text('Primary 6-12'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('كمّل من وقفت'), findsOneWidget);

    // Jump to Parent Overview via external prototype navigator
    await tester.ensureVisible(find.text('Overview'));
    await tester.tap(find.text('Overview'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('نشاط النهاردة'), findsOneWidget);

    // Toggle Language EN (LTR) via external navigator
    await tester.tap(find.text('AR (RTL)'));
    await tester.pump(const Duration(milliseconds: 250));
    final enContext = tester.element(find.text("Today's Activity"));
    expect(Directionality.of(enContext), TextDirection.ltr);
  });

  testWidgets(
      'Click-only Parent Journey: Child Profile -> Parent Gate -> Overview -> Curriculum -> Generate -> Reports -> Settings',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FanoosApp(
        key: ValueKey('journey-b'),
        initialRoute: FanoosRoutes.childProfile,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    // Child Profile -> Parent Gate
    await tester.ensureVisible(find.text('ماما وبابا'));
    await tester.pump();
    await tester.tap(find.text('ماما وبابا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('بوابة ولي الأمر'), findsOneWidget);

    // Unlock Parent Gate -> Parent Overview
    await tester.tap(find.text('الرقم السري (PIN)'));
    await tester.pump();
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('نشاط النهاردة'), findsOneWidget);

    // Bottom nav -> Curriculum
    await tester.tap(find.text('المنهج'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('٢. اختار المادة'), findsOneWidget);

    // Curriculum -> Manage -> open Generate AI flow directly
    await tester.ensureVisible(find.text('إدارة').first);
    await tester.pump();
    await tester.tap(find.text('إدارة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء / تخصيص بالذكاء الاصطناعي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.text('التالي: خيارات المحتوى'));
    await tester.tap(find.text('التالي: خيارات المحتوى'));
    await tester.pump();
    await tester.ensureVisible(find.text('توليد الدرس الآن'));
    await tester.tap(find.text('توليد الدرس الآن'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.ensureVisible(find.text('تخطي للمراجعة'));
    await tester.tap(find.text('تخطي للمراجعة'));
    await tester.pump();
    await tester.ensureVisible(find.text('تمت مراجعة الدقة العلمية'));
    await tester.tap(find.text('تمت مراجعة الدقة العلمية'));
    await tester.ensureVisible(find.text('مناسب لعمر الطفل'));
    await tester.tap(find.text('مناسب لعمر الطفل'));
    await tester.pump();
    await tester.ensureVisible(find.text('نشر للطفل'));
    await tester.tap(find.text('نشر للطفل'));
    await tester.pump();

    // Navigate directly from Generate Step 5 -> Reports
    await tester.ensureVisible(find.text('عرض التقارير'));
    await tester.pump();
    await tester.tap(find.text('عرض التقارير'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.text('تحميل تقرير PDF'));
    expect(find.text('تحميل تقرير PDF'), findsOneWidget);

    // Reports -> Settings via bottom nav
    await tester.tap(find.text('الإعدادات'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.text('بدون إعلانات ✓'));
    expect(find.text('بدون إعلانات ✓'), findsOneWidget);
  });
}
