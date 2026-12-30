import '../design_system/fanoos_colors.dart';

/// Types of nodes on the vertical winding Learning Journey Map.
enum JourneyNodeType {
  lesson,
  miniGame,
  challenge,
  checkpoint,
}

/// Initial lock/completion state for sample lessons.
enum LessonSeedStatus {
  completed,
  current,
  available,
  locked,
}

/// One lesson/node inside a Fanoos curriculum world.
class FanoosLessonItem {
  const FanoosLessonItem({
    required this.id,
    required this.worldId,
    required this.chapterIndex,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.nodeType,
    required this.seedStatus,
    this.seedStars = 0,
    this.durationMinutes = 8,
    this.progressPercent = 0.0,
    this.isRecommended = false,
  });

  final String id;
  final String worldId;
  final int chapterIndex;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final JourneyNodeType nodeType;
  final LessonSeedStatus seedStatus;
  final int seedStars;
  final int durationMinutes;
  final double progressPercent;
  final bool isRecommended;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String subtitle(bool isArabic) => isArabic ? subtitleAr : subtitleEn;
  FanoosWorldPalette get world => FanoosColors.worldById(worldId);
}

/// Quick game template item for `/child/explore`.
class QuickGameItem {
  const QuickGameItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.worldId,
    required this.lessonId,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String worldId;
  final String lessonId;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

/// Stories & Songs item for `/child/explore`.
class StoryOrSongItem {
  const StoryOrSongItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.isSong,
    required this.worldId,
    required this.lessonId,
    required this.durationMinutes,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final bool isSong;
  final String worldId;
  final String lessonId;
  final int durationMinutes;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

/// Egyptian school curriculum sample dataset for Fanoos.
abstract final class EgyptianCurriculumData {
  static const Map<String, List<String>> chaptersAr = {
    'math': ['الفصل ١: الأعداد', 'الفصل ٢: الأشكال والقياس'],
    'science': ['الفصل ١: جسم الإنسان', 'الفصل ٢: الطبيعة'],
    'arabic': ['الفصل ١: الحروف', 'الفصل ٢: الكلمات'],
    'english': ['Unit 1: Around Me', 'Unit 2: My Day'],
    'discovery': ['المحور ١: من أكون', 'المحور ٢: مصر الجميلة'],
  };

  static const Map<String, List<String>> chaptersEn = {
    'math': ['Ch 1: Numbers', 'Ch 2: Shapes & Measure'],
    'science': ['Ch 1: Human Body', 'Ch 2: Nature'],
    'arabic': ['Ch 1: Letters', 'Ch 2: Words'],
    'english': ['Unit 1: Around Me', 'Unit 2: My Day'],
    'discovery': ['Theme 1: Who Am I', 'Theme 2: Egypt'],
  };

  static List<String> chaptersForWorld(String worldId, bool isArabic) {
    final map = isArabic ? chaptersAr : chaptersEn;
    return map[worldId] ?? (isArabic ? ['الفصل ١'] : ['Chapter 1']);
  }

