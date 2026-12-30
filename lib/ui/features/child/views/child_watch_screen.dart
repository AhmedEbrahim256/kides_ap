import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../../app/app_state.dart';
import '../../../../app/router.dart';
import '../../../../data/curriculum_data.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_cards.dart';
import '../../../core/components/fanoos_indicators.dart';
import '../../../core/components/fanoos_nav_bars.dart';
import '../../../core/illustrations/fenny_mascot.dart';
import '../../../core/illustrations/scenic_background.dart';

/// `/child/watch/:id` — Cartoon Video Player with animated SVG Fenny + whiteboard,
/// 10s skip, chapter dots, speed control, Arabic subtitles, fullscreen,
/// 3 key points ("ما تعلمناه"), and end-of-video overlay.
class ChildWatchScreen extends StatefulWidget {
  const ChildWatchScreen({
    super.key,
    required this.lessonId,
  });

  final String lessonId;

  @override
  State<ChildWatchScreen> createState() => _ChildWatchScreenState();
}

class _ChildWatchScreenState extends State<ChildWatchScreen>
    with SingleTickerProviderStateMixin {
  static const int _durationSeconds = 40;
  static const List<double> _speeds = [0.75, 1.0, 1.25];

  Timer? _playbackTimer;
  late final AnimationController _sceneAnimController;

  double _positionSeconds = 4;
  bool _isPlaying = true;
  int _speedIndex = 1; // 1.0x
  bool _subtitlesOn = true;
  bool _isFullscreen = false;
  bool _videoEnded = false;

  @override
  void initState() {
    super.initState();
    _sceneAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _startTicker();
  }

  void _startTicker() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted || !_isPlaying || _videoEnded) return;
      final speed = _speeds[_speedIndex];
      final next = _positionSeconds + 0.5 * speed;
      if (next >= _durationSeconds) {
        setState(() {
          _positionSeconds = _durationSeconds.toDouble();
          _isPlaying = false;
          _videoEnded = true;
        });
        context
            .read<FanoosAppState>()
            .completeLessonStep(widget.lessonId, LessonActivityStep.watch);
      } else {
        setState(() => _positionSeconds = next);
      }
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _sceneAnimController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_videoEnded) {
      _replay();
      return;
    }
    setState(() => _isPlaying = !_isPlaying);
  }

  void _seekBy(int deltaSeconds) {
    final next = (_positionSeconds + deltaSeconds).clamp(0.0, _durationSeconds.toDouble());
    setState(() {
      _positionSeconds = next;
      if (next >= _durationSeconds) {
        _isPlaying = false;
        _videoEnded = true;
        context
            .read<FanoosAppState>()
            .completeLessonStep(widget.lessonId, LessonActivityStep.watch);
      } else {
        _videoEnded = false;
      }
    });
  }

  void _jumpToChapter(double fraction) {
    setState(() {
      _positionSeconds = (_durationSeconds * fraction).clamp(0.0, _durationSeconds - 1.0);
      _videoEnded = false;
      _isPlaying = true;
    });
  }

  void _cycleSpeed() {
    setState(() {
      _speedIndex = (_speedIndex + 1) % _speeds.length;
    });
  }

  void _replay() {
    setState(() {
      _positionSeconds = 0;
      _videoEnded = false;
      _isPlaying = true;
    });
  }

  String _currentSubtitle(FanoosLessonItem lesson, bool isArabic) {
    final progress = _positionSeconds / _durationSeconds;
    if (!isArabic) {
      if (progress < 0.33) {
        return 'Fenny: Welcome! Today we explore ${lesson.titleEn}!';
      }
      if (progress < 0.66) {
        return 'Fenny: Look at the board — notice how easy the pattern is!';
      }
      return 'Fenny: Awesome! Now let us play a fun game together!';
    }
    if (progress < 0.33) {
      return 'فِنّي: أهلاً يا بطل! النهارده هنتعلم ${lesson.titleAr} سوا!';
    }
    if (progress < 0.66) {
      return 'فِنّي: ركّز معايا على السبورة وشوف الفكرة سهلة إزاي!';
    }
    return 'فِنّي: شطور! كده جاهز تلعب اللعبة وتجمع النجوم!';
  }

  String _formatTime(double seconds) {
    final s = seconds.round();
    final mins = (s ~/ 60).toString().padLeft(2, '0');
    final secs = (s % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _onNavTap(BuildContext context, int index) {
    final target = switch (index) {
      0 => FanoosRoutes.childHome,
      1 => FanoosRoutes.childExplore,
      2 => FanoosRoutes.childLearning,
      3 => FanoosRoutes.childRewards,
      _ => FanoosRoutes.childProfile,
    };
    FanoosRouter.go(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<FanoosAppState>();
    final isArabic = appState.isArabic;
    final lesson = EgyptianCurriculumData.lessonById(widget.lessonId);
    final world = lesson.world;

    final keyPoints = _keyPointsForLesson(lesson, isArabic);

    if (_isFullscreen) {
      return Scaffold(
        backgroundColor: FanoosColors.text,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _buildPlayerBox(lesson, isArabic, fullscreen: true),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: FanoosScenicBackground(
        accentColor: world.main,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    FanoosIconButton(
                      icon: Icons.arrow_back_rounded,
                      backgroundColor: FanoosColors.surface,
                      iconColor: world.darker,
                      onPressed: () => FanoosRouter.go(
                        context,
                        FanoosRoutes.childLesson(lesson.id),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isArabic ? 'شاهد الكرتون' : 'Watch Cartoon',
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                    ),
                    FanoosXpChip(xp: appState.xp, compact: true),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 16:9 Cartoon Video Player
                      _buildPlayerBox(lesson, isArabic, fullscreen: false),
                      const SizedBox(height: 16),

                      // Lesson Title + World badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: world.lighter,
                              borderRadius: FanoosRadii.chipBorderRadius,
                            ),
                            child: Text(
                              isArabic ? world.nameAr : world.nameEn,
                              style: FanoosTypography.caption(
                                isArabic: isArabic,
                                size: 13,
                                color: world.darker,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isArabic
                                ? '${lesson.durationMinutes} دقائق'
                                : '${lesson.durationMinutes} min',
                            style: FanoosTypography.numeric(
                              fontSize: 13,
                              color: FanoosColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lesson.title(isArabic),
                        style: FanoosTypography.childHeading(
                          isArabic: isArabic,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // "ما تعلمناه" 3 key points
                      FanoosCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_rounded,
                                  color: FanoosColors.accentDark,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isArabic ? 'ما تعلمناه' : 'What We Learned',
                                  style: FanoosTypography.childHeading(
                                    isArabic: isArabic,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (int i = 0; i < keyPoints.length; i++) ...[
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: world.lighter,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      keyPoints[i].$1,
                                      color: world.main,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      keyPoints[i].$2,
                                      style: FanoosTypography.childBody(
                                        isArabic: isArabic,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (i < keyPoints.length - 1)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Big "يلا نلعب" button -> /child/game/:id
                      FanoosButton(
                        label: isArabic ? 'يلا نلعب' : "Let's Play!",
                        icon: Icons.sports_esports_rounded,
                        isArabic: isArabic,
                        color: FanoosColors.secondary,
                        onPressed: () {
                          appState.completeLessonStep(
                            lesson.id,
                            LessonActivityStep.watch,
                          );
                          FanoosRouter.go(
                            context,
                            FanoosRoutes.childGame(lesson.id),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              FanoosChildBottomNav(
                currentIndex: 2,
                isArabic: isArabic,
                onTap: (i) => _onNavTap(context, i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerBox(
    FanoosLessonItem lesson,
    bool isArabic, {
    required bool fullscreen,
  }) {
    final progress = (_positionSeconds / _durationSeconds).clamp(0.0, 1.0);
    final chapterFractions = [0.15, 0.5, 0.85];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1F2440),
        borderRadius: FanoosRadii.cardBorderRadius,
        boxShadow: FanoosShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                // Animated Fenny + Whiteboard SVG Stage
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _sceneAnimController,
                    builder: (context, _) {
                      final bob =
                          _isPlaying ? _sceneAnimController.value * 4.0 : 0.0;
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: SvgPicture.string(
                              _whiteboardStageSvg(lesson.worldId),
                              fit: BoxFit.cover,
                            ),
                          ),
                          PositionedDirectional(
                            start: 14,
                            bottom: 6 + bob,
                            child: FennyMascot(
                              pose: _isPlaying
                                  ? FennyPose.happy
                                  : FennyPose.thinking,
                              size: fullscreen ? 130 : 104,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Arabic Subtitles rounded caption bar
                if (_subtitlesOn && !_videoEnded)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: FanoosColors.text.withValues(alpha: 0.84),
                          borderRadius: FanoosRadii.chipBorderRadius,
                        ),
                        child: Text(
                          _currentSubtitle(lesson, isArabic),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FanoosTypography.parentBody(
                            isArabic: isArabic,
                            size: 14,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Center Play/Pause pill when paused
                if (!_isPlaying && !_videoEnded)
                  Center(
                    child: GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: FanoosColors.primary.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                          boxShadow: FanoosShadows.chunky3D(
                            FanoosColors.primaryDark,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),

                // Video Ended Overlay: Fenny cheering + "شاهد تاني" & "العب"
                if (_videoEnded)
                  Positioned.fill(
                    child: Container(
                      color: FanoosColors.text.withValues(alpha: 0.88),
                      padding: const EdgeInsets.all(14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const FennyMascot(
                              pose: FennyPose.cheering,
                              size: 86,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isArabic ? 'برافو عليك! خلّصت الفيديو!' : 'Awesome! Video Complete!',
                              style: FanoosTypography.parentHeading(
                                isArabic: isArabic,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FanoosButton(
                                  label: isArabic ? 'شاهد تاني' : 'Watch Again',
                                  icon: Icons.replay_rounded,
                                  variant: FanoosButtonVariant.ghost,
                                  isChildMode: false,
                                  fullWidth: false,
                                  color: Colors.white,
                                  isArabic: isArabic,
                                  onPressed: _replay,
                                ),
                                const SizedBox(width: 10),
                                FanoosButton(
                                  label: isArabic ? 'العب' : 'Play',
                                  icon: Icons.sports_esports_rounded,
                                  isChildMode: false,
                                  fullWidth: false,
                                  color: FanoosColors.secondary,
                                  isArabic: isArabic,
                                  onPressed: () => FanoosRouter.go(
                                    context,
                                    FanoosRoutes.childGame(lesson.id),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Progress bar with chapter dots + player controls
          Container(
            color: FanoosColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              children: [
                // Chapter dots progress track
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SizedBox(
                      height: 22,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FanoosLinearProgress(
                            progress: progress,
                            height: 8,
                            fillColor: FanoosColors.primary,
                            trackColor: FanoosColors.surfaceAlt,
                          ),
                          for (final f in chapterFractions)
                            PositionedDirectional(
                              start: (constraints.maxWidth * f) - 7,
                              child: GestureDetector(
                                onTap: () => _jumpToChapter(f),
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: progress >= f
                                        ? FanoosColors.accent
                                        : FanoosColors.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: FanoosColors.primary,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _formatTime(_positionSeconds),
                        style: FanoosTypography.numeric(
                          fontSize: 12,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _formatTime(_durationSeconds.toDouble()),
                        style: FanoosTypography.numeric(
                          fontSize: 12,
                          color: FanoosColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Speed toggle
                    InkWell(
                      onTap: _cycleSpeed,
                      borderRadius: FanoosRadii.chipBorderRadius,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: FanoosColors.surfaceAlt,
                          borderRadius: FanoosRadii.chipBorderRadius,
                        ),
                        child: Text(
                          '${_speeds[_speedIndex]}x',
                          style: FanoosTypography.numeric(
                            fontSize: 12,
                            color: FanoosColors.primary,
                          ),
                        ),
                      ),
                    ),
                    // Playback group: -10s / Play / +10s
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PlayerMiniBtn(
                          icon: Icons.replay_10_rounded,
                          tooltip: '-10s',
                          onTap: () => _seekBy(-10),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: _togglePlay,
                          borderRadius: FanoosRadii.chipBorderRadius,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: FanoosColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _PlayerMiniBtn(
                          icon: Icons.forward_10_rounded,
                          tooltip: '+10s',
                          onTap: () => _seekBy(10),
                        ),
                      ],
                    ),
                    // Subtitles + Fullscreen
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PlayerMiniBtn(
                          icon: _subtitlesOn
                              ? Icons.closed_caption_rounded
                              : Icons.closed_caption_off_rounded,
                          active: _subtitlesOn,
                          tooltip: 'CC',
                          onTap: () =>
                              setState(() => _subtitlesOn = !_subtitlesOn),
                        ),
                        _PlayerMiniBtn(
                          icon: fullscreen
                              ? Icons.fullscreen_exit_rounded
                              : Icons.fullscreen_rounded,
                          tooltip: 'Fullscreen',
                          onTap: () =>
                              setState(() => _isFullscreen = !fullscreen),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<(IconData, String)> _keyPointsForLesson(
    FanoosLessonItem lesson,
    bool isArabic,
  ) {
    if (!isArabic) {
      return [
        (Icons.visibility_rounded, 'Understand ${lesson.titleEn} visually'),
        (Icons.extension_rounded, 'Spot the easy pattern step by step'),
        (Icons.star_rounded, 'Practice with fun examples & earn stars'),
      ];
    }
    return [
      (Icons.visibility_rounded, 'فهم فكرة ${lesson.titleAr} بالصور والألوان'),
      (Icons.extension_rounded, 'حل الأمثلة السهلة خطوة بخطوة مع فِنّي'),
      (Icons.star_rounded, 'تطبيق سريع قبل ما تبدأ اللعبة وتكسب نجوم'),
    ];
  }

  static String _whiteboardStageSvg(String worldId) {
    final accent = switch (worldId) {
      'science' => '#38C9B5',
      'arabic' => '#FF8A65',
      'english' => '#4DA3FF',
      'discovery' => '#FFB84D',
      _ => '#6658E8',
    };
    return '''
<svg viewBox="0 0 360 202" xmlns="http://www.w3.org/2000/svg">
  <rect width="360" height="202" fill="#F1F0FF"/>
  <!-- Classroom wall hills -->
  <path d="M0 164 Q180 144 360 164 L360 202 L0 202 Z" fill="#FFF9F0"/>
  <!-- Whiteboard Frame -->
  <rect x="86" y="18" width="248" height="134" rx="18" fill="$accent"/>
  <rect x="96" y="26" width="228" height="118" rx="12" fill="#FFFFFF"/>
  <!-- Board math/science doodles -->
  <circle cx="144" cy="68" r="18" fill="#FFB84D" fill-opacity="0.35"/>
  <circle cx="144" cy="68" r="9" fill="#FFB84D"/>
  <rect x="178" y="54" width="28" height="28" rx="8" fill="#38C9B5" fill-opacity="0.85"/>
  <path d="M236 82 L254 50 L272 82 Z" fill="#6658E8" fill-opacity="0.85"/>
  <!-- Board equation pills -->
  <rect x="122" y="102" width="66" height="12" rx="6" fill="#F1F0FF"/>
  <rect x="200" y="102" width="90" height="12" rx="6" fill="#E7FBF7"/>
  <!-- Sparkles -->
  <circle cx="40" cy="36" r="6" fill="#FFB84D"/>
  <circle cx="62" cy="24" r="4" fill="#38C9B5"/>
</svg>
''';
  }
}

class _PlayerMiniBtn extends StatelessWidget {
  const _PlayerMiniBtn({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: FanoosRadii.chipBorderRadius,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 22,
            color: active ? FanoosColors.primary : FanoosColors.text,
          ),
        ),
      ),
    );
  }
}
