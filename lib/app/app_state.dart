import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../ui/core/illustrations/animal_avatars.dart';

/// Curriculum lesson status in Parent Dashboard.
enum CurriculumLessonStatus {
  available,
  generated,
  pendingReview,
}

/// Subscription plan tiers.
enum FanoosSubscriptionPlan {
  free,
  monthly,
  yearly,
}

/// The 4 activity types inside `/child/lesson/:id`.
enum LessonActivityStep {
  watch,
  play,
  practice,
  review,
}

/// Age-mode preview override for prototype testing.
enum PrototypeAgeMode {
  auto,
  toddler, // 1-3 yrs
  preschool, // 4-5 yrs
  primary, // 6-12 yrs
}

/// Recorded result of a completed mini-game or review quiz.
@immutable
class GameSessionResult {
  const GameSessionResult({
    required this.lessonId,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.xpEarned,
    required this.stars,
    required this.isReviewMode,
    required this.learnedSkillsAr,
    required this.learnedSkillsEn,
    required this.needsPracticeAr,
    required this.needsPracticeEn,
  });

  final String lessonId;
  final int correctAnswers;
  final int totalQuestions;
  final int xpEarned;
  final int stars;
  final bool isReviewMode;
  final List<String> learnedSkillsAr;
  final List<String> learnedSkillsEn;
  final List<String> needsPracticeAr;
  final List<String> needsPracticeEn;
}

/// Learning preference tags available during child setup.
enum LearningPreference {
  cartoons,
  games,
  stories,
  songs,
  drawing,
}

extension LearningPreferenceInfo on LearningPreference {
  String label(bool isArabic) => switch (this) {
        LearningPreference.cartoons => isArabic ? 'كرتون' : 'Cartoons',
        LearningPreference.games => isArabic ? 'ألعاب' : 'Games',
        LearningPreference.stories => isArabic ? 'قصص' : 'Stories',
        LearningPreference.songs => isArabic ? 'أغاني' : 'Songs',
        LearningPreference.drawing => isArabic ? 'رسم وتلوين' : 'Drawing',
      };
}

/// Education stage / grade level options.
enum FanoosLevelStage {
  toddler,
  preschool,
  kindergarten,
  primary,
}

/// Immutable child profile model.
@immutable
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.age,
    required this.avatar,
    required this.stage,
    this.primaryGrade = 1,
    this.preferences = const {
      LearningPreference.cartoons,
      LearningPreference.games,
    },
    this.dailyTimeMinutes = 30,
    this.xp = 240,
    this.streakDays = 5,
  });

  final String id;
  final String nickname;
  final int age;
  final FanoosAnimalAvatar avatar;
  final FanoosLevelStage stage;
  final int primaryGrade; // 1..6 when stage == primary
  final Set<LearningPreference> preferences;
  final int dailyTimeMinutes;
  final int xp;
  final int streakDays;

  String gradeLabel(bool isArabic) {
    return switch (stage) {
      FanoosLevelStage.toddler =>
        isArabic ? 'خطواتي الأولى (١–٣ سنوات)' : 'Toddler (1-3 yrs)',
      FanoosLevelStage.preschool =>
        isArabic ? 'تمهيدي (٣–٥ سنوات)' : 'Preschool (3-5 yrs)',
      FanoosLevelStage.kindergarten =>
        isArabic ? 'كي جي (٥–٦ سنوات)' : 'Kindergarten (5-6 yrs)',
      FanoosLevelStage.primary => isArabic
          ? 'الصف ${_arabicOrdinal(primaryGrade)} الابتدائي'
          : 'Primary $primaryGrade',
    };
  }

  static String _arabicOrdinal(int grade) => switch (grade) {
        1 => 'الأول',
        2 => 'الثاني',
        3 => 'الثالث',
        4 => 'الرابع',
        5 => 'الخامس',
        _ => 'السادس',
      };

  ChildProfile copyWith({
    String? id,
    String? nickname,
    int? age,
    FanoosAnimalAvatar? avatar,
    FanoosLevelStage? stage,
    int? primaryGrade,
    Set<LearningPreference>? preferences,
    int? dailyTimeMinutes,
    int? xp,
    int? streakDays,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      stage: stage ?? this.stage,
      primaryGrade: primaryGrade ?? this.primaryGrade,
      preferences: preferences ?? this.preferences,
      dailyTimeMinutes: dailyTimeMinutes ?? this.dailyTimeMinutes,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
    );
  }
}

/// App-wide reactive state for Fanoos prototype.
class FanoosAppState extends ChangeNotifier {
  Locale _locale = const Locale('ar');