  static const List<FanoosLessonItem> allLessons = [
    // ── MATH KINGDOM (مملكة الأرقام) ──
    FanoosLessonItem(
      id: 'math-numbers-1-10',
      worldId: 'math',
      chapterIndex: 0,
      titleAr: 'الأعداد من 1 إلى 10',
      titleEn: 'Numbers 1 to 10',
      subtitleAr: 'عد واكتب الأرقام مع الأسد الملك',
      subtitleEn: 'Count & trace with Lion King',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.completed,
      seedStars: 3,
      durationMinutes: 6,
      progressPercent: 1.0,
    ),
    FanoosLessonItem(
      id: 'math-addition',
      worldId: 'math',
      chapterIndex: 0,
      titleAr: 'الجمع',
      titleEn: 'Addition',
      subtitleAr: 'اجمع الأرقام بطريقة سريعة وسهلة',
      subtitleEn: 'Add numbers the fun way',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.current,
      seedStars: 2,
      durationMinutes: 8,
      progressPercent: 0.65,
      isRecommended: true,
    ),
    FanoosLessonItem(
      id: 'math-balloon-game',
      worldId: 'math',
      chapterIndex: 0,
      titleAr: 'لعبة البالونات',
      titleEn: 'Balloon Pop Math',
      subtitleAr: 'فرقع البالونة اللي عليها الناتج الصح',
      subtitleEn: 'Pop the balloon with the right sum',
      nodeType: JourneyNodeType.miniGame,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 5,
    ),
    FanoosLessonItem(
      id: 'math-shapes',
      worldId: 'math',
      chapterIndex: 0,
      titleAr: 'الأشكال',
      titleEn: 'Shapes',
      subtitleAr: 'المربع والمثلث والدائرة حولنا',
      subtitleEn: 'Squares, triangles & circles',
      nodeType: JourneyNodeType.challenge,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 7,
    ),
    FanoosLessonItem(
      id: 'math-checkpoint-1',
      worldId: 'math',
      chapterIndex: 0,
      titleAr: 'صندوق كنز الأرقام',
      titleEn: 'Numbers Treasure',
      subtitleAr: 'افتح صندوق المكافآت الكبير!',
      subtitleEn: 'Unlock the chapter chest!',
      nodeType: JourneyNodeType.checkpoint,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 5,
    ),
    FanoosLessonItem(
      id: 'math-subtraction',
      worldId: 'math',
      chapterIndex: 1,
      titleAr: 'الطرح البسيط',
      titleEn: 'Easy Subtraction',
      subtitleAr: 'اتعلّم الطرح بالقصص والألعاب',
      subtitleEn: 'Subtract with fun stories',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 8,
    ),
    FanoosLessonItem(
      id: 'math-clock',
      worldId: 'math',
      chapterIndex: 1,
      titleAr: 'قراءة الساعة',
      titleEn: 'Telling Time',
      subtitleAr: 'اعرف الوقت بالساعة الكاملة',
      subtitleEn: 'Read the clock by the hour',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 7,
    ),

    // ── SCIENCE PLANET (كوكب العلوم) ──
    FanoosLessonItem(
      id: 'science-five-senses',
      worldId: 'science',
      chapterIndex: 0,
      titleAr: 'الحواس الخمس',
      titleEn: 'The Five Senses',
      subtitleAr: 'نرى ونسمع ونتذوق ونشم ونلمس',
      subtitleEn: 'See, hear, taste, smell & touch',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.current,
      seedStars: 2,
      durationMinutes: 7,
      progressPercent: 0.45,
      isRecommended: true,
    ),
    FanoosLessonItem(
      id: 'science-senses-game',
      worldId: 'science',
      chapterIndex: 0,
      titleAr: 'مختبر الحواس',
      titleEn: 'Senses Lab Game',
      subtitleAr: 'وصل كل حاسة بالعضو بتاعها',
      subtitleEn: 'Match each sense to its organ',
      nodeType: JourneyNodeType.miniGame,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 5,
    ),
    FanoosLessonItem(
      id: 'science-plants',
      worldId: 'science',
      chapterIndex: 1,
      titleAr: 'النباتات من حولنا',
      titleEn: 'Plants Around Us',
      subtitleAr: 'إزاي النبات بيكبر بالماء والشمس',
      subtitleEn: 'How plants grow with water & sun',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 8,
    ),
    FanoosLessonItem(
      id: 'science-checkpoint',
      worldId: 'science',
      chapterIndex: 0,
      titleAr: 'كنز رائد الفضاء',
      titleEn: 'Astronaut Chest',
      subtitleAr: 'تحدي نهاية الفصل الأول',
      subtitleEn: 'Chapter 1 final challenge',
      nodeType: JourneyNodeType.checkpoint,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 6,
    ),

    // ── ARABIC GARDEN (حديقة العربي) ──
    FanoosLessonItem(
      id: 'arabic-alef',
      worldId: 'arabic',
      chapterIndex: 0,
      titleAr: 'حرف الألف',
      titleEn: 'Letter Alef (أ)',
      subtitleAr: 'أ أسد وأرنب — انطق واكتب الحرف',
      subtitleEn: 'Pronounce and trace Alef',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.completed,
      seedStars: 3,
      durationMinutes: 6,
      progressPercent: 1.0,
    ),
    FanoosLessonItem(
      id: 'arabic-baa',
      worldId: 'arabic',
      chapterIndex: 0,
      titleAr: 'حرف الباء',
      titleEn: 'Letter Baa (ب)',
      subtitleAr: 'ب بطة وبرتقال — العب مع الحرف',
      subtitleEn: 'Play and learn Letter Baa',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.current,
      durationMinutes: 6,
      progressPercent: 0.35,
    ),
    FanoosLessonItem(
      id: 'arabic-letters-game',
      worldId: 'arabic',
      chapterIndex: 0,
      titleAr: 'صائد الحروف',
      titleEn: 'Letter Catcher',
      subtitleAr: 'اجمع الحروف الصحيحة في السلة',
      subtitleEn: 'Catch the matching Arabic letters',
      nodeType: JourneyNodeType.miniGame,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 5,
    ),
    FanoosLessonItem(
      id: 'arabic-story-1',
      worldId: 'arabic',
      chapterIndex: 1,
      titleAr: 'كلمات بالحركات',
      titleEn: 'Short Vowels',
      subtitleAr: 'الفتحة والكسرة والضمة ببساطة',
      subtitleEn: 'Fatha, Kasra, and Damma',
      nodeType: JourneyNodeType.challenge,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 7,
    ),

    // ── ENGLISH ADVENTURE (مغامرة الإنجليزي) ──
    FanoosLessonItem(
      id: 'english-animals',
      worldId: 'english',
      chapterIndex: 0,
      titleAr: 'Animals',
      titleEn: 'Animals',
      subtitleAr: 'أسماء الحيوانات بالإنجليزي مع الببغاء',
      subtitleEn: 'Learn animal names with Pirate Parrot',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.completed,
      seedStars: 3,
      durationMinutes: 6,
      progressPercent: 1.0,
    ),
    FanoosLessonItem(
      id: 'english-colors',
      worldId: 'english',
      chapterIndex: 0,
      titleAr: 'Colors',
      titleEn: 'Colors',
      subtitleAr: 'الألوان الأساسية بالأغاني والألعاب',
      subtitleEn: 'Learn bright colors with songs',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.current,
      durationMinutes: 6,
      progressPercent: 0.5,
    ),
    FanoosLessonItem(
      id: 'english-pirate-game',
      worldId: 'english',
      chapterIndex: 0,
      titleAr: 'كنز الكلمات',
      titleEn: 'Word Treasure',
      subtitleAr: 'اختر الكلمة الإنجليزية الصحيحة',
      subtitleEn: 'Pick the matching English word',
      nodeType: JourneyNodeType.miniGame,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 5,
    ),

    // ── DISCOVERY WORLD (عالم الاكتشاف) ──
    FanoosLessonItem(
      id: 'discovery-nile',
      worldId: 'discovery',
      chapterIndex: 0,
      titleAr: 'نهر النيل الجميل',
      titleEn: 'The River Nile',
      subtitleAr: 'رحلة مع السلحفاة المستكشفة في مصر',
      subtitleEn: 'Journey on the Nile with Explorer Turtle',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.current,
      durationMinutes: 7,
      progressPercent: 0.4,
    ),
    FanoosLessonItem(
      id: 'discovery-pyramids',
      worldId: 'discovery',
      chapterIndex: 0,
      titleAr: 'أهرامات الجيزة',
      titleEn: 'Pyramids of Giza',
      subtitleAr: 'أسرار الأجداد الفراعنة للأطفال',
      subtitleEn: 'Discover ancient Egyptian wonders',
      nodeType: JourneyNodeType.challenge,
      seedStatus: LessonSeedStatus.available,
      durationMinutes: 8,
    ),
    FanoosLessonItem(
      id: 'discovery-seasons',
      worldId: 'discovery',
      chapterIndex: 1,
      titleAr: 'فصول السنة',
      titleEn: 'Four Seasons',
      subtitleAr: 'الصيف والشتاء والربيع والخريف',
      subtitleEn: 'Summer, winter, spring & fall',
      nodeType: JourneyNodeType.lesson,
      seedStatus: LessonSeedStatus.locked,
      durationMinutes: 6,
    ),
  ];

