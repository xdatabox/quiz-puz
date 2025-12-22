// Core Flutter framework and Material Design components
import 'package:flutter/material.dart';
// Timer functionality for quiz countdown
import 'dart:async';
// App-wide design system and theming
import 'design_system.dart';
// UI effects and blur functionality
import 'dart:ui';
// Mathematical operations and utilities
import 'dart:math' as math;
// Quiz answer and results screens
import 'quiz_answer_screen.dart';
import 'quiz_results_screen.dart';
import 'multi_player_quiz_results_screen.dart';
import 'multi_player_answer_review_screen.dart';
// Custom question model
import 'custom_quiz_builder_screen.dart';

/// Interactive quiz screen widget with timer and animated elements
/// Handles quiz navigation, answer selection, and progress tracking
/// Features smooth animations and countdown timer functionality
class QuizScreen extends StatefulWidget {
  final String quizTitle; // Title of the current quiz
  final List<String> categories; // Quiz categories for context
  final List<String> players; // Players participating in the quiz
  final bool isUnlimitedTime; // Whether timer is disabled
  final int timeoutSeconds; // Timeout duration in seconds
  final int questionCount; // Number of questions in the quiz
  final List<CustomQuestion>? customQuestions; // Custom quiz questions
  final bool isOnlineMode; // Whether playing online (separate devices) or offline (same device)

  const QuizScreen({
    super.key,
    required this.quizTitle,
    required this.categories,
    this.players = const [],
    this.isUnlimitedTime = false,
    this.timeoutSeconds = 15,
    this.questionCount = 10, // Default to 10 questions
    this.customQuestions, // Optional custom questions
    this.isOnlineMode = false, // Default to offline multiplayer
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

/// Private state class managing quiz interaction and animations
class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  // Quiz progress tracking
  int currentQuestion = 1; // Current question number (1-based)
  late int totalQuestions; // Total number of questions in quiz
  late int timeRemaining; // Countdown timer in seconds
  Timer? _timer; // Timer instance for countdown
  int? _singleSelectedAnswer; // Selected answer for single-player mode
  final Map<String, int?> _playerSelections =
      {}; // Per-player selections in multiplayer
  int _currentPlayerTabIndex = 0; // Currently selected player tab
  int totalScore = 0; // Total accumulated score
  int correctAnswers = 0; // Number of correct answers
  Map<String, Map<String, dynamic>> playerScores =
      {}; // Track individual player scores

  bool get _isMultiplayer => widget.players.length > 1 && !widget.isOnlineMode;

  void _resetPlayerSelections() {
    _playerSelections.clear();
    if (_isMultiplayer) {
      for (final player in widget.players) {
        _playerSelections[player] = null;
      }
    }
  }

  // Animation controllers for smooth UI transitions
  late AnimationController _questionController; // Question entrance animation
  late AnimationController _timerController; // Timer visual effects
  AnimationController? _countdownController; // Drives countdown in limited mode
  late Animation<double> _questionAnimation; // Question slide-in effect
  late Animation<double> _timerAnimation; // Timer progress animation

  // Current question data - dynamically loaded
  Map<String, dynamic> currentQuestionData = {};

  /// Get the current question data (custom or mock)
  Map<String, dynamic> getCurrentQuestionData() {
    if (widget.customQuestions != null && widget.customQuestions!.isNotEmpty) {
      // Use custom questions
      final questionIndex =
          (currentQuestion - 1) % widget.customQuestions!.length;
      final customQ = widget.customQuestions![questionIndex];

      return {
        'category':
            widget.categories.isNotEmpty ? widget.categories.first : 'Custom',
        'difficulty': 'Custom',
        'points': 50,
        'question': customQ.question,
        'answers': customQ.answers,
        'correctAnswer': customQ.correctAnswer,
        'explanation': 'Custom question created by user',
        'streak': 1,
        'type': customQ.type,
      };
    } else {
      // Use mock question data for testing
      return {
        'category': 'Science & Technology',
        'difficulty': 'Medium',
        'points': 50,
        'question':
            "What revolutionary technology allows computers to process information in quantum states, potentially solving complex problems exponentially faster than classical computers?",
        'answers': [
          'Quantum Computing',
          'Neural Networks',
          'Blockchain Technology',
          'Cloud Computing'
        ],
        'correctAnswer': 0,
        'explanation':
            'Quantum computing leverages quantum mechanical phenomena to process information.',
        'streak': 3,
      };
    }
  }

  /// Initialize quiz state, animations, and start countdown timer
  @override
  void initState() {
    super.initState();

    // Initialize total questions from widget parameter
    totalQuestions = widget.questionCount;

    // Load current question data
    currentQuestionData = getCurrentQuestionData();

    // Initialize timer with the timeout from game settings
    timeRemaining = widget.timeoutSeconds;

    // Initialize player scores for multiplayer games
    if (widget.players.isNotEmpty) {
      for (String player in widget.players) {
        playerScores[player] = {
          'score': 0,
          'correctAnswers': 0,
        };
      }
    }
    _resetPlayerSelections();

    // Initialize animation controllers for UI effects
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(); // Continuously animates for timer effects

    // Setup animation curves and behaviors
    _questionAnimation = CurvedAnimation(
      parent: _questionController,
      curve: Curves.elasticOut, // Bouncy entrance effect
    );

    _timerAnimation = CurvedAnimation(
      parent: _timerController,
      curve: Curves.easeInOut, // Smooth timer progression
    );

    // Countdown controller maps 1.0 -> 0.0 across timeoutSeconds
    _countdownController = AnimationController(
      duration: Duration(seconds: widget.timeoutSeconds),
      vsync: this,
      value: 1.0,
    );
    _countdownController!.addListener(() {
      if (!mounted) return;
      final remaining =
          (widget.timeoutSeconds * _countdownController!.value).ceil();
      // Don't call setState - let AnimatedBuilder handle UI updates
      timeRemaining = remaining;
    });
    _countdownController!.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && !widget.isUnlimitedTime) {
        _submitAnswer();
      }
    });