  // Parent account fields
  String _parentName = '';
  String _parentContact = '';
  String _parentPin = '1234';

  // Children list (seeded with 1 default profile for direct previewing)
  final List<ChildProfile> _children = [
    const ChildProfile(
      id: 'adam',
      nickname: 'آدم',
      age: 8,
      avatar: FanoosAnimalAvatar.fennec,
      stage: FanoosLevelStage.primary,
      primaryGrade: 3,
    ),
  ];
  int _activeChildIndex = 0;

  // Draft values while stepping through /child-setup -> /level
  String _draftNickname = '';
  int _draftAge = 7;
  FanoosAnimalAvatar _draftAvatar = FanoosAnimalAvatar.fennec;
  Set<LearningPreference> _draftPreferences = {
    LearningPreference.cartoons,
    LearningPreference.games,
  };
  int _draftDailyMinutes = 30;
  FanoosLevelStage _draftStage = FanoosLevelStage.primary;
  int _draftPrimaryGrade = 2;

  double _dailyScreenTimeMinutes = 45;
  bool _soundEffectsEnabled = true;
  bool _bedtimeReminderEnabled = true;

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String get parentName => _parentName;
  String get parentContact => _parentContact;
  String get parentPin => _parentPin;

  List<ChildProfile> get children => List.unmodifiable(_children);
  int get activeChildIndex => _activeChildIndex;
  ChildProfile get activeChild => _children[_activeChildIndex];

  // Convenience getters bound to active child
  FanoosAnimalAvatar get selectedAvatar => activeChild.avatar;
  String get childName => activeChild.nickname;
  String get selectedGrade => activeChild.gradeLabel(isArabic);
  int get xp => activeChild.xp;
  int get streakDays => activeChild.streakDays;
  int get levelNumber => (xp ~/ 80) + 1 > 4 ? (xp ~/ 80) + 1 : 4;

  PrototypeAgeMode _ageModeOverride = PrototypeAgeMode.auto;
  PrototypeAgeMode get ageModeOverride => _ageModeOverride;

  int get effectiveAge => switch (_ageModeOverride) {
        PrototypeAgeMode.auto => activeChild.age,
        PrototypeAgeMode.toddler => 2,
        PrototypeAgeMode.preschool => 4,
        PrototypeAgeMode.primary => 8,
      };

  bool get isToddlerMode => effectiveAge <= 3;
  bool get isPreschoolMode => effectiveAge > 3 && effectiveAge <= 5;
  bool get isPrimaryMode => effectiveAge >= 6;

  final Map<String, GameSessionResult> _gameResults = {};
  GameSessionResult? resultForLesson(String lessonId) => _gameResults[lessonId];

  String _continueLessonId = 'math-addition';
  String get continueLessonId => _continueLessonId;

  String _favoriteWorldId = 'math';
  String get favoriteWorldId => _favoriteWorldId;

  int _totalStars = 18;
  int get totalStars => _totalStars;

  final Set<String> _favoriteLessonIds = {
    'math-addition',
    'science-five-senses',
    'arabic-alef',
  };
  Set<String> get favoriteLessonIds => Set.unmodifiable(_favoriteLessonIds);
  bool isFavoriteLesson(String id) => _favoriteLessonIds.contains(id);

  final Set<String> _downloadedLessonIds = {
    'math-numbers-1-10',
    'arabic-alef',
    'english-animals',
  };
  Set<String> get downloadedLessonIds => Set.unmodifiable(_downloadedLessonIds);
  bool isDownloadedLesson(String id) => _downloadedLessonIds.contains(id);

  // Days studied this week (Sat=0 .. Fri=6)
  final Set<int> _studiedDays = {0, 1, 2, 4, 5};
  Set<int> get studiedDays => Set.unmodifiable(_studiedDays);

  final Set<String> _earnedBadgeIds = {
    'first-star',
    'math-explorer',
    'streak-5',
  };
  Set<String> get earnedBadgeIds => Set.unmodifiable(_earnedBadgeIds);

  final Set<String> _unlockedFennyItems = {'purple-scarf'};
  Set<String> get unlockedFennyItems => Set.unmodifiable(_unlockedFennyItems);

  // Parent Dashboard state
  String _prefillGenerateLessonId = 'math-addition';
  String get prefillGenerateLessonId => _prefillGenerateLessonId;

