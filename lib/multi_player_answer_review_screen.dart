import 'dart:ui';

import 'package:flutter/material.dart';

import 'design_system.dart';

class PlayerAnswerResult {
  final String name;
  final int? selectedIndex; // For single-select
  final List<int>? selectedIndices; // For multi-select
  final bool isCorrect;
  final int pointsAwarded;

  const PlayerAnswerResult({
    required this.name,
    this.selectedIndex,
    this.selectedIndices,
    required this.isCorrect,
    required this.pointsAwarded,
  });
  
  bool get isMultiSelect => selectedIndices != null;
}

class MultiPlayerAnswerReviewScreen extends StatefulWidget {
  final String question;
  final List<String> answers;
  final int? correctAnswer; // For single-select
  final List<int>? correctAnswers; // For multi-select
  final String explanation;
  final List<String>? answerExplanations; // Explanation for EACH answer option
  final int basePoints;
  final int timeBonus;
  final int currentQuestion;
  final int totalQuestions;
  final List<PlayerAnswerResult> results;
  final VoidCallback onNext;
  final bool isMultiSelect;

  const MultiPlayerAnswerReviewScreen({
    super.key,
    required this.question,
    required this.answers,
    this.correctAnswer,
    this.correctAnswers,
    required this.explanation,
    this.answerExplanations,
    required this.basePoints,
    required this.timeBonus,
    required this.currentQuestion,
    required this.totalQuestions,
    required this.results,
    required this.onNext,
    this.isMultiSelect = false,
  });

  @override
  State<MultiPlayerAnswerReviewScreen> createState() => _MultiPlayerAnswerReviewScreenState();
}

class _MultiPlayerAnswerReviewScreenState extends State<MultiPlayerAnswerReviewScreen> {
  int? _expandedAnswerIndex; // Track which answer's explanation is shown

  int get _totalPoints => widget.basePoints + widget.timeBonus;

  bool get _hasMainExplanation => widget.explanation.trim().isNotEmpty;
  
  bool _isCorrectAnswer(int index) {
    if (widget.isMultiSelect) {
      return widget.correctAnswers?.contains(index) ?? false;
    }
    return index == widget.correctAnswer;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: AppTheme.spaceSM),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMD,
                    vertical: AppTheme.spaceSM,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildQuestionCard(),
                      const SizedBox(height: AppTheme.spaceSM),
                      _buildAnswersWithPlayersGrid(),
                      if (_hasMainExplanation) ...[
                        const SizedBox(height: AppTheme.spaceSM),
                        _buildExplanationCard(),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      ),
                    ),
                    onPressed: widget.onNext,
                    child: Text(
                      widget.currentQuestion >= widget.totalQuestions
                          ? 'Finish Quiz'
                          : 'Next Question',
                      style: AppTheme.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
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
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Review Answers',
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Question ${widget.currentQuestion} of ${widget.totalQuestions}',
                  style: AppTheme.labelMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border:
                  Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: Text(
              '+$_totalPoints pts',
              style: AppTheme.labelMedium.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.12),
            offset: const Offset(0, 10),
            blurRadius: 28,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha: 0.85),
                ],
              ),
              border: Border.all(color: AppTheme.glassBorder),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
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
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: Text(
                        widget.question,
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswersWithPlayersGrid() {
    const letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(widget.answers.length, (index) {
        final isCorrect = _isCorrectAnswer(index);
        final answerLabel = index < letters.length
            ? letters[index]
            : String.fromCharCode(65 + index);
        
        // Get players who selected this answer
        final playersWhoSelected = widget.results.where((result) {
          if (widget.isMultiSelect) {
            return result.selectedIndices?.contains(index) ?? false;
          } else {
            return result.selectedIndex == index;
          }
        }).toList();
        
        // Check if there's an explanation for this specific answer
        final hasAnswerExplanation = widget.answerExplanations != null &&
            index < widget.answerExplanations!.length &&
            widget.answerExplanations![index].trim().isNotEmpty;
        
        final isExpanded = _expandedAnswerIndex == index;

        return Container(
          margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
          decoration: BoxDecoration(
            color: isCorrect
                ? AppTheme.successBg
                : Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(
              color: isCorrect
                  ? AppTheme.success.withValues(alpha: 0.4)
                  : AppTheme.glassBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primary.withValues(alpha: 0.15),
                            AppTheme.primaryLight.withValues(alpha: 0.15),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          answerLabel,
                          style: AppTheme.labelLarge.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: Text(
                        widget.answers[index],
                        style: AppTheme.bodyMedium.copyWith(
                          color: isCorrect
                              ? AppTheme.success
                              : AppTheme.textPrimary,
                          fontWeight:
                              isCorrect ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (isCorrect)
                      const Icon(Icons.check_circle_rounded,
                          color: AppTheme.success, size: 20),
                    if (hasAnswerExplanation)
                      IconButton(
                        icon: Icon(
                          isExpanded
                              ? Icons.expand_less_rounded
                              : Icons.info_outline_rounded,
                          color: AppTheme.info,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _expandedAnswerIndex =
                                isExpanded ? null : index;
                          });
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
              
              // Show players who selected this answer
              if (playersWhoSelected.isNotEmpty)
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceSM,
                    0,
                    AppTheme.spaceSM,
                    AppTheme.spaceSM,
                  ),
                  child: Wrap(
                    spacing: AppTheme.spaceXS,
                    runSpacing: AppTheme.spaceXS,
                    children: playersWhoSelected.map((result) {
                      final color = result.isCorrect ? AppTheme.success : AppTheme.error;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceXS,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                          border: Border.all(
                            color: color.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              result.isCorrect
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                              color: color,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              result.name,
                              style: AppTheme.labelSmall.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              
              // Show explanation for this answer if expanded
              if (isExpanded && hasAnswerExplanation)
                Container(
                  margin: const EdgeInsets.fromLTRB(
                    AppTheme.spaceSM,
                    0,
                    AppTheme.spaceSM,
                    AppTheme.spaceSM,
                  ),
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: AppTheme.infoBg,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(
                      color: AppTheme.info.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppTheme.info,
                        size: 16,
                      ),
                      const SizedBox(width: AppTheme.spaceXS),
                      Expanded(
                        child: Text(
                          widget.answerExplanations![index],
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildExplanationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.infoBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                color: AppTheme.info, size: 20),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Text(
              widget.explanation,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
