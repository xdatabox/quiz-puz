// Core Flutter framework and Material Design components
import 'package:flutter/material.dart';
// Timer functionality for quiz countdown and interactions
import 'dart:async';
// App-wide design system and theming
import 'design_system.dart';
// Results screen for quiz completion
import 'multi_player_quiz_results_screen.dart';
import 'quiz_leaderboard_screen.dart';

/// Enumeration of different question types supported by the quiz system
enum QuestionType { multipleChoice, yesNo, textInput, slider }

/// Data model representing a quiz question with different interaction types
/// Supports multiple choice, yes/no, text input, and slider questions
class QuizQuestion {
  final String question;           // The question text to display
  final QuestionType type;         // Type of question (multiple choice, etc.)
  final List<String>? options;     // Answer options for multiple choice questions
  final String? correctAnswer;     // Correct answer for validation
  final String explanation;        // Explanation shown after answering
  final double? minValue;          // Minimum value for slider questions
  final double? maxValue;          // Maximum value for slider questions

  QuizQuestion({
    required this.question,
    required this.type,
    this.options,
    this.correctAnswer,
    required this.explanation,
    this.minValue,
    this.maxValue,
  });
}

/// Enhanced quiz screen with advanced question types and interactions
/// Supports multiple question formats with smooth animations and progress tracking
/// Features timer functionality, scoring system, and results integration
class EnhancedQuizScreen extends StatefulWidget {
  final String quizTitle;  // Title of the current quiz session
  final bool isUnlimitedTime; // Whether timer is disabled
  
  const EnhancedQuizScreen({
    super.key,
    required this.quizTitle,
    this.isUnlimitedTime = false,
  });

  @override
  State<EnhancedQuizScreen> createState() => _EnhancedQuizScreenState();
}