    // Start quiz timer only when time is limited
    if (!widget.isUnlimitedTime) {
      _startTimer();
    }
    _questionController.forward();
  }

  /// Starts the countdown timer for the current question
  /// Auto-submits answer when timer reaches zero
  void _startTimer() {
    // Use animation-driven countdown for reliable UI updates
    timeRemaining = widget.timeoutSeconds;
    _timer?.cancel();
    _countdownController?.stop();
    _countdownController?.duration = Duration(seconds: widget.timeoutSeconds);
    _countdownController?.reverse(from: 1.0);
  }

  /// Handles answer submission and moves to next question or results
  /// Cancels timer and processes user's selection
  void _submitAnswer() {
    _timer?.cancel(); // Stop the countdown timer

    final correctAnswerIndex = currentQuestionData['correctAnswer'] as int;
    final basePoints = currentQuestionData['points'] as int;
    final timeBonus = widget.isUnlimitedTime
        ? 0
        : (timeRemaining > 10
            ? 10
            : timeRemaining > 5
                ? 5
                : 0);
    final totalQuestionPoints = basePoints + timeBonus;

    if (_isMultiplayer) {
      final List<PlayerAnswerResult> results = [];
      int aggregatedScore = 0;

      for (final player in widget.players) {
        final selectedIndex = _playerSelections[player];
        final isCorrect =
            selectedIndex != null && selectedIndex == correctAnswerIndex;
        final awarded = isCorrect ? totalQuestionPoints : 0;

        final playerData =
            playerScores[player] ?? {'score': 0, 'correctAnswers': 0};
        playerData['score'] = (playerData['score'] ?? 0) + awarded;
        if (isCorrect) {
          playerData['correctAnswers'] =
              (playerData['correctAnswers'] ?? 0) + 1;
        }
        playerScores[player] = playerData;

        results.add(PlayerAnswerResult(
          name: player,
          selectedIndex: selectedIndex,
          isCorrect: isCorrect,
          pointsAwarded: awarded,
        ));
        aggregatedScore += awarded;
      }

      correctAnswers += results.where((r) => r.isCorrect).length;
      totalScore += aggregatedScore;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MultiPlayerAnswerReviewScreen(
            question: currentQuestionData['question'],
            answers: List<String>.from(currentQuestionData['answers']),
            correctAnswer: correctAnswerIndex,
            explanation: currentQuestionData['explanation'],
            basePoints: basePoints,
            timeBonus: timeBonus,
            currentQuestion: currentQuestion,
            totalQuestions: totalQuestions,
            results: results,
            onNext: _nextQuestion,
          ),
        ),
      );
      return;
    }

    final isCorrect = _singleSelectedAnswer == correctAnswerIndex;
    final points = isCorrect ? basePoints : 0;
    final totalPoints = points + timeBonus;

    if (isCorrect) {
      correctAnswers++;
    }
    totalScore += totalPoints;

    if (widget.players.isNotEmpty) {
      final player = widget.players.first;
      final playerData =
          playerScores[player] ?? {'score': 0, 'correctAnswers': 0};
      playerData['score'] = (playerData['score'] ?? 0) + totalPoints;
      if (isCorrect) {
        playerData['correctAnswers'] = (playerData['correctAnswers'] ?? 0) + 1;
      }
      playerScores[player] = playerData;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizAnswerScreen(
          question: currentQuestionData['question'],
          answers: currentQuestionData['answers'],
          correctAnswer: correctAnswerIndex,
          selectedAnswer: _singleSelectedAnswer,
          explanation: currentQuestionData['explanation'],
          points: totalPoints,
          isCorrect: isCorrect,
          currentQuestion: currentQuestion,
          totalQuestions: totalQuestions,
          onNext: _nextQuestion,
        ),
      ),
    );
  }

  /// Moves to next question or shows final results
  void _nextQuestion() {
    Navigator.pop(context); // Close answer or review screen

    final hasMoreQuestions = currentQuestion < totalQuestions;

    if (hasMoreQuestions) {
      setState(() {
        currentQuestion++;
        _singleSelectedAnswer = null;
        _resetPlayerSelections();
        timeRemaining = widget.timeoutSeconds;
        currentQuestionData = getCurrentQuestionData();
      });

      if (!widget.isUnlimitedTime) {
        _startTimer();
      }
      _questionController.reset();
      _questionController.forward();
      return;
    }

    _showFinalResults();
  }

  void _showFinalResults() {
    if (_isMultiplayer && widget.players.isNotEmpty) {
      final List<Map<String, dynamic>> results = widget.players.map((player) {
        final data = playerScores[player] ?? {'score': 0, 'correctAnswers': 0};
        return {
          'name': player,
          'score': data['score'] ?? 0,
          'correctAnswers': data['correctAnswers'] ?? 0,
        };
      }).toList();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MultiPlayerQuizResultsScreen(
            quizTitle: widget.quizTitle,
            category: currentQuestionData['category'],
            difficulty: currentQuestionData['difficulty'],
            totalQuestions: totalQuestions,
            playerResults: results,
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultsScreen(
          quizTitle: widget.quizTitle,
          correctAnswers: correctAnswers,
          totalQuestions: totalQuestions,
          totalPoints: totalScore,
          timeBonus: 0, // We already added time bonus per question
          players: widget.players,
          difficulty: currentQuestionData['difficulty'],
          category: currentQuestionData['category'],
        ),
      ),
    );
  }

  /// Cleanup method to prevent memory leaks
  /// Disposes of timers and animation controllers
  @override
  void dispose() {
    _timer?.cancel(); // Cancel countdown timer
    _questionController.dispose(); // Dispose question animation controller
    _timerController.dispose(); // Dispose timer animation controller
    _countdownController?.dispose(); // Dispose countdown controller
    super.dispose();
  }

  /// Builds the main quiz interface with timer, progress, and question content
  /// Creates animated UI with floating elements and interactive answer options
  @override
  Widget build(BuildContext context) {
    double progress =
        currentQuestion / totalQuestions; // Calculate completion percentage

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Stack(
          children: [
            // Floating background elements
            ..._buildFloatingElements(),

            SafeArea(
              child: AnimatedBuilder(
                animation: _questionAnimation,
                builder: (context, child) {
                  return Column(
                    children: [
                      // Creative Header with Progress Ring
                      Transform.translate(
                        offset: Offset(0, -20 * (1 - _questionAnimation.value)),
                        child: Opacity(
                          opacity: _questionAnimation.value.clamp(0.0, 1.0),
                          child: _buildCreativeHeader(progress),
                        ),
                      ),

                      const SizedBox(height: 4), // Reduced from AppTheme.spaceXS

                      // Question Content
                      Expanded(
                        child: Transform.scale(
                          scale: 0.8 + (0.2 * _questionAnimation.value),
                          child: Opacity(
                            opacity: _questionAnimation.value.clamp(0.0, 1.0),
                            child: _buildQuestionContent(),
                          ),
                        ),
                      ),

                      // Action Area
                      Transform.translate(
                        offset: Offset(0, 30 * (1 - _questionAnimation.value)),
                        child: Opacity(
                          opacity: _questionAnimation.value.clamp(0.0, 1.0),
                          child: _buildActionArea(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows current game results for leader access during multiplayer games
  void _showCurrentResults() {
    if (widget.players.isEmpty) return;

    // Create current results from playerScores
    final List<Map<String, dynamic>> currentResults = [];

    // Add players who have completed questions
    for (String player in widget.players) {
      if (playerScores.containsKey(player)) {
        final playerData = playerScores[player]!;
        currentResults.add({
          'name': player,
          'score': playerData['score'] ?? 0,
          'correctAnswers': playerData['correctAnswers'] ?? 0,
          'position': 0, // Will be set after sorting
        });
      } else {
        // Add players who haven't started yet with 0 scores
        currentResults.add({
          'name': player,
          'score': 0,
          'correctAnswers': 0,
          'position': 0,
        });
      }
    }

    // Sort by score and assign positions
    currentResults.sort((a, b) => b['score'].compareTo(a['score']));
    for (int i = 0; i < currentResults.length; i++) {
      currentResults[i]['position'] = i + 1;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiPlayerQuizResultsScreen(
          quizTitle: '${widget.quizTitle} - Current Results',
          category: currentQuestionData['category'],
          difficulty: currentQuestionData['difficulty'],
          totalQuestions: totalQuestions,
          playerResults: currentResults,
        ),
      ),
    );
  }

  List<Widget> _buildFloatingElements() {
    return List.generate(8, (index) {
      return AnimatedBuilder(
        animation: _timerAnimation,
        builder: (context, child) {
          final offset =
              math.sin(_timerAnimation.value * 2 * math.pi + index * 0.8) * 15;
          return Positioned(
            top: 80 + (index * 100) + offset,
            left: index % 2 == 0 ? -25 : null,
            right: index % 2 == 1 ? -25 : null,
            child: Opacity(
              opacity: (0.05 +
                      (0.05 *
                          math.sin(
                              _timerAnimation.value * 2 * math.pi + index)))
                  .clamp(0.0, 1.0),
              child: Container(
                width: 30 + (index % 4) * 15,
                height: 30 + (index % 4) * 15,
                decoration: BoxDecoration(
                  shape: index % 3 == 0 ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius:
                      index % 3 != 0 ? BorderRadius.circular(8) : null,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.6),
                      AppTheme.primaryLight.withValues(alpha: 0.6),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildCreativeHeader(double progress) {
    return Container(
      padding: const EdgeInsets.all(8), // Reduced from AppTheme.spaceSM
      child: Column(
        children: [
          // Top navigation row
          Row(
            children: [
              MagicCard(
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                width: 48,
                height: 48,
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back_rounded,
                    color: AppTheme.primary, size: 20),
              ),
              const Spacer(),
              // Results button for multiplayer games (leader access)
              if (widget.players.isNotEmpty)
                MagicCard(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  width: 48,
                  height: 48,
                  onTap: () => _showCurrentResults(),
                  child: const Icon(Icons.leaderboard_rounded,
                      color: AppTheme.primary, size: 20),
                ),
              if (widget.players.isNotEmpty)
                const SizedBox(width: AppTheme.spaceXS),
              // Current player or streak indicator
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM, vertical: AppTheme.spaceXS),
                decoration: BoxDecoration(
                  gradient: widget.players.isNotEmpty
                      ? const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight])
                      : const LinearGradient(
                          colors: [Color(0xFFFFB800), Color(0xFFFF8A00)]),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.players.isNotEmpty
                              ? AppTheme.primary
                              : const Color(0xFFFFB800))
                          .withValues(alpha: 0.3),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.players.isNotEmpty ? '👤' : '🔥',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: AppTheme.spaceXS),
                    Text(
                      widget.players.isNotEmpty
                          ? (_isMultiplayer
                              ? 'Team Play'
                              : widget.players.first)
                          : '${currentQuestionData['streak']} Streak',
                      style: AppTheme.labelMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6), // Reduced from AppTheme.spaceXS

          // Compact progress and timer header
          _buildCompactProgressHeader(),
        ],
      ),
    );
  }

  /// Builds compact linear progress header with question count and timer
  Widget _buildCompactProgressHeader() {
    final progress = (currentQuestion - 1) / totalQuestions;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12), // Reduced from AppTheme.spaceMD
      padding: const EdgeInsets.all(10), // Reduced from AppTheme.spaceMD
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.glassWhite,
            AppTheme.glassWhite.withValues(alpha: 0.8)
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        children: [
          // Top row: Question progress and timer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Question counter
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceSM,
                  vertical: AppTheme.spaceXS,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$currentQuestion / $totalQuestions',
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              // Timer (only show if not unlimited time)
              if (!widget.isUnlimitedTime)
                AnimatedBuilder(
                  animation: _countdownController!,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceSM,
                        vertical: AppTheme.spaceXS,
                      ),
                      decoration: BoxDecoration(
                        color: timeRemaining > 10
                            ? const Color(0xFF10B981).withValues(alpha: 0.1)
                            : timeRemaining > 5
                                ? const Color(0xFFF59E0B).withValues(alpha: 0.1)
                                : const Color(0xFFEF4444).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        border: Border.all(
                          color: timeRemaining > 10
                              ? const Color(0xFF10B981).withValues(alpha: 0.3)
                              : timeRemaining > 5
                                  ? const Color(0xFFF59E0B).withValues(alpha: 0.3)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: timeRemaining > 10
                                ? const Color(0xFF10B981)
                                : timeRemaining > 5
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFFEF4444),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${timeRemaining}s',
                            style: AppTheme.titleMedium.copyWith(
                              color: timeRemaining > 10
                                  ? const Color(0xFF10B981)
                                  : timeRemaining > 5
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFEF4444),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),

          const SizedBox(height: 6), // Reduced from AppTheme.spaceSM

          // Linear progress bar
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
            ),
            child: Stack(
              children: [
                // Background
                Container(
                  width: double.infinity,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                  ),
                ),
                // Progress fill
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: MediaQuery.of(context).size.width *
                      progress *
                      0.85, // Account for padding
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Timer progress bar (only show if timed)
          if (!widget.isUnlimitedTime) ...[
            const SizedBox(height: 4), // Reduced from AppTheme.spaceXS
            AnimatedBuilder(
              animation: _countdownController ?? _timerAnimation,
              builder: (context, child) {
                final timeProgress =
                    (_countdownController?.value ?? 1.0).clamp(0.0, 1.0);
                return Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                  ),
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXS),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: MediaQuery.of(context).size.width *
                            timeProgress *
                            0.85,
                        height: 4,
                        decoration: BoxDecoration(
                          color: timeProgress > 0.5
                              ? const Color(0xFF10B981)
                              : timeProgress > 0.2
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFEF4444),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXS),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionContent() {
    final answers = List<String>.from(
      (currentQuestionData['answers'] as List<dynamic>? ?? const [])
          .map((answer) => answer.toString()),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 10), // Reduced from AppTheme.spaceSM
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category and difficulty badges
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4), // Reduced padding
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    AppTheme.primary.withValues(alpha: 0.2),
                    AppTheme.primaryLight.withValues(alpha: 0.2)
                  ]),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.category_rounded,
                        size: 14, color: AppTheme.primary), // Reduced icon size
                    const SizedBox(width: 4), // Reduced spacing
                    Text(
                      currentQuestionData['category'],
                      style: AppTheme.labelMedium.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8), // Reduced spacing
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4), // Reduced padding
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                ),
                child: Text(
                  ' pts',
                  style: AppTheme.labelMedium.copyWith(
                    color: const Color(0xFFF59E0B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6), // Reduced from AppTheme.spaceXS

          // Question card with enhanced design
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  offset: const Offset(0, 10),
                  blurRadius: 30,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(10), // Reduced from AppTheme.spaceSM
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.glassWhite,
                        AppTheme.glassWhite.withValues(alpha: 0.9),
                      ],
                    ),
                    border: Border.all(color: AppTheme.glassBorder),
                    borderRadius: BorderRadius.circular(12), // Reduced radius
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6), // Reduced from AppTheme.spaceSM
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.help_outline_rounded,
                              color: AppTheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 6), // Reduced from AppTheme.spaceSM
                          Text(
                            'Question $currentQuestion',
                            style: AppTheme.headlineMedium.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4), // Reduced from AppTheme.spaceXS
                      Text(
                        currentQuestionData['question'],
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.textPrimary,
                          height: 1.3, // Reduced line height
                          fontSize: 16, // Reduced font size
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6), // Reduced from AppTheme.spaceXS

          if (_isMultiplayer)
            ..._buildMultiplayerAnswerCards(answers)
          else
            ...List.generate(
              answers.length,
              (index) => _buildCreativeAnswerOption(index),
            ),
        ],
      ),
    );
  }

  Widget _buildCreativeAnswerOption(int index) {
    final isSelected = _singleSelectedAnswer == index;
    final letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

    final answers =
        (currentQuestionData['answers'] as List<dynamic>? ?? const [])
            .map((answer) => answer.toString())
            .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 6), // Reduced from AppTheme.spaceSM
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.diagonal3Values(
          isSelected ? 0.98 : 1.0,
          isSelected ? 0.98 : 1.0,
          1.0,
        ),
        child: GestureDetector(
          onTap: () {
            setState(() {
              _singleSelectedAnswer = index;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? AppTheme.primary.withValues(alpha: 0.3)
                      : Colors.black.withValues(alpha: 0.1),
                  offset: const Offset(0, 8),
                  blurRadius: isSelected ? 25 : 15,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(10), // Reduced from AppTheme.spaceSM
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isSelected
                          ? [
                              AppTheme.primary.withValues(alpha: 0.2),
                              AppTheme.primaryLight.withValues(alpha: 0.1),
                            ]
                          : [
                              AppTheme.glassWhite,
                              AppTheme.glassWhite.withValues(alpha: 0.8),
                            ],
                    ),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.5)
                          : AppTheme.glassBorder,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                  child: Row(
                    children: [
                      // Letter indicator
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 36, // Reduced from 44
                        height: 36, // Reduced from 44
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(colors: [
                                  AppTheme.primary,
                                  AppTheme.primaryLight
                                ])
                              : LinearGradient(colors: [
                                  AppTheme.primary.withValues(alpha: 0.1),
                                  AppTheme.primaryLight.withValues(alpha: 0.1)
                                ]),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? null
                              : Border.all(
                                  color:
                                      AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: Center(
                          child: Text(
                            index < letters.length
                                ? letters[index]
                                : String.fromCharCode(65 + index),
                            style: AppTheme.headlineSmall.copyWith(
                              color:
                                  isSelected ? Colors.white : AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8), // Reduced from AppTheme.spaceSM

                      // Answer text
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.textPrimary,
                            fontSize: 14, // Reduced from 16
                            height: 1.2, // Reduced from 1.4
                          ),
                          child: Text(answers[index]),
                        ),
                      ),

                      // Selection indicator
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: isSelected ? 24 : 0,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMultiplayerAnswerCards(List<String> answers) {
    return [
      // Player tabs
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            widget.players.length,
            (index) => _buildPlayerTab(widget.players[index], index),
          ),
        ),
      ),
      const SizedBox(height: AppTheme.spaceMD),
      // Selected player's answer options
      _buildPlayerAnswerCard(widget.players[_currentPlayerTabIndex], answers),
    ];
  }

  Widget _buildPlayerTab(String player, int index) {
    final isSelected = _currentPlayerTabIndex == index;
    final hasAnswered = _playerSelections[player] != null;

    return GestureDetector(
      onTap: () => setState(() => _currentPlayerTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: AppTheme.spaceXS),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primary,
                    AppTheme.primaryLight,
                  ],
                )
              : LinearGradient(
                  colors: [
                    AppTheme.glassWhite,
                    AppTheme.glassWhite.withValues(alpha: 0.85),
                  ],
                ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary.withValues(alpha: 0.5)
                : AppTheme.glassBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: isSelected
                  ? Colors.white.withValues(alpha: 0.3)
                  : AppTheme.primary.withValues(alpha: 0.12),
              child: Text(
                player.isNotEmpty ? player[0].toUpperCase() : '?',
                style: AppTheme.labelLarge.copyWith(
                  color: isSelected ? Colors.white : AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player,
                  style: AppTheme.titleSmall.copyWith(
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasAnswered)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 12,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.9)
                            : AppTheme.success,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'Answered',
                        style: AppTheme.bodySmall.copyWith(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : AppTheme.success,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerAnswerCard(String player, List<String> answers) {
    final selectedIndex = _playerSelections[player];
    final hasAnswered = selectedIndex != null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.12),
            offset: const Offset(0, 8),
            blurRadius: 22,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha: 0.85),
                ],
              ),
              border: Border.all(
                color: hasAnswered
                    ? AppTheme.primary.withValues(alpha: 0.4)
                    : AppTheme.glassBorder,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        player.isNotEmpty ? player[0].toUpperCase() : '?',
                        style: AppTheme.labelLarge.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: Text(
                        player,
                        style: AppTheme.titleSmall.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasAnswered)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceXS,
                          vertical: AppTheme.space2XS,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.successBg,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSM),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_rounded,
                                size: 16, color: AppTheme.success),
                            SizedBox(width: AppTheme.space2XS),
                            Text(
                              'Answered',
                              style: TextStyle(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6), // Reduced from AppTheme.spaceSM
                ...List.generate(
                  answers.length,
                  (index) => _buildPlayerAnswerOption(player, answers, index),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerAnswerOption(
      String player, List<String> answers, int index) {
    final letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
    final isSelected = _playerSelections[player] == index;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _playerSelections[player] = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? [
                      AppTheme.primary.withValues(alpha: 0.25),
                      AppTheme.primaryLight.withValues(alpha: 0.18),
                    ]
                  : [
                      AppTheme.glassWhite,
                      AppTheme.glassWhite.withValues(alpha: 0.75),
                    ],
            ),
            border: Border.all(
              color: isSelected
                  ? AppTheme.primary.withValues(alpha: 0.5)
                  : AppTheme.glassBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(AppTheme.spaceSM),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                        )
                      : LinearGradient(
                          colors: [
                            AppTheme.primary.withValues(alpha: 0.08),
                            AppTheme.primaryLight.withValues(alpha: 0.08),
                          ],
                        ),
                ),
                child: Center(
                  child: Text(
                    index < letters.length
                        ? letters[index]
                        : String.fromCharCode(65 + index),
                    style: AppTheme.labelLarge.copyWith(
                      color: isSelected ? Colors.white : AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(
                child: Text(
                  answers[index],
                  style: AppTheme.bodyLarge.copyWith(
                    color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded,
                    color: AppTheme.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionArea() {
    final answeredCount =
        _playerSelections.values.where((value) => value != null).length;
    final allAnswered = _isMultiplayer
        ? widget.players.isNotEmpty && answeredCount == widget.players.length
        : false;
    final hasSelection =
        _isMultiplayer ? allAnswered : _singleSelectedAnswer != null;
    final buttonLabel = hasSelection
        ? (_isMultiplayer ? 'Submit Answers' : 'Submit')
        : (_isMultiplayer ? 'Select for All' : 'Select');

    return Container(
      padding: const EdgeInsets.all(8), // Reduced from AppTheme.spaceSM
      child: Row(
        children: [
          Expanded(
            child: _isMultiplayer
                ? Row(
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSM,
                            vertical: AppTheme.spaceXS,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.infoBg,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLG),
                            border: Border.all(
                                color: AppTheme.info.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            '/ answered',
                            style: AppTheme.labelMedium.copyWith(
                              color: AppTheme.info,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSM),
                      Flexible(
                        fit: FlexFit.loose,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSM,
                            vertical: AppTheme.spaceXS,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.08),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLG),
                            border: Border.all(
                                color: AppTheme.primary.withValues(alpha: 0.2)),
                          ),
                          child: Text(
                            'Same question for everyone',
                            style: AppTheme.labelMedium.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      // Current score
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSM,
                            vertical: AppTheme.spaceXS),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF059669)]),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLG),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.3),
                              offset: const Offset(0, 4),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded,
                                color: Colors.white, size: 18),
                            const SizedBox(width: AppTheme.spaceXS),
                            Text(
                              '1,250',
                              style: AppTheme.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: AppTheme.spaceSM),

                      // Power-ups or hints
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSM,
                            vertical: AppTheme.spaceXS),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(
                              color: const Color(0xFF8B5CF6)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded,
                                color: Color(0xFF8B5CF6), size: 18),
                            const SizedBox(width: AppTheme.spaceXS),
                            Text(
                              'Hint',
                              style: AppTheme.labelMedium.copyWith(
                                color: const Color(0xFF8B5CF6),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(width: AppTheme.spaceSM),

          // Submit button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: hasSelection ? (_isMultiplayer ? 200 : 160) : 140,
            height: 56,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                gradient: hasSelection
                    ? const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight])
                    : LinearGradient(colors: [
                        AppTheme.textLight.withValues(alpha: 0.5),
                        AppTheme.textLight.withValues(alpha: 0.3)
                      ]),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                boxShadow: hasSelection
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.4),
                          offset: const Offset(0, 8),
                          blurRadius: 20,
                        ),
                      ]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  onTap: hasSelection ? _submitAnswer : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceSM),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: hasSelection
                              ? const Icon(Icons.send_rounded,
                                  color: Colors.white, size: 20)
                              : const Icon(Icons.radio_button_unchecked,
                                  color: Colors.white54, size: 20),
                        ),
                        const SizedBox(width: AppTheme.spaceSM),
                        Flexible(
                          child: Text(
                            buttonLabel,
                            style: AppTheme.labelLarge.copyWith(
                              color: hasSelection ? Colors.white : Colors.white54,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