  final Map<String, CurriculumLessonStatus> _curriculumStatuses = {
    'math-numbers-1-10': CurriculumLessonStatus.available,
    'math-addition': CurriculumLessonStatus.generated,
    'math-shapes': CurriculumLessonStatus.pendingReview,
    'science-five-senses': CurriculumLessonStatus.generated,
    'arabic-alef': CurriculumLessonStatus.available,
    'arabic-baa': CurriculumLessonStatus.pendingReview,
  };

  CurriculumLessonStatus curriculumStatusFor(String lessonId) =>
      _curriculumStatuses[lessonId] ?? CurriculumLessonStatus.available;

  // Screen Time parent controls
  final List<double> _perDayLimits = [45, 45, 45, 45, 45, 60, 60];
  List<double> get perDayLimits => List.unmodifiable(_perDayLimits);

  final Set<int> _scheduledSessionDays = {0, 2, 4};
  Set<int> get scheduledSessionDays => Set.unmodifiable(_scheduledSessionDays);

  TimeOfDay _scheduledSessionTime = const TimeOfDay(hour: 16, minute: 30);
  TimeOfDay get scheduledSessionTime => _scheduledSessionTime;

  bool _quietHoursEnabled = true;
  bool get quietHoursEnabled => _quietHoursEnabled;

  bool _breakReminderEnabled = true;
  bool get breakReminderEnabled => _breakReminderEnabled;

  bool _lockAfterLimitEnabled = true;
  bool get lockAfterLimitEnabled => _lockAfterLimitEnabled;

  // Notifications & Subscription
  bool _weeklyReportNotif = true;
  bool get weeklyReportNotif => _weeklyReportNotif;

  bool _studyReminderNotif = true;
  bool get studyReminderNotif => _studyReminderNotif;

  bool _achievementNotif = true;
  bool get achievementNotif => _achievementNotif;

  FanoosSubscriptionPlan _subscriptionPlan = FanoosSubscriptionPlan.monthly;
  FanoosSubscriptionPlan get subscriptionPlan => _subscriptionPlan;

  // Per-lesson completed steps: lessonId -> set of completed LessonActivityStep
  final Map<String, Set<LessonActivityStep>> _completedLessonSteps = {
    'math-numbers-1-10': LessonActivityStep.values.toSet(),
    'math-addition': {LessonActivityStep.watch, LessonActivityStep.play},
    'science-five-senses': {LessonActivityStep.watch},
    'arabic-alef': LessonActivityStep.values.toSet(),
    'english-animals': LessonActivityStep.values.toSet(),
  };

  Set<LessonActivityStep> completedStepsFor(String lessonId) =>
      _completedLessonSteps[lessonId] ?? const {};

  bool isStepDone(String lessonId, LessonActivityStep step) =>
      completedStepsFor(lessonId).contains(step);

  double lessonProgress(String lessonId) {
    final steps = completedStepsFor(lessonId);
    if (steps.isNotEmpty) return steps.length / 4.0;
    return EgyptianCurriculumData.lessonById(lessonId).progressPercent;
  }

  LessonSeedStatus lessonStatus(FanoosLessonItem lesson) {
    final steps = completedStepsFor(lesson.id);
    if (steps.length == 4) return LessonSeedStatus.completed;
    return lesson.seedStatus;
  }

  double worldProgress(String worldId) {
    final lessons = EgyptianCurriculumData.lessonsForWorld(worldId);
    if (lessons.isEmpty) return 0;
    double sum = 0;
    for (final l in lessons) {
      sum += lessonProgress(l.id);
    }
    return (sum / lessons.length).clamp(0.0, 1.0);
  }

  int worldCompletedCount(String worldId) {
    final lessons = EgyptianCurriculumData.lessonsForWorld(worldId);
    return lessons
        .where((l) => lessonStatus(l) == LessonSeedStatus.completed)
        .length;
  }

  // Draft getters
  String get draftNickname => _draftNickname;
  int get draftAge => _draftAge;
  FanoosAnimalAvatar get draftAvatar => _draftAvatar;
  Set<LearningPreference> get draftPreferences =>
      Set.unmodifiable(_draftPreferences);
  int get draftDailyMinutes => _draftDailyMinutes;
  FanoosLevelStage get draftStage => _draftStage;
  int get draftPrimaryGrade => _draftPrimaryGrade;

  double get dailyScreenTimeMinutes => _dailyScreenTimeMinutes;
  bool get soundEffectsEnabled => _soundEffectsEnabled;
  bool get bedtimeReminderEnabled => _bedtimeReminderEnabled;

