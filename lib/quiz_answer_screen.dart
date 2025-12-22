import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'design_system.dart';

class QuizAnswerScreen extends StatefulWidget {
  final String question;
  final List<String> answers;
  final int correctAnswer;
  final int? selectedAnswer;
  final String explanation;
  final int points;
  final bool isCorrect;
  final int currentQuestion;
  final int totalQuestions;
  final VoidCallback onNext;

  const QuizAnswerScreen({
    super.key,
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.selectedAnswer,
    required this.explanation,
    required this.points,
    required this.isCorrect,
    required this.currentQuestion,
    required this.totalQuestions,
    required this.onNext,
  });

  @override
  State<QuizAnswerScreen> createState() => _QuizAnswerScreenState();
}

class _QuizAnswerScreenState extends State<QuizAnswerScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealController;
  late AnimationController _celebrationController;
  late AnimationController _pulseController;
  late Animation<double> _revealAnimation;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _revealController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _revealAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.elasticOut,
    );

    _celebrationAnimation = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.easeInOut,
    );

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _revealController.forward();
    if (widget.isCorrect) {
      _celebrationController.forward();
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    _celebrationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Stack(
          children: [
            // Floating celebration elements
            if (widget.isCorrect) ..._buildCelebrationElements(),
            
            SafeArea(
              child: AnimatedBuilder(
                animation: _revealAnimation,
                builder: (context, child) {
                  return Column(
                    children: [
                      // Header
                      Transform.translate(
                        offset: Offset(0, -30 * (1 - _revealAnimation.value)),
                        child: Opacity(
                          opacity: _revealAnimation.value.clamp(0.0, 1.0),
                          child: _buildHeader(),
                        ),
                      ),

                      const SizedBox(height: AppTheme.spaceSM),

                      // Result indicator
                      Transform.scale(
                        scale: 0.5 + (0.5 * _revealAnimation.value),
                        child: Opacity(
                          opacity: _revealAnimation.value.clamp(0.0, 1.0),
                          child: _buildResultIndicator(),
                        ),
                      ),

                      const SizedBox(height: AppTheme.spaceSM),

                      // Question and answers
                      Expanded(
                        child: Transform.translate(
                          offset: Offset(0, 50 * (1 - _revealAnimation.value)),
                          child: Opacity(
                            opacity: _revealAnimation.value.clamp(0.0, 1.0),
                            child: _buildQuestionAndAnswers(),
                          ),
                        ),
                      ),

                      // Bottom action
                      Transform.translate(
                        offset: Offset(0, 30 * (1 - _revealAnimation.value)),
                        child: Opacity(
                          opacity: _revealAnimation.value.clamp(0.0, 1.0),
                          child: _buildBottomAction(),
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

  List<Widget> _buildCelebrationElements() {
    return List.generate(12, (index) {
      return AnimatedBuilder(
        animation: _celebrationAnimation,
        builder: (context, child) {
          final progress = _celebrationAnimation.value;
          final angle = (index * 30.0) * (math.pi / 180);
          final radius = 150 * progress;
          final x = math.cos(angle) * radius;
          final y = math.sin(angle) * radius;

          return Positioned(
            left: MediaQuery.of(context).size.width / 2 + x - 15,
            top: MediaQuery.of(context).size.height / 2 + y - 15,
            child: Opacity(
              opacity: (1 - progress).clamp(0.0, 1.0),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFFD700).withValues(alpha: 0.8),
                      const Color(0xFFFFB347).withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: const Center(
                  child: Text('⭐', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Row(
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
          Text(
            'Question ${widget.currentQuestion} of ${widget.totalQuestions}',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: widget.isCorrect
                  ? const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)])
                  : const LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFDC2626)]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (widget.isCorrect
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444))
                      .withValues(alpha: 0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(
              widget.isCorrect ? Icons.check_rounded : Icons.close_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultIndicator() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final pulseValue = widget.isCorrect 
            ? 1 + (0.1 * math.sin(_pulseAnimation.value * 2 * math.pi))
            : 1.0;
        
        return Transform.scale(
          scale: pulseValue,
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceLG),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: widget.isCorrect
                  ? const LinearGradient(colors: [
                      Color(0xFF10B981),
                      Color(0xFF059669),
                      Color(0xFF047857),
                    ])
                  : const LinearGradient(colors: [
                      Color(0xFFEF4444),
                      Color(0xFFDC2626),
                      Color(0xFFB91C1C),
                    ]),
              boxShadow: [
                BoxShadow(
                  color: (widget.isCorrect
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444))
                      .withValues(alpha: 0.4),
                  offset: const Offset(0, 10),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.isCorrect 
                      ? Icons.celebration_rounded 
                      : Icons.sentiment_dissatisfied_rounded,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: AppTheme.spaceXS),
                Text(
                  widget.isCorrect ? 'Correct!' : 'Wrong!',
                  style: AppTheme.headlineLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXS),
                Text(
                  widget.isCorrect 
                      ? '+${widget.points} points'
                      : '0 points',
                  style: AppTheme.headlineSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionAndAnswers() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: AppTheme.card3DGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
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
                    const SizedBox(width: AppTheme.spaceSM),
                    Text(
                      'Question',
                      style: AppTheme.headlineMedium.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXS),
                Text(
                  widget.question,
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textPrimary,
                    height: 1.5,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceSM),

          // Answer options
          ...List.generate(widget.answers.length, (index) {
            return _buildAnswerOption(index);
          }),

          const SizedBox(height: AppTheme.spaceSM),

          // Explanation is now shown in a popup dialog
        ],
      ),
    );
  }

  Widget _buildAnswerOption(int index) {
    final letters = ['A', 'B', 'C', 'D'];
    final isCorrect = index == widget.correctAnswer;
    final wasSelected = index == widget.selectedAnswer;
    final isWrongSelection = wasSelected && !isCorrect;

    Color borderColor = AppTheme.glassBorder;
    Color backgroundColor = AppTheme.glassWhite.withValues(alpha: 0.8);
    Color textColor = AppTheme.textPrimary;

    if (isCorrect) {
      borderColor = const Color(0xFF10B981);
      backgroundColor = const Color(0xFF10B981).withValues(alpha: 0.1);
      textColor = const Color(0xFF047857);
    } else if (isWrongSelection) {
      borderColor = const Color(0xFFEF4444);
      backgroundColor = const Color(0xFFEF4444).withValues(alpha: 0.1);
      textColor = const Color(0xFFB91C1C);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: isCorrect || isWrongSelection
            ? [
                BoxShadow(
                  color: (isCorrect 
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444)).withValues(alpha: 0.2),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                ),
              ]
            : AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          // Letter indicator
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCorrect 
                  ? const Color(0xFF10B981)
                  : isWrongSelection 
                      ? const Color(0xFFEF4444)
                      : AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                letters[index],
                style: AppTheme.headlineSmall.copyWith(
                  color: isCorrect || isWrongSelection 
                      ? Colors.white 
                      : AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: AppTheme.spaceSM),

          // Answer text
          Expanded(
            child: Text(
              widget.answers[index],
              style: AppTheme.bodyLarge.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Result icon
          if (isCorrect)
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF10B981),
              size: 24,
            )
          else if (isWrongSelection)
            const Icon(
              Icons.cancel_rounded,
              color: Color(0xFFEF4444),
              size: 24,
            ),
        ],
      ),
    );
  }

  void _showExplanationDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha: 0.95),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  offset: const Offset(0, 10),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.1),
                        AppTheme.primaryLight.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.radiusXL),
                      topRight: Radius.circular(AppTheme.radiusXL),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceSM),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lightbulb_rounded,
                          color: AppTheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSM),
                      Expanded(
                        child: Text(
                          'Explanation',
                          style: AppTheme.headlineMedium.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppTheme.textSecondary,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Text(
                      widget.explanation,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
                
                // Footer
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Got it!',
                        style: AppTheme.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Column(
        children: [
          // Explanation button (if explanation is available)
          if (widget.explanation.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.card3DGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  boxShadow: AppTheme.shadowMedium,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                    onTap: () {
                      _showExplanationDialog();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline_rounded,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Text(
                            'Show Explanation',
                            style: AppTheme.headlineSmall.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: AppTheme.spaceXS),
          ],
          
          // Next/Results button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight]
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.4),
                    offset: const Offset(0, 8),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  onTap: widget.onNext,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.currentQuestion == widget.totalQuestions
                              ? 'View Results'
                              : 'Next Question',
                          style: AppTheme.headlineSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceXS),
                        Icon(
                          widget.currentQuestion == widget.totalQuestions
                              ? Icons.flag_rounded
                              : Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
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