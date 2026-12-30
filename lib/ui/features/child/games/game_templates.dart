import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/illustrations/animal_avatars.dart';

/// The 7 curriculum game templates + Toddler Tap-the-Animal template.
enum GameTemplateType {
  dragAndDrop,
  matching,
  memoryCards,
  puzzle,
  multipleChoice,
  counting,
  scienceDiscovery,
  toddlerAnimals,
}

extension GameTemplateInfo on GameTemplateType {
  String title(bool isArabic) => switch (this) {
        GameTemplateType.dragAndDrop =>
          isArabic ? 'اسحب وحط في السلة' : 'Drag & Drop',
        GameTemplateType.matching => isArabic ? 'وصّل الأزواج' : 'Matching',
        GameTemplateType.memoryCards =>
          isArabic ? 'كروت الذاكرة' : 'Memory Cards',
        GameTemplateType.puzzle => isArabic ? 'ركّب الصورة' : 'Puzzle',
        GameTemplateType.multipleChoice =>
          isArabic ? 'اختر الإجابة' : 'Multiple Choice',
        GameTemplateType.counting => isArabic ? 'عد واختار' : 'Counting Game',
        GameTemplateType.scienceDiscovery =>
          isArabic ? 'اكتشف الحواس' : 'Science Discovery',
        GameTemplateType.toddlerAnimals =>
          isArabic ? 'فين الحيوان؟' : 'Find the Animal',
      };

  static GameTemplateType forLesson(String lessonId) {
    if (lessonId.contains('toddler')) return GameTemplateType.toddlerAnimals;
    if (lessonId.contains('balloon') || lessonId.contains('count')) {
      return GameTemplateType.counting;
    }
    if (lessonId.contains('science') || lessonId.contains('senses')) {
      return GameTemplateType.scienceDiscovery;
    }
    if (lessonId.contains('memory') || lessonId.contains('animals')) {
      return GameTemplateType.memoryCards;
    }
    if (lessonId.contains('shape') ||
        lessonId.contains('alef') ||
        lessonId.contains('puzzle')) {
      return GameTemplateType.puzzle;
    }
    if (lessonId.contains('numbers')) return GameTemplateType.matching;
    if (lessonId.contains('addition') || lessonId.contains('letter')) {
      return GameTemplateType.dragAndDrop;
    }
    return GameTemplateType.multipleChoice;
  }
}

/// Callback signature when a round succeeds or fails.
typedef RoundAttemptCallback = void Function(bool isCorrect);

// ─────────────────────────────────────────────────────────────────────────────
// A. DRAG AND DROP GAME (Drag objects into the right basket, plus tap fallback)
// ─────────────────────────────────────────────────────────────────────────────
class DragDropGameWidget extends StatefulWidget {
  const DragDropGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  @override
  State<DragDropGameWidget> createState() => _DragDropGameWidgetState();
}

class _DragDropGameWidgetState extends State<DragDropGameWidget> {
  static const _rounds = [
    (target: 4, choices: [2, 4, 6], labelAr: 'سلة الرقم 4', labelEn: 'Basket 4'),
    (target: 7, choices: [5, 7, 9], labelAr: 'سلة الرقم 7', labelEn: 'Basket 7'),
    (target: 5, choices: [3, 5, 8], labelAr: 'سلة الرقم 5', labelEn: 'Basket 5'),
    (target: 6, choices: [4, 6, 1], labelAr: 'سلة الرقم 6', labelEn: 'Basket 6'),
    (target: 9, choices: [9, 3, 2], labelAr: 'سلة الرقم 9', labelEn: 'Basket 9'),
  ];

  int? _placedCorrectly;