  static const List<QuickGameItem> quickGames = [
    QuickGameItem(
      id: 'game-balloons',
      titleAr: 'بالونات الأرقام',
      titleEn: 'Number Balloons',
      worldId: 'math',
      lessonId: 'math-balloon-game',
    ),
    QuickGameItem(
      id: 'game-memory',
      titleAr: 'تطابق البطاقات',
      titleEn: 'Memory Match',
      worldId: 'english',
      lessonId: 'english-animals',
    ),
    QuickGameItem(
      id: 'game-letters',
      titleAr: 'صائد الحروف',
      titleEn: 'Letter Catcher',
      worldId: 'arabic',
      lessonId: 'arabic-letters-game',
    ),
    QuickGameItem(
      id: 'game-colors',
      titleAr: 'سباق الألوان',
      titleEn: 'Color Dash',
      worldId: 'english',
      lessonId: 'english-colors',
    ),
    QuickGameItem(
      id: 'game-senses',
      titleAr: 'مختبر الحواس',
      titleEn: 'Senses Lab',
      worldId: 'science',
      lessonId: 'science-senses-game',
    ),
    QuickGameItem(
      id: 'game-shapes',
      titleAr: 'بازل الأشكال',
      titleEn: 'Shape Puzzle',
      worldId: 'math',
      lessonId: 'math-shapes',
    ),
    QuickGameItem(
      id: 'game-explorer',
      titleAr: 'خريطة النيل',
      titleEn: 'Nile Quest',
      worldId: 'discovery',
      lessonId: 'discovery-nile',
    ),
  ];