  void toggleLanguage() {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    if (_children.isNotEmpty) {
      final first = _children[0];
      if (!isArabic && first.nickname == 'آدم') {
        _children[0] = first.copyWith(nickname: 'Adam');
      } else if (isArabic && first.nickname == 'Adam') {
        _children[0] = first.copyWith(nickname: 'آدم');
      }
    }
    notifyListeners();
  }

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  void setParentRegistration({
    required String name,
    required String contact,
  }) {
    _parentName = name.trim();
    _parentContact = contact.trim();
    notifyListeners();
  }

  void setParentPin(String pin) {
    _parentPin = pin;
    notifyListeners();
  }

  void startChildDraft({bool reset = true}) {
    if (reset) {
      _draftNickname = '';
      _draftAge = 7;
      _draftAvatar = FanoosAnimalAvatar.fennec;
      _draftPreferences = {
        LearningPreference.cartoons,
        LearningPreference.games,
      };
      _draftDailyMinutes = 30;
      _applySuggestedLevelForAge(_draftAge);
    }
    notifyListeners();
  }

  void updateDraftBasics({String? nickname, int? age}) {
    if (nickname != null) _draftNickname = nickname;
    if (age != null) {
      _draftAge = age.clamp(1, 12);
      _applySuggestedLevelForAge(_draftAge);
    }
    notifyListeners();
  }

  void updateDraftAvatar(FanoosAnimalAvatar avatar) {
    _draftAvatar = avatar;
    notifyListeners();
  }

  void toggleDraftPreference(LearningPreference pref) {
    final next = Set<LearningPreference>.from(_draftPreferences);
    if (next.contains(pref)) {
      if (next.length > 1) next.remove(pref);
    } else {
      next.add(pref);
    }
    _draftPreferences = next;
    notifyListeners();
  }

  void updateDraftDailyMinutes(int minutes) {
    _draftDailyMinutes = minutes;
    notifyListeners();
  }

  void updateDraftLevel(FanoosLevelStage stage, {int? primaryGrade}) {
    _draftStage = stage;
    if (primaryGrade != null) {
      _draftPrimaryGrade = primaryGrade.clamp(1, 6);
    }
    notifyListeners();
  }

  /// Auto-suggests the Egyptian curriculum level based on child's age (1-12).
  static (FanoosLevelStage, int) suggestLevelForAge(int age) {
    if (age <= 2) return (FanoosLevelStage.toddler, 1);
    if (age <= 4) return (FanoosLevelStage.preschool, 1);
    if (age <= 6) return (FanoosLevelStage.kindergarten, 1);
    final grade = (age - 6).clamp(1, 6);
    return (FanoosLevelStage.primary, grade);
  }

  void _applySuggestedLevelForAge(int age) {
    final (stage, grade) = suggestLevelForAge(age);
    _draftStage = stage;
    _draftPrimaryGrade = grade;
  }

  /// Commits the draft into either the primary onboarding profile or a new child.
  ChildProfile commitDraftChild({required bool addAsNew}) {
    final fallbackName = isArabic ? 'بطل جديد' : 'New Hero';
    final name = _draftNickname.trim().isEmpty
        ? (addAsNew ? fallbackName : childName)
        : _draftNickname.trim();

    final profile = ChildProfile(
      id: addAsNew
          ? 'child-${DateTime.now().millisecondsSinceEpoch}'
          : _children[0].id,
      nickname: name,
      age: _draftAge,
      avatar: _draftAvatar,
      stage: _draftStage,
      primaryGrade: _draftPrimaryGrade,
      preferences: _draftPreferences,
      dailyTimeMinutes: _draftDailyMinutes,
      xp: addAsNew ? 0 : _children[0].xp,
      streakDays: addAsNew ? 1 : _children[0].streakDays,
    );

    if (addAsNew) {
      _children.add(profile);
      _activeChildIndex = _children.length - 1;
    } else {
      _children[0] = profile;
      _activeChildIndex = 0;
    }
    _dailyScreenTimeMinutes = _draftDailyMinutes.toDouble();
    notifyListeners();
    return profile;
  }

  void setActiveChild(int index) {
    if (index < 0 || index >= _children.length) return;
    _activeChildIndex = index;
    notifyListeners();
  }

  void selectAvatar(FanoosAnimalAvatar avatar) {
    _children[_activeChildIndex] = activeChild.copyWith(avatar: avatar);
    notifyListeners();
  }

  void setChildName(String name) {
    if (name.trim().isEmpty) return;
    _children[_activeChildIndex] =
        activeChild.copyWith(nickname: name.trim());
    notifyListeners();
  }

  void addXp(int amount) {
    _children[_activeChildIndex] =
        activeChild.copyWith(xp: activeChild.xp + amount);
    notifyListeners();
  }