  @override
  void didUpdateWidget(covariant DragDropGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundIndex != widget.roundIndex) {
      _placedCorrectly = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _rounds[widget.roundIndex % _rounds.length];
    final targetVal = data.target;

    return Column(
      children: [
        // Draggable item cards
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: data.choices.map((val) {
            final isPlaced = _placedCorrectly == val;
            if (isPlaced) {
              return const SizedBox(width: 78, height: 78);
            }
            final card = _DraggableNumberPill(value: val);
            return Draggable<int>(
              data: val,
              feedback: Material(
                color: Colors.transparent,
                child: Transform.scale(scale: 1.08, child: card),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: card),
              child: GestureDetector(
                onTap: () => _handleDrop(val, targetVal),
                child: card,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        // Drop Basket
        DragTarget<int>(
          onAcceptWithDetails: (details) => _handleDrop(details.data, targetVal),
          builder: (context, candidateData, rejected) {
            final hovering = candidateData.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                color: _placedCorrectly != null
                    ? FanoosColors.successLight
                    : (hovering
                        ? FanoosColors.primaryLight
                        : FanoosColors.accentLight),
                borderRadius: FanoosRadii.cardBorderRadius,
                border: Border.all(
                  color: _placedCorrectly != null
                      ? FanoosColors.success
                      : (hovering ? FanoosColors.primary : FanoosColors.accent),
                  width: 3,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _placedCorrectly != null
                        ? Icons.check_circle_rounded
                        : Icons.shopping_basket_rounded,
                    size: 46,
                    color: _placedCorrectly != null
                        ? FanoosColors.successDark
                        : FanoosColors.accentDark,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.isArabic ? data.labelAr : data.labelEn,
                    style: FanoosTypography.childHeading(
                      isArabic: widget.isArabic,
                      size: 28,
                      color: FanoosColors.text,
                    ),
                  ),
                  Text(
                    widget.isArabic
                        ? 'اسحب أو اضغط على الرقم الصحيح'
                        : 'Drag or tap the right number',
                    style: FanoosTypography.caption(
                      isArabic: widget.isArabic,
                      size: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  void _handleDrop(int val, int target) {
    final ok = val == target;
    if (ok) {
      setState(() => _placedCorrectly = val);
    }
    widget.onAttempt(ok);
  }
}

class _DraggableNumberPill extends StatelessWidget {
  const _DraggableNumberPill({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: FanoosColors.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: FanoosShadows.chunky3D(FanoosColors.primaryDark),
      ),
      alignment: Alignment.center,
      child: Text(
        '$value',
        style: FanoosTypography.numeric(fontSize: 30, color: Colors.white),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// B. MATCHING GAME (Connect pairs with a line, e.g. number to star quantity)
// ─────────────────────────────────────────────────────────────────────────────
class MatchingGameWidget extends StatefulWidget {
  const MatchingGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  @override
  State<MatchingGameWidget> createState() => _MatchingGameWidgetState();
}

class _MatchingGameWidgetState extends State<MatchingGameWidget> {
  static const _roundSets = [
    [1, 3, 2],
    [2, 4, 3],
    [5, 2, 1],
    [3, 1, 4],
    [4, 2, 5],
  ];

  int? _selectedLeft;
  final Map<int, int> _matchedPairs = {}; // leftVal -> rightVal

  @override
  void didUpdateWidget(covariant MatchingGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundIndex != widget.roundIndex) {
      _selectedLeft = null;
      _matchedPairs.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leftItems = _roundSets[widget.roundIndex % _roundSets.length];
    final rightItems = List<int>.from(leftItems)..sort();

    return SizedBox(
      height: 246,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Connecting lines painted between matched pairs
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MatchingLinesPainter(
                      leftItems: leftItems,
                      rightItems: rightItems,
                      matchedPairs: _matchedPairs,
                      isRtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Numbers column
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: leftItems.map((val) {
                      final matched = _matchedPairs.containsKey(val);
                      final selected = _selectedLeft == val;
                      return GestureDetector(
                        onTap: matched
                            ? null
                            : () => setState(() => _selectedLeft = val),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 96,
                          height: 62,
                          decoration: BoxDecoration(
                            color: matched
                                ? FanoosColors.success
                                : (selected
                                    ? FanoosColors.primary
                                    : FanoosColors.surface),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: matched
                                  ? FanoosColors.successDark
                                  : FanoosColors.primary,
                              width: 2.5,
                            ),
                            boxShadow: FanoosShadows.softCard,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$val',
                            style: FanoosTypography.numeric(
                              fontSize: 24,
                              color: (matched || selected)
                                  ? Colors.white
                                  : FanoosColors.text,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Star quantity column
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: rightItems.map((count) {
                      final matched = _matchedPairs.containsValue(count);
                      return GestureDetector(
                        onTap: matched || _selectedLeft == null
                            ? null
                            : () {
                                if (_selectedLeft == count) {
                                  setState(() {
                                    _matchedPairs[_selectedLeft!] = count;
                                    _selectedLeft = null;
                                  });
                                  if (_matchedPairs.length ==
                                      leftItems.length) {
                                    widget.onAttempt(true);
                                  }
                                } else {
                                  setState(() => _selectedLeft = null);
                                  widget.onAttempt(false);
                                }
                              },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 132,
                          height: 62,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: matched
                                ? FanoosColors.successLight
                                : FanoosColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: matched
                                  ? FanoosColors.success
                                  : FanoosColors.secondary,
                              width: 2.5,
                            ),
                            boxShadow: FanoosShadows.softCard,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              count,
                              (_) => const Icon(
                                Icons.star_rounded,
                                size: 22,
                                color: FanoosColors.accent,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MatchingLinesPainter extends CustomPainter {
  const _MatchingLinesPainter({
    required this.leftItems,
    required this.rightItems,
    required this.matchedPairs,
    required this.isRtl,
  });

  final List<int> leftItems;
  final List<int> rightItems;
  final Map<int, int> matchedPairs;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FanoosColors.success
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final entry in matchedPairs.entries) {
      final lIdx = leftItems.indexOf(entry.key);
      final rIdx = rightItems.indexOf(entry.value);
      if (lIdx < 0 || rIdx < 0) continue;

      final yLeft = (lIdx + 0.5) * (size.height / leftItems.length);
      final yRight = (rIdx + 0.5) * (size.height / rightItems.length);

      final startX = isRtl ? size.width - 96 : 96.0;
      final endX = isRtl ? 132.0 : size.width - 132;
      final midX = (startX + endX) / 2;

      final path = Path()
        ..moveTo(startX, yLeft)
        ..cubicTo(midX, yLeft, midX, yRight, endX, yRight);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MatchingLinesPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// C. MEMORY CARDS GAME (Flip cards to match pairs)
// ─────────────────────────────────────────────────────────────────────────────
class MemoryCardsGameWidget extends StatefulWidget {
  const MemoryCardsGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  @override
  State<MemoryCardsGameWidget> createState() => _MemoryCardsGameWidgetState();
}

class _MemoryCardsGameWidgetState extends State<MemoryCardsGameWidget> {
  static const _cardDecks = [
    [
      FanoosAnimalAvatar.lion,
      FanoosAnimalAvatar.bunny,
      FanoosAnimalAvatar.owl,
      FanoosAnimalAvatar.lion,
      FanoosAnimalAvatar.owl,
      FanoosAnimalAvatar.bunny,
    ],
    [
      FanoosAnimalAvatar.cat,
      FanoosAnimalAvatar.panda,
      FanoosAnimalAvatar.turtle,
      FanoosAnimalAvatar.panda,
      FanoosAnimalAvatar.cat,
      FanoosAnimalAvatar.turtle,
    ],
  ];

  final Set<int> _flipped = {};
  final Set<int> _matched = {};
  bool _lockBoard = false;

  @override
  void didUpdateWidget(covariant MemoryCardsGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundIndex != widget.roundIndex) {
      _flipped.clear();
      _matched.clear();
      _lockBoard = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final deck = _cardDecks[widget.roundIndex % _cardDecks.length];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: deck.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.96,
      ),
      itemBuilder: (context, index) {
        final isFaceUp = _flipped.contains(index) || _matched.contains(index);
        final isMatched = _matched.contains(index);

        return GestureDetector(
          onTap: () => _onCardTap(index, deck),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isMatched
                  ? FanoosColors.successLight
                  : (isFaceUp ? FanoosColors.surface : FanoosColors.primary),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isMatched
                    ? FanoosColors.success
                    : (isFaceUp
                        ? FanoosColors.primary
                        : FanoosColors.primaryDark),
                width: 2.5,
              ),
              boxShadow: FanoosShadows.softCard,
            ),
            child: Center(
              child: isFaceUp
                  ? AnimalAvatarView(avatar: deck[index], size: 58)
                  : const Icon(
                      Icons.help_outline_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
            ),
          ),
        );
      },
    );
  }

  void _onCardTap(int index, List<FanoosAnimalAvatar> deck) {
    if (_lockBoard || _flipped.contains(index) || _matched.contains(index)) {
      return;
    }

    setState(() => _flipped.add(index));
    if (_flipped.length == 2) {
      final pair = _flipped.toList();
      final match = deck[pair[0]] == deck[pair[1]];
      if (match) {
        setState(() {
          _matched.addAll(pair);
          _flipped.clear();
        });
        if (_matched.length == deck.length) {
          widget.onAttempt(true);
        }
      } else {
        _lockBoard = true;
        Future.delayed(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          setState(() {
            _flipped.clear();
            _lockBoard = false;
          });
          widget.onAttempt(false);
        });
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// D. EDUCATIONAL PUZZLE (Arrange the pieces of a picture/letter in order)
// ─────────────────────────────────────────────────────────────────────────────
class EducationalPuzzleWidget extends StatefulWidget {
  const EducationalPuzzleWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  @override
  State<EducationalPuzzleWidget> createState() =>
      _EducationalPuzzleWidgetState();
}

class _EducationalPuzzleWidgetState extends State<EducationalPuzzleWidget> {
  static const _puzzles = [
    (
      target: ['أ', 'س', 'د'],
      scrambled: ['س', 'د', 'أ'],
      hintAr: 'رتّب حروف كلمة أسد',
      hintEn: 'Arrange: أ - س - د',
    ),
    (
      target: ['▲', '■', '●'],
      scrambled: ['●', '▲', '■'],
      hintAr: 'رتّب: مثلث ثم مربع ثم دائرة',
      hintEn: 'Order: ▲ then ■ then ●',
    ),
    (
      target: ['1', '2', '3'],
      scrambled: ['3', '1', '2'],
      hintAr: 'رتّب الأرقام من ١ إلى ٣',
      hintEn: 'Order numbers 1 to 3',
    ),
  ];

  final List<String> _placed = [];

  @override
  void didUpdateWidget(covariant EducationalPuzzleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundIndex != widget.roundIndex) {
      _placed.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[widget.roundIndex % _puzzles.length];

    return Column(
      children: [
        Text(
          widget.isArabic ? puzzle.hintAr : puzzle.hintEn,
          style: FanoosTypography.childBody(
            isArabic: widget.isArabic,
            size: 20,
            weight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        // Target slots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(puzzle.target.length, (i) {
            final filled = i < _placed.length;
            return Container(
              width: 74,
              height: 74,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: filled
                    ? FanoosColors.successLight
                    : FanoosColors.surfaceAlt,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: filled ? FanoosColors.success : FanoosColors.primary,
                  width: 2.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                filled ? _placed[i] : '${i + 1}',
                style: FanoosTypography.childHeading(
                  isArabic: widget.isArabic,
                  size: 28,
                  color: filled
                      ? FanoosColors.successDark
                      : FanoosColors.mutedText,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 22),
        // Scrambled puzzle pieces
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: puzzle.scrambled.map((piece) {
            final used = _placed.contains(piece);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GestureDetector(
                onTap: used
                    ? null
                    : () {
                        final expected = puzzle.target[_placed.length];
                        if (piece == expected) {
                          setState(() => _placed.add(piece));
                          if (_placed.length == puzzle.target.length) {
                            widget.onAttempt(true);
                          }
                        } else {
                          widget.onAttempt(false);
                        }
                      },
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: used ? 0.25 : 1.0,
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: FanoosColors.accent,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: FanoosShadows.chunky3D(
                        FanoosColors.accentDark,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      piece,
                      style: FanoosTypography.childHeading(
                        isArabic: widget.isArabic,
                        size: 30,
                        color: FanoosColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// E. MULTIPLE CHOICE (2x2 big answer buttons with picture question — also Review)
// ─────────────────────────────────────────────────────────────────────────────
class MultipleChoiceGameWidget extends StatelessWidget {
  const MultipleChoiceGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  static const _questions = [
    (
      promptAr: 'كام نجمة قدامك؟',
      promptEn: 'How many stars do you see?',
      visualType: 'stars3',
      optionsAr: ['٢', '٣', '٤', '٥'],
      optionsEn: ['2', '3', '4', '5'],
      correctIndex: 1,
    ),
    (
      promptAr: 'فين اللون التركواز؟',
      promptEn: 'Which one is Teal?',
      visualType: 'colorTeal',
      optionsAr: ['بنفسجي', 'تركواز', 'أصفر', 'مرجاني'],
      optionsEn: ['Purple', 'Teal', 'Yellow', 'Coral'],
      correctIndex: 1,
    ),
    (
      promptAr: '٢ + ٣ يساوي كام؟',
      promptEn: 'What is 2 + 3?',
      visualType: 'sum2plus3',
      optionsAr: ['٤', '٥', '٦', '٧'],
      optionsEn: ['4', '5', '6', '7'],
      correctIndex: 1,
    ),
    (
      promptAr: 'أي شكل هو المثلث؟',
      promptEn: 'Which shape is a Triangle?',
      visualType: 'triangle',
      optionsAr: ['دائرة', 'مربع', 'مثلث', 'نجمة'],
      optionsEn: ['Circle', 'Square', 'Triangle', 'Star'],
      correctIndex: 2,
    ),
    (
      promptAr: 'بنسمع الأصوات بإيه؟',
      promptEn: 'Which organ helps us hear?',
      visualType: 'ear',
      optionsAr: ['الأذن', 'العين', 'الأنف', 'اليد'],
      optionsEn: ['Ear', 'Eye', 'Nose', 'Hand'],
      correctIndex: 0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final q = _questions[roundIndex % _questions.length];
    final options = isArabic ? q.optionsAr : q.optionsEn;

    return Column(
      children: [
        // Picture question card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: FanoosColors.primaryLight,
            borderRadius: FanoosRadii.cardBorderRadius,
          ),
          child: Column(
            children: [
              _buildQuestionPicture(q.visualType),
              const SizedBox(height: 10),
              Text(
                isArabic ? q.promptAr : q.promptEn,
                textAlign: TextAlign.center,
                style: FanoosTypography.childHeading(
                  isArabic: isArabic,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Big 2x2 answer buttons
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.9,
          children: List.generate(4, (i) {
            final colors = [
              FanoosColors.primary,
              FanoosColors.secondary,
              FanoosColors.accent,
              FanoosColors.englishAdventure.main,
            ];
            final color = colors[i];
            final dark = FanoosColors.darkerTint(color);
            final textColor =
                color == FanoosColors.accent ? FanoosColors.text : Colors.white;

            return GestureDetector(
              onTap: () => onAttempt(i == q.correctIndex),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: FanoosRadii.childButtonBorderRadius,
                  boxShadow: FanoosShadows.chunky3D(dark),
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i],
                  style: FanoosTypography.childBody(
                    isArabic: isArabic,
                    size: 22,
                    weight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuestionPicture(String visualType) {
    return switch (visualType) {
      'stars3' => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (_) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                Icons.star_rounded,
                size: 42,
                color: FanoosColors.accent,
              ),
            ),
          ),
        ),
      'colorTeal' => Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: FanoosColors.secondary,
            shape: BoxShape.circle,
          ),
        ),
      'sum2plus3' => Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '2 + 3 = ?',
            style: FanoosTypography.numeric(
              fontSize: 32,
              color: FanoosColors.primary,
            ),
          ),
        ),
      'triangle' => SizedBox(
          width: 64,
          height: 64,
          child: SvgPicture.string(
            '<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">'
            '<path d="M32 8 L58 54 L6 54 Z" fill="#6658E8"/></svg>',
          ),
        ),
      _ => const Icon(
          Icons.hearing_rounded,
          size: 52,
          color: FanoosColors.primary,
        ),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// F. COUNTING GAME (Tap objects to count, then pick the number)
// ─────────────────────────────────────────────────────────────────────────────
class CountingGameWidget extends StatefulWidget {
  const CountingGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  @override
  State<CountingGameWidget> createState() => _CountingGameWidgetState();
}

class _CountingGameWidgetState extends State<CountingGameWidget> {
  static const _counts = [4, 6, 3, 5, 7];
  final Set<int> _tapped = {};

  @override
  void didUpdateWidget(covariant CountingGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roundIndex != widget.roundIndex) {
      _tapped.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _counts[widget.roundIndex % _counts.length];
    final choices = [target - 1, target, target + 1];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: FanoosColors.accentLight,
            borderRadius: FanoosRadii.chipBorderRadius,
          ),
          child: Text(
            widget.isArabic
                ? 'عديت: ${_tapped.length}'
                : 'Counted: ${_tapped.length}',
            style: FanoosTypography.numeric(
              fontSize: 18,
              color: FanoosColors.accentDark,
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Tap objects to count
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(target, (i) {
            final counted = _tapped.contains(i);
            return GestureDetector(
              onTap: () => setState(() => _tapped.add(i)),
              child: AnimatedScale(
                scale: counted ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: counted
                        ? FanoosColors.secondary
                        : FanoosColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: counted
                          ? FanoosColors.secondaryDark
                          : FanoosColors.border,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    color: counted ? Colors.white : FanoosColors.accent,
                    size: 30,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: choices.map((numVal) {
            return GestureDetector(
              onTap: () => widget.onAttempt(numVal == target),
              child: Container(
                width: 82,
                height: 64,
                decoration: BoxDecoration(
                  color: FanoosColors.primary,
                  borderRadius: FanoosRadii.childButtonBorderRadius,
                  boxShadow: FanoosShadows.chunky3D(FanoosColors.primaryDark),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$numVal',
                  style: FanoosTypography.numeric(
                    fontSize: 26,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// G. SCIENCE DISCOVERY (Tap the correct sense organ on an SVG illustration)
// ─────────────────────────────────────────────────────────────────────────────
class ScienceDiscoveryWidget extends StatelessWidget {
  const ScienceDiscoveryWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  static const _prompts = [
    (
      targetId: 'eye',
      qAr: 'دوس على العضو اللي بنشوف بيه!',
      qEn: 'Tap the organ we use to SEE!',
    ),
    (
      targetId: 'ear',
      qAr: 'دوس على العضو اللي بنسمع بيه!',
      qEn: 'Tap the organ we use to HEAR!',
    ),
    (
      targetId: 'nose',
      qAr: 'دوس على العضو اللي بنشم بيه!',
      qEn: 'Tap the organ we use to SMELL!',
    ),
    (
      targetId: 'hand',
      qAr: 'دوس على العضو اللي بنلمس بيه!',
      qEn: 'Tap the organ we use to TOUCH!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = _prompts[roundIndex % _prompts.length];

    return Column(
      children: [
        Text(
          isArabic ? p.qAr : p.qEn,
          textAlign: TextAlign.center,
          style: FanoosTypography.childHeading(isArabic: isArabic, size: 28),
        ),
        const SizedBox(height: 14),
        // Interactive SVG illustration with tappable sense hotspots
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: FanoosColors.sciencePlanet.lighter,
            borderRadius: FanoosRadii.cardBorderRadius,
          ),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _SenseHotspotCard(
                id: 'eye',
                label: isArabic ? 'العين' : 'Eye',
                svg: _eyeSvg,
                onTap: () => onAttempt(p.targetId == 'eye'),
              ),
              _SenseHotspotCard(
                id: 'ear',
                label: isArabic ? 'الأذن' : 'Ear',
                svg: _earSvg,
                onTap: () => onAttempt(p.targetId == 'ear'),
              ),
              _SenseHotspotCard(
                id: 'nose',
                label: isArabic ? 'الأنف' : 'Nose',
                svg: _noseSvg,
                onTap: () => onAttempt(p.targetId == 'nose'),
              ),
              _SenseHotspotCard(
                id: 'hand',
                label: isArabic ? 'اليد' : 'Hand',
                svg: _handSvg,
                onTap: () => onAttempt(p.targetId == 'hand'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const String _eyeSvg = '''
<svg viewBox="0 0 80 60" xmlns="http://www.w3.org/2000/svg">
  <ellipse cx="40" cy="30" rx="30" ry="18" fill="#FFFFFF"/>
  <circle cx="40" cy="30" r="12" fill="#4DA3FF"/>
  <circle cx="40" cy="30" r="6" fill="#29304A"/>
  <circle cx="36" cy="26" r="2.5" fill="#FFFFFF"/>
</svg>
''';

  static const String _earSvg = '''
<svg viewBox="0 0 80 60" xmlns="http://www.w3.org/2000/svg">
  <path d="M44 10 C60 10, 62 34, 48 48 C40 54, 28 50, 32 38 C34 30, 44 32, 44 22 C44 18, 36 16, 32 22" fill="#FAD8A8"/>
</svg>
''';

  static const String _noseSvg = '''
<svg viewBox="0 0 80 60" xmlns="http://www.w3.org/2000/svg">
  <path d="M40 12 C48 26, 54 36, 46 44 C42 48, 38 48, 34 44 C26 36, 32 26, 40 12 Z" fill="#FAD8A8"/>
</svg>
''';

  static const String _handSvg = '''
<svg viewBox="0 0 80 60" xmlns="http://www.w3.org/2000/svg">
  <rect x="24" y="24" width="32" height="26" rx="12" fill="#FAD8A8"/>
  <rect x="24" y="10" width="7" height="18" rx="3.5" fill="#FAD8A8"/>
  <rect x="33" y="7" width="7" height="20" rx="3.5" fill="#FAD8A8"/>
  <rect x="42" y="9" width="7" height="19" rx="3.5" fill="#FAD8A8"/>
  <rect x="51" y="14" width="6" height="16" rx="3" fill="#FAD8A8"/>
</svg>
''';
}

class _SenseHotspotCard extends StatelessWidget {
  const _SenseHotspotCard({
    required this.id,
    required this.label,
    required this.svg,
    required this.onTap,
  });

  final String id;
  final String label;
  final String svg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: FanoosColors.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: FanoosShadows.softCard,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 68,
              height: 48,
              child: SvgPicture.string(svg),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: FanoosTypography.caption(
                isArabic: true,
                size: 14,
                color: FanoosColors.text,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// H. TODDLER TAP-THE-ANIMAL GAME (Ages 1-3: audio-first, giant picture cards)
// ─────────────────────────────────────────────────────────────────────────────
class ToddlerAnimalGameWidget extends StatelessWidget {
  const ToddlerAnimalGameWidget({
    super.key,
    required this.roundIndex,
    required this.isArabic,
    required this.onAttempt,
  });

  final int roundIndex;
  final bool isArabic;
  final RoundAttemptCallback onAttempt;

  static const _targets = [
    FanoosAnimalAvatar.lion,
    FanoosAnimalAvatar.bunny,
    FanoosAnimalAvatar.cat,
    FanoosAnimalAvatar.dolphin,
    FanoosAnimalAvatar.owl,
  ];

  @override
  Widget build(BuildContext context) {
    final target = _targets[roundIndex % _targets.length];
    final choices = [
      FanoosAnimalAvatar.lion,
      FanoosAnimalAvatar.bunny,
      FanoosAnimalAvatar.cat,
      FanoosAnimalAvatar.dolphin,
    ];
    if (!choices.contains(target)) {
      choices[3] = target;
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.0,
      children: choices.map((avatar) {
        return GestureDetector(
          onTap: () => onAttempt(avatar == target),
          child: Container(
            decoration: BoxDecoration(
              color: avatar.bgColor,
              borderRadius: FanoosRadii.cardBorderRadius,
              boxShadow: FanoosShadows.card,
            ),
            child: Center(
              child: AnimalAvatarView(avatar: avatar, size: 100),
            ),
          ),
        );
      }).toList(),
    );
  }
}