  static const List<StoryOrSongItem> storiesAndSongs = [
    StoryOrSongItem(
      id: 'song-numbers',
      titleAr: 'أغنية الأرقام ١–١٠',
      titleEn: 'Numbers 1-10 Song',
      isSong: true,
      worldId: 'math',
      lessonId: 'math-numbers-1-10',
      durationMinutes: 3,
    ),
    StoryOrSongItem(
      id: 'story-alef',
      titleAr: 'حكاية الأسد وحرف الألف',
      titleEn: 'Story of Letter Alef',
      isSong: false,
      worldId: 'arabic',
      lessonId: 'arabic-alef',
      durationMinutes: 5,
    ),
    StoryOrSongItem(
      id: 'song-colors',
      titleAr: 'أغنية الألوان بالإنجليزي',
      titleEn: 'Rainbow Colors Song',
      isSong: true,
      worldId: 'english',
      lessonId: 'english-colors',
      durationMinutes: 3,
    ),
    StoryOrSongItem(
      id: 'story-nile',
      titleAr: 'رحلة في نهر النيل',
      titleEn: 'Trip Along the Nile',
      isSong: false,
      worldId: 'discovery',
      lessonId: 'discovery-nile',
      durationMinutes: 6,
    ),
  ];

  static FanoosLessonItem lessonById(String id) {
    return allLessons.firstWhere(
      (l) => l.id == id,
      orElse: () => allLessons.first,
    );
  }

  static List<FanoosLessonItem> lessonsForWorld(String worldId,
      {int? chapterIndex}) {
    return allLessons.where((l) {
      if (l.worldId != worldId) return false;
      if (chapterIndex != null && l.chapterIndex != chapterIndex) return false;
      return true;
    }).toList();
  }
}