  void setScreenTimeLimit(double minutes) {
    _dailyScreenTimeMinutes = minutes;
    notifyListeners();
  }

  void setSoundEffects(bool value) {
    _soundEffectsEnabled = value;
    notifyListeners();
  }

  void setBedtimeReminder(bool value) {
    _bedtimeReminderEnabled = value;
    notifyListeners();
  }

  void setContinueLesson(String lessonId) {
    _continueLessonId = lessonId;
    notifyListeners();
  }

  void completeLessonStep(String lessonId, LessonActivityStep step) {
    final current = Set<LessonActivityStep>.from(
      _completedLessonSteps[lessonId] ?? const {},
    );
    final isNew = current.add(step);
    _completedLessonSteps[lessonId] = current;
    _continueLessonId = lessonId;
    if (isNew) {
      addXp(15);
    } else {
      notifyListeners();
    }
  }

  void setPrototypeAgeMode(PrototypeAgeMode mode) {
    if (_ageModeOverride == mode) return;
    _ageModeOverride = mode;
    notifyListeners();
  }

  void recordGameResult(GameSessionResult result) {
    _gameResults[result.lessonId] = result;
    final step = result.isReviewMode
        ? LessonActivityStep.review
        : LessonActivityStep.play;
    final current = Set<LessonActivityStep>.from(
      _completedLessonSteps[result.lessonId] ?? const {},
    );
    current.add(step);
    _completedLessonSteps[result.lessonId] = current;
    _continueLessonId = result.lessonId;
    _totalStars += result.stars;
    addXp(result.xpEarned);
  }

  void toggleFavoriteLesson(String lessonId) {
    if (!_favoriteLessonIds.remove(lessonId)) {
      _favoriteLessonIds.add(lessonId);
    }
    notifyListeners();
  }

  void toggleDownloadedLesson(String lessonId) {
    if (!_downloadedLessonIds.remove(lessonId)) {
      _downloadedLessonIds.add(lessonId);
    }
    notifyListeners();
  }

  void setFavoriteWorld(String worldId) {
    _favoriteWorldId = worldId;
    notifyListeners();
  }

  bool unlockFennyItem(String itemId, int starCost) {
    if (_unlockedFennyItems.contains(itemId)) return true;
    if (_totalStars < starCost) return false;
    _totalStars -= starCost;
    _unlockedFennyItems.add(itemId);
    notifyListeners();
    return true;
  }

  void setGeneratePrefill(String lessonId) {
    _prefillGenerateLessonId = lessonId;
    notifyListeners();
  }

  void setCurriculumStatus(String lessonId, CurriculumLessonStatus status) {
    _curriculumStatuses[lessonId] = status;
    notifyListeners();
  }

  void updateChildProfile(
    String childId, {
    String? nickname,
    FanoosAnimalAvatar? avatar,
    int? age,
  }) {
    final idx = _children.indexWhere((c) => c.id == childId);
    if (idx < 0) return;
    _children[idx] = _children[idx].copyWith(
      nickname: nickname,
      avatar: avatar,
      age: age,
    );
    notifyListeners();
  }

  void setPerDayLimit(int dayIndex, double minutes) {
    if (dayIndex < 0 || dayIndex >= _perDayLimits.length) return;
    _perDayLimits[dayIndex] = minutes;
    notifyListeners();
  }

  void toggleScheduledDay(int dayIndex) {
    if (!_scheduledSessionDays.remove(dayIndex)) {
      _scheduledSessionDays.add(dayIndex);
    }
    notifyListeners();
  }

  void setScheduledTime(TimeOfDay time) {
    _scheduledSessionTime = time;
    notifyListeners();
  }

  void setQuietHours(bool value) {
    _quietHoursEnabled = value;
    notifyListeners();
  }

  void setBreakReminder(bool value) {
    _breakReminderEnabled = value;
    notifyListeners();
  }

  void setLockAfterLimit(bool value) {
    _lockAfterLimitEnabled = value;
    notifyListeners();
  }

  void setNotificationPrefs({
    bool? weeklyReport,
    bool? studyReminder,
    bool? achievement,
  }) {
    if (weeklyReport != null) _weeklyReportNotif = weeklyReport;
    if (studyReminder != null) _studyReminderNotif = studyReminder;
    if (achievement != null) _achievementNotif = achievement;
    notifyListeners();
  }

  void setSubscriptionPlan(FanoosSubscriptionPlan plan) {
    _subscriptionPlan = plan;
    notifyListeners();
  }
}
