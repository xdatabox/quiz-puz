import 'package:flutter/material.dart';
import 'design_system.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CustomQuizBuilderScreen extends StatefulWidget {
  final String gameType;
  final String gameTitle;
  final String category;
  final bool isOnlineMode;

  const CustomQuizBuilderScreen({
    super.key,
    required this.gameType,
    required this.gameTitle,
    required this.category,
    required this.isOnlineMode,
  });

  @override
  State<CustomQuizBuilderScreen> createState() => _CustomQuizBuilderScreenState();
}

class _CustomQuizBuilderScreenState extends State<CustomQuizBuilderScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  List<CustomQuestion> _questions = [];
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _loadSampleQuestions();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadSampleQuestions() {
    // Load sample questions based on game type
    setState(() {
      _questions = _getSampleQuestionsForGameType(widget.gameType);
    });
  }

  List<CustomQuestion> _getSampleQuestionsForGameType(String gameType) {
    switch (gameType) {
      case 'Everyday Tricks':
        return [
          CustomQuestion(
            question: 'What is the capital of France?',
            answers: ['London', 'Berlin', 'Paris', 'Madrid'],
            correctAnswer: 2,
            type: QuestionType.multipleChoice,
          ),
          CustomQuestion(
            question: 'Which planet is known as the Red Planet?',
            answers: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
            correctAnswer: 1,
            type: QuestionType.multipleChoice,
          ),
        ];
        
      case 'What happened?':
        return [
          CustomQuestion(
            question: 'Sarah noticed her laptop bag was missing from the café. What happened?',
            answers: ['It was stolen', 'Someone took it by mistake', 'She left it at home', 'The staff moved it'],
            correctAnswer: 1,
            type: QuestionType.scenario,
          ),
        ];
        
      case 'One is Correct':
        return [
          CustomQuestion(
            question: 'Only ONE of these statements is true. Which one?',
            answers: ['Sharks are mammals', 'Penguins can fly', 'The Earth is flat', 'Water boils at 100°C'],
            correctAnswer: 3,
            type: QuestionType.onlyOneCorrect,
          ),
        ];
        
      case 'Get to know':
        return [
          CustomQuestion(
            question: 'Do you prefer beach or mountains?',
            answers: ['Beach', 'Mountains'],
            correctAnswer: -1, // No correct answer for compatibility questions
            type: QuestionType.compatibility,
          ),
          CustomQuestion(
            question: 'What\'s your favorite type of music?',
            answers: [], // Open-ended question
            correctAnswer: -1,
            type: QuestionType.openEnded,
          ),
        ];
        
      default:
        return [];
    }
  }

  void _addNewQuestion() {
    setState(() {
      _questions.add(CustomQuestion(
        question: '',
        answers: ['', '', '', ''],
        correctAnswer: 0,
        type: _getDefaultQuestionType(widget.gameType),
      ));
    });
  }

  QuestionType _getDefaultQuestionType(String gameType) {
    switch (gameType) {
      case 'What happened?': return QuestionType.scenario;
      case 'One is Correct': return QuestionType.onlyOneCorrect;
      case 'Get to know': return QuestionType.compatibility;
      default: return QuestionType.multipleChoice;
    }
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  Future<void> _saveCustomQuiz() async {
    if (_questions.isEmpty) {
      _showMessage('Please add at least one question', isError: true);
      return;
    }

    // Validate questions
    for (int i = 0; i < _questions.length; i++) {
      if (_questions[i].question.trim().isEmpty) {
        _showMessage('Please fill in question ${i + 1}', isError: true);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final customQuizData = {
        'gameType': widget.gameType,
        'gameTitle': widget.gameTitle,
        'category': widget.category,
        'isOnlineMode': widget.isOnlineMode,
        'questions': _questions.map((q) => q.toJson()).toList(),
        'createdAt': DateTime.now().toIso8601String(),
      };

      final savedQuizzes = prefs.getStringList('custom_quizzes') ?? [];
      savedQuizzes.add(jsonEncode(customQuizData));
      await prefs.setStringList('custom_quizzes', savedQuizzes);

      _showMessage('Custom quiz saved successfully! 🎉');
      
      // Navigate to player selection or directly start the game
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      
    } catch (e) {
      _showMessage('Failed to save quiz: $e', isError: true);
    }

    setState(() => _isLoading = false);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red[600] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: GestureDetector(
        onTap: () {
          // Dismiss keyboard when tapping outside of text fields
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
          child: Container(
            decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    _buildHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        child: Column(
                          children: [
                            _buildGameInfoCard(),
                            const SizedBox(height: AppTheme.spaceLG),
                            _buildQuestionsList(),
                            const SizedBox(height: AppTheme.spaceLG),
                            _buildActionButtons(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowSmall,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Custom Quiz Builder',
                    style: AppTheme.headlineLarge.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.gameType,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildGameInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: Column(
        children: [
          Icon(
            _getGameTypeIcon(widget.gameType),
            color: AppTheme.primary,
            size: 48,
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            widget.gameTitle,
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            'Create your own questions and answers for this ${widget.gameType} game',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getGameTypeIcon(String gameType) {
    switch (gameType) {
      case 'Everyday Tricks': return Icons.lightbulb_rounded;
      case 'What happened?': return Icons.auto_stories_rounded;
      case 'One is Correct': return Icons.quiz_rounded;
      case 'Get to know': return Icons.people_rounded;
      default: return Icons.help_outline_rounded;
    }
  }

  Widget _buildQuestionsList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Row(
              children: [
                Text(
                  'Questions (${_questions.length})',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _addNewQuestion,
                  icon: const Icon(Icons.add_circle, color: AppTheme.primary),
                  tooltip: 'Add Question',
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (_questions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLG),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.quiz_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: AppTheme.spaceMD),
                    Text(
                      'No questions yet',
                      style: AppTheme.titleLarge.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      'Tap the + button to add your first question',
                      style: AppTheme.bodyMedium.copyWith(color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(_questions.length, (index) {
              return _buildQuestionCard(index);
            }),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    final question = _questions[index];
    
    return Container(
      margin: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: ExpansionTile(
        title: Text(
          question.question.isEmpty 
              ? 'Question ${index + 1} (tap to edit)'
              : 'Q${index + 1}: ${question.question}',
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _removeQuestion(index),
              tooltip: 'Delete Question',
            ),
            const Icon(Icons.expand_more),
          ],
        ),
        children: [
          _buildQuestionEditor(index),
        ],
      ),
    );
  }

  Widget _buildQuestionEditor(int index) {
    final question = _questions[index];
    
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question input
          TextField(
            decoration: const InputDecoration(
              labelText: 'Question',
              border: OutlineInputBorder(),
              hintText: 'Enter your question here...',
            ),
            maxLines: 3,
            onChanged: (value) {
              setState(() {
                _questions[index] = question.copyWith(question: value);
              });
            },
            controller: TextEditingController(text: question.question)
              ..selection = TextSelection.fromPosition(
                TextPosition(offset: question.question.length),
              ),
          ),
          
          const SizedBox(height: AppTheme.spaceMD),
          
          // Answer options (if not open-ended)
          if (question.type != QuestionType.openEnded) ...[
            Text(
              'Answer Options',
              style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            
            ...List.generate(question.answers.length, (answerIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
                child: Row(
                  children: [
                    Radio<int>(
                      value: answerIndex,
                      groupValue: question.type == QuestionType.compatibility 
                          ? null
                          : question.correctAnswer,
                      onChanged: question.type == QuestionType.compatibility 
                          ? null // No correct answer for compatibility questions
                          : (value) {
                              setState(() {
                                _questions[index] = question.copyWith(correctAnswer: value!);
                              });
                            },
                    ),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: 'Option ${answerIndex + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          final newAnswers = [...question.answers];
                          newAnswers[answerIndex] = value;
                          setState(() {
                            _questions[index] = question.copyWith(answers: newAnswers);
                          });
                        },
                        controller: TextEditingController(text: question.answers[answerIndex])
                          ..selection = TextSelection.fromPosition(
                            TextPosition(offset: question.answers[answerIndex].length),
                          ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          
          if (question.type == QuestionType.openEnded) ...[
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Text(
                      'This is an open-ended question. Players will type their own answers.',
                      style: AppTheme.bodyMedium.copyWith(color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              _loadSampleQuestions();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Load Samples'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMD),
              side: const BorderSide(color: AppTheme.primary),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMD),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              _saveCustomQuiz();
            },
            icon: _isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(_isLoading ? 'Saving...' : 'Save & Start Game'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMD),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            ),
          ),
        ),
      ],
    );
  }
}

// Data models
enum QuestionType {
  multipleChoice,
  scenario,
  onlyOneCorrect,
  compatibility,
  openEnded,
}

class CustomQuestion {
  final String question;
  final List<String> answers;
  final int correctAnswer; // -1 for no correct answer
  final QuestionType type;

  CustomQuestion({
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.type,
  });

  CustomQuestion copyWith({
    String? question,
    List<String>? answers,
    int? correctAnswer,
    QuestionType? type,
  }) {
    return CustomQuestion(
      question: question ?? this.question,
      answers: answers ?? this.answers,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'answers': answers,
      'correctAnswer': correctAnswer,
      'type': type.toString(),
    };
  }

  static CustomQuestion fromJson(Map<String, dynamic> json) {
    return CustomQuestion(
      question: json['question'],
      answers: List<String>.from(json['answers']),
      correctAnswer: json['correctAnswer'],
      type: QuestionType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => QuestionType.multipleChoice,
      ),
    );
  }
}