class _EnhancedQuizScreenState extends State<EnhancedQuizScreen> 
    with TickerProviderStateMixin {
  int currentQuestionIndex = 0;
  int totalQuestions = 20;
  int timeRemaining = 30; // seconds per question
  Timer? _timer;
  String? selectedAnswer;
  final TextEditingController _textController = TextEditingController();
  double sliderValue = 50.0;
  
  late AnimationController _progressController;
  late AnimationController _timerController;
  late AnimationController _questionController;
  late AnimationController _countdownController; // Drives countdown reliably
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  
  int score = 0;
  List<bool> answeredCorrectly = [];
  List<String> userAnswers = [];
  
  // Sample quiz data with different question types
  final List<QuizQuestion> questions = [
    QuizQuestion(
      question: "It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout?",
      type: QuestionType.multipleChoice,
      options: ["Yes", "No", "Sometimes", "Always"],
      correctAnswer: "Yes",
      explanation: "This is the correct explanation for the answer.",
    ),
    QuizQuestion(
      question: "Flutter is a cross-platform mobile development framework created by Google?",
      type: QuestionType.yesNo,
      correctAnswer: "Yes",
      explanation: "Flutter is indeed a cross-platform framework developed by Google.",
    ),
    QuizQuestion(
      question: "What is the capital of France? Please provide your answer in the text box below.",
      type: QuestionType.textInput,
      correctAnswer: "Paris",
      explanation: "Paris is the capital and largest city of France.",
    ),
    QuizQuestion(
      question: "Rate your programming experience from 0 to 100",
      type: QuestionType.slider,
      correctAnswer: "75",
      explanation: "Experience varies by individual.",
      minValue: 0,
      maxValue: 100,
    ),
    // Add more questions as needed
  ];

  @override
  void initState() {
    super.initState();
    
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
    
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );
    
    _pulseAnimation = CurvedAnimation(
      parent: _timerController,
      curve: Curves.easeInOut,
    );

    // Countdown controller: 1.0 -> 0.0 over 30s
    _countdownController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
      value: 1.0,
    );
    _countdownController.addListener(() {
      if (!mounted) return;
      final int remaining = (30 * _countdownController.value).ceil();
      if (remaining != timeRemaining) {
        setState(() {
          timeRemaining = remaining;
        });
      }
    });
    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && !widget.isUnlimitedTime) {
        _nextQuestion();
      }
    });
    
    _startTimer();
    _progressController.forward();
    _questionController.forward();
    
    // Initialize answered lists as growable lists
    answeredCorrectly = <bool>[];
    userAnswers = <String>[];
  }

  void _startTimer() {
    if (widget.isUnlimitedTime) {
      // Don't start timer if unlimited time is enabled
      return;
    }
    // Animation-driven countdown
    timeRemaining = 30;
    _timer?.cancel();
    _countdownController.stop();
    _countdownController.duration = const Duration(seconds: 30);
    _countdownController.reverse(from: 1.0);
  }

  void _submitAnswer() {
    final currentQuestion = questions[currentQuestionIndex];
    String userAnswer = '';
    bool isCorrect = false;
    
    // Handle different question types
    if (currentQuestion.type == QuestionType.textInput) {
      userAnswer = _textController.text.trim();
      if (userAnswer.isNotEmpty) {
        isCorrect = userAnswer.toLowerCase() == currentQuestion.correctAnswer?.toLowerCase();
      }
    } else if (currentQuestion.type == QuestionType.slider) {
      userAnswer = sliderValue.round().toString();
      isCorrect = true; // For slider, we can consider any answer as correct or implement range logic
    } else {
      // Multiple choice or yes/no
      userAnswer = selectedAnswer ?? '';
      if (userAnswer.isNotEmpty) {
        isCorrect = userAnswer == currentQuestion.correctAnswer;
      }
    }
    
    // Only proceed if we have an answer
    if (userAnswer.isNotEmpty) {
      if (isCorrect) {
        score++;
      }
      
      // Add the answer result to our tracking lists
      answeredCorrectly.add(isCorrect);
      userAnswers.add(userAnswer);
      
      _showAnswerDialog(isCorrect);
    }
  }

  void _showAnswerDialog(bool isCorrect) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        content: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: isCorrect ? 
              const LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)]) :
              const LinearGradient(colors: [Color(0xFFFF5722), Color(0xFFFF9800)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                size: 48,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              Text(
                isCorrect ? 'Correct!' : 'Incorrect!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                questions[currentQuestionIndex].explanation,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _nextQuestion();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: isCorrect ? Colors.green : Colors.red,
                ),
                child: const Text('Next Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _nextQuestion() {
    _timer?.cancel();
    _countdownController.stop();
    
    // Reset for next question
    selectedAnswer = null;
    _textController.clear();
    sliderValue = 50.0;
    
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
      if (!widget.isUnlimitedTime) {
        _startTimer();
      }
      _questionController.reset();
      _questionController.forward();
    } else {
      _showResultsScreen();
    }
  }

  void _showResultsScreen() {
    // Create player data for leaderboard
    final List<Map<String, dynamic>> players = [
      {
        'name': 'You',
        'score': score,
        'totalQuestions': questions.length,
        'correctAnswers': score,
        'answers': userAnswers.asMap().entries.map((entry) => {
          'answer': entry.value,
          'isCorrect': entry.key < answeredCorrectly.length ? answeredCorrectly[entry.key] : false,
        }).toList(),
        'answeredCorrectly': answeredCorrectly,
        'isCurrentUser': true,
      },
    ];

    // Create questions data with correct answers and explanations
    final List<Map<String, dynamic>> questionsData = questions.asMap().entries.map((entry) {
      int index = entry.key;
      QuizQuestion question = entry.value;
      return {
        'question': question.question,
        'correctAnswer': question.correctAnswer,
        'explanation': question.explanation,
        'userAnswer': index < userAnswers.length ? userAnswers[index] : '',
        'isCorrect': index < answeredCorrectly.length ? answeredCorrectly[index] : false,
        'options': question.options,
        'points': 10, // Default points per question
      };
    }).toList();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizLeaderboardScreen(
          quizTitle: widget.quizTitle,
          players: players,
          questions: questionsData,
          onContinue: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => MultiPlayerQuizResultsScreen(
                  quizTitle: widget.quizTitle,
                  category: 'General Knowledge',
                  difficulty: 'Medium',
                  totalQuestions: questions.length,
                  playerResults: [
                    {
                      'name': 'You',
                      'score': score * 10, // Convert to points (10 points per correct answer)
                      'correctAnswers': answeredCorrectly.where((correct) => correct).length,
                      'position': 1,
                    },
                    // For "Get to know" game type, only show one invited player (total 2)
                    if (widget.quizTitle.toLowerCase().contains('get to know') || 
                        widget.quizTitle.toLowerCase().contains('get-to-know')) ...[
                      {
                        'name': 'Invited Player',
                        'score': (score - 1) * 10,
                        'correctAnswers': answeredCorrectly.where((correct) => correct).length - 1,
                        'position': 2,
                      },
                    ] else ...[
                      // For other game types, show multiple competitors
                      {
                        'name': 'Player 2',
                        'score': (score - 1) * 10,
                        'correctAnswers': answeredCorrectly.where((correct) => correct).length - 1,
                        'position': 2,
                      },
                      {
                        'name': 'Player 3',
                        'score': (score - 2) * 10,
                        'correctAnswers': answeredCorrectly.where((correct) => correct).length - 2,
                        'position': 3,
                      },
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdownController.dispose();
    _progressController.dispose();
    _timerController.dispose();
    _questionController.dispose();
    _textController.dispose();
    super.dispose();
  }

  

  @override
  Widget build(BuildContext context) {
    double progress = (currentQuestionIndex + 1) / questions.length;
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: SafeArea(
            child: Column(
              children: [
                // Header with timer and progress
                _buildHeader(progress),
                
                // Question content
                Expanded(
                  child: AnimatedBuilder(
                    animation: _questionController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, 20 * (1 - _questionController.value)),
                        child: Opacity(
                          opacity: _questionController.value,
                          child: _buildQuestionContent(),
                        ),
                      );
                    },
                  ),
                ),
                
                // Submit button
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double progress) {
    return Container(
      padding: const EdgeInsets.all(12), // Reduced from 20 to 12
      child: Column(
        children: [
          // Back button and title
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppTheme.textPrimary,
                    size: 18,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  widget.quizTitle,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48), // Balance the back button
            ],
          ),
          
          const SizedBox(height: 12), // Reduced from 20 to 12
          
          // Timer and progress row (hide timer when unlimited)
          Row(
            children: [
              if (!widget.isUnlimitedTime)
                // Timer circle
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha:0.1),
                        ),
                      ),
                      Center(
                        child: Text(
                          '${(timeRemaining ~/ 60).toString().padLeft(2, '0')}:${(timeRemaining % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(width: 16),
              
              // Progress bar
              Expanded(
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _progressAnimation,
                      builder: (context, child) {
                        return LinearProgressIndicator(
                          value: (progress * _progressAnimation.value).clamp(0.0, 1.0),
                          backgroundColor: Colors.white.withValues(alpha:0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                          minHeight: 8,
                        );
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Question counter
              Text(
                '${currentQuestionIndex + 1} / ${questions.length}',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent() {
    final question = questions[currentQuestionIndex];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16), // Reduced from 20 to 16
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question label - reduced size and spacing
          const Text(
            'Question',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12, // Reduced from 16 to 12
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 8), // Reduced from 16 to 8
          
          // Question text - reduced padding and spacing
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12), // Reduced from 24 to 12
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(12), // Reduced from 16 to 12
              border: Border.all(
                color: Colors.white.withValues(alpha:0.2),
              ),
            ),
            child: Text(
              question.question,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15, // Reduced from 18 to 15
                fontWeight: FontWeight.w500,
                height: 1.2, // Reduced from 1.4 to 1.2
              ),
            ),
          ),
          
          const SizedBox(height: 12), // Reduced from 24 to 12
          
          // Answer options based on question type
          Expanded(
            child: _buildAnswerOptions(question),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(QuizQuestion question) {
    switch (question.type) {
      case QuestionType.multipleChoice:
        return _buildMultipleChoiceOptions(question.options!);
      case QuestionType.yesNo:
        return _buildYesNoOptions();
      case QuestionType.textInput:
        return _buildTextInputOption();
      case QuestionType.slider:
        return _buildSliderOption(question);
    }
  }

  Widget _buildMultipleChoiceOptions(List<String> options) {
    return ListView.builder(
      itemCount: options.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = selectedAnswer == option;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8), // Reduced from 16 to 8
          child: InkWell(
            onTap: () {
              setState(() {
                selectedAnswer = option; // This ensures only one option is selected
              });
            },
            borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
            child: Container(
              padding: const EdgeInsets.all(12), // Reduced from 20 to 12
              decoration: BoxDecoration(
                gradient: isSelected 
                    ? AppTheme.primaryGradient
                    : LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha:0.1),
                          Colors.white.withValues(alpha:0.05),
                        ],
                      ),
                borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                border: Border.all(
                  color: isSelected 
                      ? AppTheme.primary.withValues(alpha:0.8)
                      : Colors.white.withValues(alpha:0.3),
                  width: 2,
                ),
                boxShadow: isSelected 
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha:0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha:0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 20, // Reduced from 24 to 20
                    height: 20, // Reduced from 24 to 20
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected 
                          ? Colors.white
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        width: 2,
                      ),
                    ),
                    child: isSelected 
                        ? const Icon(
                            Icons.check,
                            color: AppTheme.primary,
                            size: 14, // Reduced from 16 to 14
                          )
                        : null,
                  ),
                  const SizedBox(width: 10), // Reduced from 16 to 10
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                        fontSize: 14, // Reduced from 16 to 14
                        fontWeight: FontWeight.w600,
                        height: 1.2, // Added line height control
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildYesNoOptions() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildYesNoOption('Yes', selectedAnswer == 'Yes'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildYesNoOption('No', selectedAnswer == 'No'),
            ),
          ],
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildYesNoOption(String option, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedAnswer = option;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 50, // Reduced from 80 to 50
        decoration: BoxDecoration(
          gradient: isSelected 
              ? AppTheme.primaryGradient
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha:0.1),
                    Colors.white.withValues(alpha:0.05),
                  ],
                ),
          borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
          border: Border.all(
            color: isSelected 
                ? AppTheme.primary.withValues(alpha:0.8)
                : Colors.white.withValues(alpha:0.3),
            width: 2,
          ),
          boxShadow: isSelected 
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha:0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            option,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textPrimary,
              fontSize: 16, // Reduced from 18 to 16
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliderOption(QuizQuestion question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Move the slider to select your answer',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 40),
        
        // Slider value display
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${sliderValue.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Custom slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: Colors.white.withValues(alpha:0.3),
            thumbColor: AppTheme.primary,
            overlayColor: AppTheme.primary.withValues(alpha:0.2),
          ),
          child: Slider(
            value: sliderValue,
            min: question.minValue ?? 0,
            max: question.maxValue ?? 100,
            divisions: 100,
            onChanged: (value) {
              setState(() {
                sliderValue = value;
                selectedAnswer = value.round().toString();
              });
            },
          ),
        ),
        
        // Min/Max labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${question.minValue?.round() ?? 0}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              Text(
                '${question.maxValue?.round() ?? 100}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        
        const Spacer(),
      ],
    );
  }

  Widget _buildTextInputOption() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter your answer here',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha:0.2),
            ),
          ),
          child: TextField(
            controller: _textController,
            maxLines: 5,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Type your answer...',
              hintStyle: TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
            onChanged: (value) {
              setState(() {}); // Trigger rebuild for submit button state
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    bool canSubmit = selectedAnswer != null || _textController.text.isNotEmpty;
    
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Score indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha:0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  score.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Submit button
          Expanded(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: canSubmit ? 1.0 + (_pulseAnimation.value * 0.02) : 1.0,
                  child: ElevatedButton(
                    onPressed: canSubmit ? _submitAnswer : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canSubmit ? AppTheme.primary : AppTheme.textSecondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: canSubmit ? 8 : 0,
                    ),
                    child: const Text(
                      'Submit Answer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Quiz Results Screen
class QuizResultsScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final List<bool> answeredCorrectly;
  final List<String> userAnswers;
  final List<QuizQuestion> questions;
  
  const QuizResultsScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.answeredCorrectly,
    required this.userAnswers,
    required this.questions,
  });

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> 
    with TickerProviderStateMixin {
  late AnimationController _celebrationController;
  late AnimationController _scoreController;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _scoreAnimation;
  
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
    
    _celebrationAnimation = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );
    
    _scoreAnimation = CurvedAnimation(
      parent: _scoreController,
      curve: Curves.easeOutCubic,
    );
    
    _celebrationController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      _scoreController.forward();
    });
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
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
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha:0.1),
                            borderRadius: BorderRadius.circular(12),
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
                
                // Congratulations content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      
                      const SizedBox(height: 40),
                      
                      // Winner avatar
                      AnimatedBuilder(
                        animation: _celebrationAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _celebrationAnimation.value,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.amber,
                                  width: 4,
                                ),
                                color: Colors.white,
                                // Avoid network dependency; show trophy icon instead
                                boxShadow: AppTheme.shadowSmall,
                              ),
                              child: const Center(
                                child: Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 56),
                              ),
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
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
                      
                      // Winner badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.amber, Colors.orange],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'WINNER!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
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
                                const SizedBox(height: 8),
                                Text(
                                  '${widget.totalQuestions} Total Questions',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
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
                    ],
                  ),
                ),
                
                // Action buttons
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Home button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha:0.2),
                            foregroundColor: AppTheme.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Home',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Start new game button
                      SizedBox(
                        width: double.infinity,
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
                              fontSize: 18,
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
    );
  }
}
