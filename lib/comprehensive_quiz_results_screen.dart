import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'design_system.dart';
import 'enhanced_quiz_screen.dart';

class ComprehensiveQuizResultsScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final List<bool> answeredCorrectly;
  final List<String> userAnswers;
  final List<QuizQuestion> questions;

  const ComprehensiveQuizResultsScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.answeredCorrectly,
    required this.userAnswers,
    required this.questions,
  });

  @override
  State<ComprehensiveQuizResultsScreen> createState() =>
      _ComprehensiveQuizResultsScreenState();
}

class _ComprehensiveQuizResultsScreenState
    extends State<ComprehensiveQuizResultsScreen>
    with TickerProviderStateMixin {
  late AnimationController _celebrationController;
  late AnimationController _scoreController;
  late AnimationController _confettiController;
  late AnimationController _trophyController;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _scoreAnimation;
  late Animation<double> _confettiAnimation;
  late Animation<double> _trophyAnimation;

  @override
  void initState() {
    super.initState();

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _trophyController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _celebrationAnimation = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );

    _scoreAnimation = CurvedAnimation(
      parent: _scoreController,
      curve: Curves.easeOut,
    );

    _confettiAnimation = CurvedAnimation(
      parent: _confettiController,
      curve: Curves.easeOut,
    );

    _trophyAnimation = CurvedAnimation(
      parent: _trophyController,
      curve: Curves.bounceOut,
    );

    // Start animations with staggered timing
    Future.delayed(const Duration(milliseconds: 300), () {
      _confettiController.forward();
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      _celebrationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      _trophyController.forward();
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      _scoreController.forward();
    });
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _scoreController.dispose();
    _confettiController.dispose();
    _trophyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Stack(
        children: [
          // Background with gradient
          Container(
            decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
            child: Container(
              decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
              child: SafeArea(
                child: Column(
                  children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.popUntil(
                            context, (route) => route.isFirst),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Winner',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Congratulations section
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          // Congratulations text
                          AnimatedBuilder(
                            animation: _celebrationAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _celebrationAnimation.value,
                                child: const Text(
                                  'Congratulations!',
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // Golden Trophy with Winner Avatar
                          AnimatedBuilder(
                            animation: _trophyAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _trophyAnimation.value,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Golden Trophy Base
                                    Container(
                                      width: 160,
                                      height: 160,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const RadialGradient(
                                          colors: [
                                            Color(0xFFFFD700), // Gold
                                            Color(0xFFB8860B), // Dark gold
                                            Color(0xFFFFD700), // Gold
                                          ],
                                          stops: [0.0, 0.7, 1.0],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.amber.withValues(alpha: 0.6),
                                            blurRadius: 20,
                                            spreadRadius: 5,
                                          ),
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.3),
                                            blurRadius: 15,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Trophy cup design
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: const LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Color(0xFFFFE55C),
                                                  Color(0xFFFFD700),
                                                  Color(0xFFB8860B),
                                                ],
                                              ),
                                              border: Border.all(
                                                color: const Color(0xFFB8860B),
                                                width: 3,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.emoji_events_rounded,
                                              color: Colors.white,
                                              size: 50,
                                            ),
                                          ),
                                          // Winner avatar overlay with real image
                                          Positioned(
                                            bottom: 10,
                                            child: Container(
                                              width: 70,
                                              height: 70,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 4,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.3),
                                                    blurRadius: 12,
                                                    offset: const Offset(0, 6),
                                                  ),
                                                  BoxShadow(
                                                    color: Colors.amber.withValues(alpha: 0.4),
                                                    blurRadius: 8,
                                                    spreadRadius: 2,
                                                  ),
                                                ],
                                              ),
                                              child: ClipOval(
                                                child: _buildWinnerAvatar('Pamila Morris'),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Rotating golden ring
                                    AnimatedBuilder(
                                      animation: _confettiController,
                                      builder: (context, child) {
                                        return Transform.rotate(
                                          angle: _confettiAnimation.value * 2 * math.pi,
                                          child: Container(
                                            width: 180,
                                            height: 180,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.amber.withValues(alpha:0.5),
                                                width: 2,
                                              ),
                                            ),
                                            child: Stack(
                                              children: List.generate(8, (index) {
                                                final angle = (index * 45) * math.pi / 180;
                                                return Positioned(
                                                  left: 90 + 80 * math.cos(angle) - 6,
                                                  top: 90 + 80 * math.sin(angle) - 6,
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration: const BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Colors.amber,
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 16),

                          // Name
                          const Text(
                            'Pamila Morris',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Enhanced Winner badge with golden effect
                          AnimatedBuilder(
                            animation: _celebrationAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 0.8 + (_celebrationAnimation.value * 0.2),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 32, vertical: 12),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFD700),
                                        Color(0xFFFFE55C),
                                        Color(0xFFFFD700),
                                      ],
                                      stops: [0.0, 0.5, 1.0],
                                    ),
                                    borderRadius: BorderRadius.circular(25),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.amber.withValues(alpha: 0.6),
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      ),
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Left stars
                                      ...List.generate(3, (index) => 
                                        Padding(
                                          padding: const EdgeInsets.only(right: 4),
                                          child: Icon(
                                            Icons.star,
                                            color: Colors.white,
                                            size: 18,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withValues(alpha:0.3),
                                                offset: const Offset(1, 1),
                                                blurRadius: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Crown icon
                                      const Icon(
                                        Icons.workspace_premium,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      // Winner text
                                      Text(
                                        'CHAMPION!',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withValues(alpha: 0.3),
                                              offset: const Offset(1, 1),
                                              blurRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Trophy icon
                                      const Icon(
                                        Icons.emoji_events,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      // Right stars
                                      ...List.generate(3, (index) => 
                                        Padding(
                                          padding: const EdgeInsets.only(left: 4),
                                          child: Icon(
                                            Icons.star,
                                            color: Colors.white,
                                            size: 18,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withValues(alpha:0.3),
                                                offset: const Offset(1, 1),
                                                blurRadius: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // Score details
                          AnimatedBuilder(
                            animation: _scoreAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _scoreAnimation.value,
                                child: Column(
                                  children: [
                                    Text(
                                      '${widget.score} Correct answers',
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${widget.totalQuestions} Total Questions',
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${widget.totalQuestions} Questions attempted',
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // Leaderboard
                          _buildLeaderboard(),
                        ],
                      ),
                    ),
                  ),
                ),

                // Action buttons
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Home button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.popUntil(
                                context, (route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            foregroundColor: AppTheme.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Home',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Start new game button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EnhancedQuizScreen(
                                  quizTitle: 'Tech Quiz',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Start New Game',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
          // Confetti overlay
          AnimatedBuilder(
            animation: _confettiAnimation,
            builder: (context, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return Opacity(
                    opacity: _confettiAnimation.value,
                    child: CustomPaint(
                      painter: ConfettiPainter(_confettiAnimation.value),
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboard() {
    // Sample leaderboard data matching your screenshot
    final leaderboardData = [
      {'name': 'James', 'total': 10, 'correct': 10, 'rank': 1, 'points': 02},
      {'name': 'Andru', 'total': 10, 'correct': 6, 'rank': 2, 'points': 02},
      {'name': 'Michael', 'total': 10, 'correct': 4, 'rank': 3, 'points': 02},
      {'name': 'Rachel', 'total': 10, 'correct': 5, 'rank': 4, 'points': 02},
      {'name': 'Lee', 'total': 10, 'correct': 8, 'rank': 5, 'points': 02},
      {'name': 'Jame', 'total': 10, 'correct': 8, 'rank': 6, 'points': 02},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF4A5568), // Dark blue-grey from your screenshot
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    'Rank',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Players',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Total',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Right\nAnswer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'points',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Leaderboard items
          ...leaderboardData
              .map((player) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Rank with trophy icon
                        Expanded(
                          flex: 1,
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      _getRankColor(player['rank'] as int),
                                      _getRankColor(player['rank'] as int)
                                          .withValues(alpha: 0.7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getRankColor(player['rank'] as int)
                                          .withValues(alpha:0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (player['rank'] as int <= 3)
                                      Icon(
                                        Icons.emoji_events,
                                        color: Colors.white,
                                        size: 18,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withValues(alpha:0.3),
                                            offset: const Offset(1, 1),
                                            blurRadius: 2,
                                          ),
                                        ],
                                      )
                                    else
                                      Text(
                                        '${player['rank']}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    if (player['rank'] as int == 1)
                                      Positioned(
                                        top: -2,
                                        child: Icon(
                                          Icons.star,
                                          color: Colors.yellow[300],
                                          size: 12,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Player name with real avatar
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              // Player avatar with real image
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: player['rank'] as int <= 3 
                                        ? _getRankColor(player['rank'] as int)
                                        : Colors.white.withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    if (player['rank'] as int <= 3)
                                      BoxShadow(
                                        color: _getRankColor(player['rank'] as int).withValues(alpha: 0.4),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: _buildPlayerAvatar(player['name'] as String),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Player name
                              Expanded(
                                child: Text(
                                  player['name'] as String,
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: player['rank'] as int <= 3 
                                        ? FontWeight.bold 
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Total questions
                        Expanded(
                          flex: 1,
                          child: Text(
                            '${player['total']}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Correct answers
                        Expanded(
                          flex: 1,
                          child: Text(
                            '${player['correct']}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Points badge
                        Expanded(
                          flex: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  player['points'].toString().padLeft(2, '0'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      case 4:
        return Colors.blue;
      case 5:
        return Colors.green;
      case 6:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getPlayerColor(String name) {
    final colors = [
      const Color(0xFF6366F1),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFFEF4444),
      const Color(0xFFF59E0B),
      const Color(0xFF10B981),
    ];
    return colors[name.hashCode % colors.length];
  }

  Widget _buildWinnerAvatar(String name) {
    // Try to load network image first, fallback to generated avatar
    return Image.network(
      _getAvatarUrl(name),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildGeneratedAvatar(name, 70);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildGeneratedAvatar(name, 70);
      },
    );
  }

  Widget _buildPlayerAvatar(String name) {
    // Try to load network image first, fallback to generated avatar
    return Image.network(
      _getAvatarUrl(name),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildGeneratedAvatar(name, 32);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildGeneratedAvatar(name, 32);
      },
    );
  }

  Widget _buildGeneratedAvatar(String name, double size) {
    final colors = _getPlayerColor(name);
    final initials = _getInitials(name);
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors,
            colors.withValues(alpha:0.8),
          ],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.3),
                offset: const Offset(1, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    List<String> nameParts = name.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty) {
      return nameParts[0].substring(0, math.min(2, nameParts[0].length)).toUpperCase();
    }
    return 'U';
  }

  String _getAvatarUrl(String name) {
    // Using a service that generates realistic avatars based on name
    // You can replace this with your own avatar service or local assets
    final seed = name.toLowerCase().replaceAll(' ', '');
    return 'https://api.dicebear.com/7.x/avataaars/png?seed=$seed&backgroundColor=transparent&size=200';
  }
}

class ConfettiPainter extends CustomPainter {
  final double animationValue;
  final List<ConfettiParticle> particles = [];

  ConfettiPainter(this.animationValue) {
    // Generate confetti particles
    for (int i = 0; i < 50; i++) {
      particles.add(ConfettiParticle(
        x: math.Random().nextDouble(),
        y: math.Random().nextDouble() * 0.3, // Start from top
        color: _getRandomColor(),
        size: math.Random().nextDouble() * 8 + 4,
        rotation: math.Random().nextDouble() * 2 * math.pi,
        speed: math.Random().nextDouble() * 0.5 + 0.3,
      ));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final particle in particles) {
      final currentY = particle.y + (animationValue * particle.speed);
      final currentX = particle.x + (math.sin(currentY * 4) * 0.1);
      
      if (currentY > 1.2) continue; // Don't draw particles that are off screen

      paint.color = particle.color.withValues(alpha: 1.0 - (currentY / 1.2));
      
      canvas.save();
      canvas.translate(
        currentX * size.width,
        currentY * size.height,
      );
      canvas.rotate(particle.rotation + (animationValue * 4));
      
      // Draw confetti as small rectangles
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size * 0.6,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

  Color _getRandomColor() {
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFF6B6B), // Red
      const Color(0xFF4ECDC4), // Teal
      const Color(0xFF45B7D1), // Blue
      const Color(0xFF96CEB4), // Green
      const Color(0xFFFECA57), // Yellow
      const Color(0xFFFF9FF3), // Pink
      const Color(0xFF54A0FF), // Light blue
    ];
    return colors[math.Random().nextInt(colors.length)];
  }
}

class ConfettiParticle {
  final double x;
  final double y;
  final Color color;
  final double size;
  final double rotation;
  final double speed;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.rotation,
    required this.speed,
  });
}
