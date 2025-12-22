import 'package:flutter/material.dart';
import 'design_system.dart';

enum GameMode { besideMe, invite }
enum QuestionType { compatibility, getToKnow, discussion }

class GetToKnowGameScreen extends StatefulWidget {
  final String ownerName; // Owner/creator name (e.g., "Alex Johnson")
  final String otherPlayerName; // Other player's name
  final GameMode gameMode;
  final Set<QuestionType> selectedQuestionTypes;

  const GetToKnowGameScreen({
    super.key,
    this.ownerName = 'You', // Default to "You"
    required this.otherPlayerName,
    required this.gameMode,
    this.selectedQuestionTypes = const {QuestionType.compatibility, QuestionType.getToKnow, QuestionType.discussion},
  });

  @override
  State<GetToKnowGameScreen> createState() => _GetToKnowGameScreenState();
}

class _GetToKnowGameScreenState extends State<GetToKnowGameScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  int currentQuestionIndex = 0;
  List<Map<String, dynamic>> questions = [];
  Map<int, String> myAnswers = {};
  Map<int, String> otherAnswers = {};
  Map<int, String> myTextAnswers = {}; // For text-based answers (Get to Know questions)
  Map<int, String> otherTextAnswers = {}; // For text-based answers (Get to Know questions)
  Map<int, bool> myLikes = {}; // Likes for other player's answers
  Map<int, bool> otherLikes = {}; // Other player's likes for my answers
  Map<int, String> myComments = {}; // My comments on other's answers
  Map<int, String> otherComments = {}; // Other's comments on my answers
  Map<int, bool> skippedQuestions = {}; // Track skipped questions
  bool gameCompleted = false;
  double matchFactor = 0.0;
  double likePercentage = 0.0;
  int _currentPlayerIndex = 0; // 0 = Owner, 1 = Other Player (for offline mode)
  bool _showingAnswerExchange = false; // Whether showing answer exchange screen
  final TextEditingController _textAnswerController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  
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
    
    _loadQuestions();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _textAnswerController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _loadQuestions() {
    List<Map<String, dynamic>> allQuestions = [
      // Compatibility Questions
      {
        'type': QuestionType.compatibility,
        'question': 'Do you prefer beach or mountains?',
        'options': ['Beach', 'Mountains'],
        'icon': Icons.landscape,
      },
      {
        'type': QuestionType.compatibility,
        'question': 'Are you more of a morning person or night owl?',
        'options': ['Morning Person', 'Night Owl'],
        'icon': Icons.schedule,
      },
      {
        'type': QuestionType.compatibility,
        'question': 'Do you prefer staying in or going out?',
        'options': ['Staying In', 'Going Out'],
        'icon': Icons.home,
      },
      
      // Get to Know Questions (Text Input)
      {
        'type': QuestionType.getToKnow,
        'question': 'What\'s your favorite type of music?',
        'isTextInput': true,
        'icon': Icons.music_note,
      },
      {
        'type': QuestionType.getToKnow,
        'question': 'What\'s your dream vacation destination?',
        'isTextInput': true,
        'icon': Icons.flight,
      },
      {
        'type': QuestionType.getToKnow,
        'question': 'Describe your perfect weekend.',
        'isTextInput': true,
        'icon': Icons.weekend,
      },
      {
        'type': QuestionType.getToKnow,
        'question': 'What\'s the most important quality in a friend?',
        'isTextInput': true,
        'icon': Icons.people,
      },
      
      // Discussion Questions
      {
        'type': QuestionType.discussion,
        'question': 'What do you think is more important: following your passion or financial security?',
        'options': ['Following Passion', 'Financial Security', 'Balance of Both'],
        'icon': Icons.psychology,
      },
      {
        'type': QuestionType.discussion,
        'question': 'Do you believe technology makes us more or less connected?',
        'options': ['More Connected', 'Less Connected', 'Depends on Usage'],
        'icon': Icons.smartphone,
      },
    ];
    
    // Filter questions based on selected types
    questions = allQuestions
        .where((question) => widget.selectedQuestionTypes.contains(question['type'] as QuestionType))
        .toList();
        
    // Shuffle questions to make the game experience more varied
    questions.shuffle();
  }

  void _submitAnswer(String answer) {
    final question = questions[currentQuestionIndex];
    final questionType = question['type'] as QuestionType;
    final isTextInput = question['isTextInput'] == true;
    
    setState(() {
      if (widget.gameMode == GameMode.besideMe) {
        // In offline mode, save answer for current player
        if (_currentPlayerIndex == 0) {
          if (isTextInput) {
            myTextAnswers[currentQuestionIndex] = answer;
          } else {
            myAnswers[currentQuestionIndex] = answer;
          }
        } else {
          if (isTextInput) {
            otherTextAnswers[currentQuestionIndex] = answer;
          } else {
            otherAnswers[currentQuestionIndex] = answer;
          }
        }
        
        // Check if both players have answered
        bool bothAnswered = isTextInput
            ? (myTextAnswers.containsKey(currentQuestionIndex) && otherTextAnswers.containsKey(currentQuestionIndex))
            : (myAnswers.containsKey(currentQuestionIndex) && otherAnswers.containsKey(currentQuestionIndex));
        
        if (!bothAnswered) {
          // Switch to other player if they haven't answered yet
          if (_currentPlayerIndex == 0) {
            if (isTextInput ? !otherTextAnswers.containsKey(currentQuestionIndex) : !otherAnswers.containsKey(currentQuestionIndex)) {
              _currentPlayerIndex = 1;
            }
          } else if (_currentPlayerIndex == 1) {
            if (isTextInput ? !myTextAnswers.containsKey(currentQuestionIndex) : !myAnswers.containsKey(currentQuestionIndex)) {
              _currentPlayerIndex = 0;
            }
          }
          return; // Don't advance question yet
        }
        
        // Both players answered
        if (questionType == QuestionType.getToKnow) {
          // For Get to Know questions, show answer exchange before moving to next
          _showingAnswerExchange = true;
        } else {
          // For other types, go to next question immediately
          _currentPlayerIndex = 0;
          _nextQuestion();
        }
      } else {
        // Online mode - save my answer and simulate other player
        if (isTextInput) {
          myTextAnswers[currentQuestionIndex] = answer;
        } else {
          myAnswers[currentQuestionIndex] = answer;
        }
        _simulateOtherPlayerAnswer();
        
        if (questionType == QuestionType.getToKnow) {
          // For Get to Know questions, show answer exchange before moving to next
          _showingAnswerExchange = true;
        } else {
          _nextQuestion();
        }
      }
    });
    
    // Clear text input
    _textAnswerController.clear();
  }

  void _simulateOtherPlayerAnswer() {
    // Simulate other player's answer for demo purposes
    final question = questions[currentQuestionIndex];
    final isTextInput = question['isTextInput'] == true;
    
    if (isTextInput) {
      // Simulate text answer
      final sampleAnswers = [
        'I really enjoy spending time with friends and family.',
        'Exploring new places and trying different cuisines.',
        'Reading books and listening to podcasts.',
        'Outdoor activities like hiking and cycling.',
      ];
      otherTextAnswers[currentQuestionIndex] = sampleAnswers[currentQuestionIndex % sampleAnswers.length];
    } else {
      // Simulate multiple choice answer
      final options = question['options'] as List<String>;
      final randomAnswer = options[(currentQuestionIndex * 3) % options.length];
      otherAnswers[currentQuestionIndex] = randomAnswer;
    }
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        _showingAnswerExchange = false;
        _currentPlayerIndex = 0; // Reset to first player
      });
    } else {
      _calculateResults();
    }
  }
  
  void _continueFromAnswerExchange() {
    setState(() {
      _showingAnswerExchange = false;
      _currentPlayerIndex = 0;
    });
    _nextQuestion();
  }
  
  void _toggleLike() {
    setState(() {
      myLikes[currentQuestionIndex] = !(myLikes[currentQuestionIndex] ?? false);
    });
  }
  
  void _submitComment() {
    if (_commentController.text.trim().isNotEmpty) {
      setState(() {
        myComments[currentQuestionIndex] = _commentController.text.trim();
        _commentController.clear();
      });
    }
  }
  
  void _skipQuestion() {
    setState(() {
      skippedQuestions[currentQuestionIndex] = true;
      _showingAnswerExchange = false;
      _currentPlayerIndex = 0;
    });
    _nextQuestion();
  }

  void _calculateResults() {
    int matchingAnswers = 0;
    int compatibilityQuestions = 0;
    int totalLikes = 0;
    int discussionQuestions = 0;
    
    for (int i = 0; i < questions.length; i++) {
      final questionType = questions[i]['type'] as QuestionType;
      
      // Skip questions that were jumped/skipped
      if (skippedQuestions[i] == true) continue;
      
      if (questionType == QuestionType.compatibility) {
        compatibilityQuestions++;
        if (myAnswers[i] == otherAnswers[i]) {
          matchingAnswers++;
        }
      } else if (questionType == QuestionType.discussion) {
        discussionQuestions++;
        if (myLikes[i] == true) {
          totalLikes++;
        }
      }
      // Get to Know questions don't contribute to match factor
    }
    
    setState(() {
      // Calculate match factor based on compatibility questions only
      if (compatibilityQuestions > 0) {
        matchFactor = (matchingAnswers / compatibilityQuestions) * 100;
      } else {
        matchFactor = 0.0;
      }
      
      // Calculate like percentage for discussion questions
      if (discussionQuestions > 0) {
        likePercentage = (totalLikes / discussionQuestions) * 100;
      } else {
        likePercentage = 0.0;
      }
      
      gameCompleted = true;
    });
  }

  String _getSimilarityEvaluation() {
    if (matchFactor >= 80) return 'Perfect Match! 🎯';
    if (matchFactor >= 60) return 'Great Compatibility! 😊';
    if (matchFactor >= 40) return 'Good Connection! 👍';
    if (matchFactor >= 20) return 'Some Differences 🤔';
    return 'Opposite Personalities! 🌟';
  }

  Color _getMatchColor() {
    if (matchFactor >= 80) return const Color(0xFF10B981);
    if (matchFactor >= 60) return const Color(0xFF059669);
    if (matchFactor >= 40) return const Color(0xFFF59E0B);
    if (matchFactor >= 20) return const Color(0xFFEF4444);
    return const Color(0xFF8B5CF6);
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
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: gameCompleted 
                      ? _buildResultsScreen()
                      : _buildQuestionScreen(),
                  ),
                ],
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
                    'Get to know ${widget.otherPlayerName}',
                    style: AppTheme.headlineMedium.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!gameCompleted) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Question ${currentQuestionIndex + 1} of ${questions.length}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.gameMode == GameMode.besideMe
                  ? [const Color(0xFF10B981), const Color(0xFF059669)]
                  : [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.gameMode == GameMode.besideMe 
                    ? Icons.person 
                    : Icons.mail_outline,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.gameMode == GameMode.besideMe 
                    ? 'Besides Me' 
                    : 'Invite',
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
    );
  }

  Widget _buildQuestionScreen() {
    if (currentQuestionIndex >= questions.length) return const SizedBox.shrink();
    
    final question = questions[currentQuestionIndex];
    final questionType = question['type'] as QuestionType;
    final isTextInput = question['isTextInput'] == true;
    
    // Show answer exchange for Get to Know questions after both players answered
    if (_showingAnswerExchange && questionType == QuestionType.getToKnow) {
      return _buildAnswerExchangeScreen();
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        children: [
          // Progress Bar
          _buildProgressBar(),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Player Tabs (only in offline mode)
          if (widget.gameMode == GameMode.besideMe) ...[
            _buildPlayerTabs(),
            const SizedBox(height: AppTheme.spaceMD),
          ],
          
          // Question Type Badge with Skip Button
          Row(
            children: [
              Expanded(child: _buildQuestionTypeBadge(questionType)),
              const SizedBox(width: AppTheme.spaceXS),
              // Skip/Jump Button
              GestureDetector(
                onTap: _skipQuestion,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    boxShadow: AppTheme.shadowSmall,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.skip_next, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Skip',
                        style: AppTheme.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spaceMD),
          
          // Question Card
          _buildQuestionCard(question),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Answer Options (text input or multiple choice)
          if (isTextInput)
            _buildTextAnswerInput()
          else if (question['options'] != null)
            _buildAnswerOptions(question['options'] as List<String>)
          else
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceLG),
              child: Text(
                'No answer options available',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerTabs() {
    return Row(
      children: [
        Expanded(child: _buildPlayerTab(0, widget.ownerName)),
        const SizedBox(width: AppTheme.spaceXS),
        Expanded(child: _buildPlayerTab(1, widget.otherPlayerName)),
      ],
    );
  }

  Widget _buildPlayerTab(int index, String playerName) {
    final isSelected = _currentPlayerIndex == index;
    final question = questions[currentQuestionIndex];
    final isTextInput = question['isTextInput'] == true;
    
    final hasAnswered = index == 0 
        ? (isTextInput ? myTextAnswers.containsKey(currentQuestionIndex) : myAnswers.containsKey(currentQuestionIndex))
        : (isTextInput ? otherTextAnswers.containsKey(currentQuestionIndex) : otherAnswers.containsKey(currentQuestionIndex));
    
    return GestureDetector(
      onTap: () => setState(() => _currentPlayerIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    Colors.white.withValues(alpha: 0.85),
                  ],
                ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF10B981).withValues(alpha: 0.5)
                : AppTheme.glassBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ]
              : AppTheme.shadowSmall,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: isSelected
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFF10B981).withValues(alpha: 0.12),
              child: Text(
                playerName[0].toUpperCase(),
                style: AppTheme.labelLarge.copyWith(
                  color: isSelected ? Colors.white : const Color(0xFF10B981),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    playerName,
                    style: AppTheme.titleSmall.copyWith(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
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
                              : const Color(0xFF10B981),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'Answered',
                          style: AppTheme.bodySmall.copyWith(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : const Color(0xFF10B981),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    double progress = (currentQuestionIndex + 1) / questions.length;
    
    return Container(
      width: double.infinity,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
      ),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: MediaQuery.of(context).size.width * progress - (AppTheme.spaceMD * 2),
            height: 8,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionTypeBadge(QuestionType type) {
    String label;
    Color color;
    IconData icon;
    
    switch (type) {
      case QuestionType.compatibility:
        label = 'Compatibility';
        color = const Color(0xFFEF4444);
        icon = Icons.favorite;
        break;
      case QuestionType.getToKnow:
        label = 'Get to Know';
        color = const Color(0xFF8B5CF6);
        icon = Icons.person_outline;
        break;
      case QuestionType.discussion:
        label = 'Discussion';
        color = const Color(0xFF06B6D4);
        icon = Icons.chat_bubble_outline;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMD,
        vertical: AppTheme.spaceXS,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question) {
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
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              shape: BoxShape.circle,
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Icon(
              question['icon'],
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            question['question'],
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(List<String> options) {
    return Column(
      children: options.map((option) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            onTap: () => _submitAnswer(option),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border: Border.all(color: AppTheme.glassBorder),
                boxShadow: AppTheme.shadowSmall,
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(
                      Icons.radio_button_unchecked,
                      color: AppTheme.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  Expanded(
                    child: Text(
                      option,
                      style: AppTheme.titleMedium.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppTheme.textSecondary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildTextAnswerInput() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(color: AppTheme.glassBorder),
            boxShadow: AppTheme.shadowMedium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Answer:',
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              TextField(
                controller: _textAnswerController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Type your answer here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    borderSide: const BorderSide(color: AppTheme.glassBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    borderSide: const BorderSide(color: AppTheme.glassBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(AppTheme.spaceMD),
                  hintStyle: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textTertiary,
                  ),
                ),
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              if (_textAnswerController.text.trim().isNotEmpty) {
                _submitAnswer(_textAnswerController.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              elevation: 4,
            ),
            child: Text(
              'Submit Answer',
              style: AppTheme.titleMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerExchangeScreen() {
    final myAnswer = myTextAnswers[currentQuestionIndex] ?? '';
    final otherAnswer = otherTextAnswers[currentQuestionIndex] ?? '';
    final hasLiked = myLikes[currentQuestionIndex] ?? false;
    final myComment = myComments[currentQuestionIndex];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Answer Exchange',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'See how you both answered and share your thoughts!',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),
          
          // My Answer
          _buildAnswerCard(
            playerName: widget.ownerName,
            answer: myAnswer,
            isMe: true,
          ),
          
          const SizedBox(height: AppTheme.spaceMD),
          
          // Other Player's Answer
          _buildAnswerCard(
            playerName: widget.otherPlayerName,
            answer: otherAnswer,
            isMe: false,
          ),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Like and Comment Section
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: AppTheme.card3DGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'React to ${widget.otherPlayerName}\'s answer',
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceMD),
                
                // Like Button
                Row(
                  children: [
                    IconButton(
                      onPressed: _toggleLike,
                      icon: Icon(
                        hasLiked ? Icons.favorite : Icons.favorite_border,
                        color: hasLiked ? Colors.red : AppTheme.textSecondary,
                        size: 32,
                      ),
                    ),
                    Text(
                      hasLiked ? 'Liked!' : 'Like this answer',
                      style: AppTheme.bodyMedium.copyWith(
                        color: hasLiked ? Colors.red : AppTheme.textSecondary,
                        fontWeight: hasLiked ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.spaceMD),
                
                // Comment Input
                if (myComment == null) ...[
                  Text(
                    'Add a comment (optional):',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'Share your thoughts...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                            ),
                            contentPadding: const EdgeInsets.all(AppTheme.spaceSM),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceXS),
                      IconButton(
                        onPressed: _submitComment,
                        icon: const Icon(Icons.send, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceSM),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.chat_bubble, color: AppTheme.primary, size: 16),
                        const SizedBox(width: AppTheme.spaceXS),
                        Expanded(
                          child: Text(
                            myComment,
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Continue Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _continueFromAnswerExchange,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                elevation: 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentQuestionIndex < questions.length - 1 
                        ? 'Next Question' 
                        : 'See Results',
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  const Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard({
    required String playerName,
    required String answer,
    required bool isMe,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: isMe
            ? LinearGradient(
                colors: [
                  AppTheme.primary.withValues(alpha: 0.1),
                  AppTheme.primary.withValues(alpha: 0.05),
                ],
              )
            : LinearGradient(
                colors: [
                  const Color(0xFF10B981).withValues(alpha: 0.1),
                  const Color(0xFF10B981).withValues(alpha: 0.05),
                ],
              ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: isMe 
              ? AppTheme.primary.withValues(alpha: 0.3)
              : const Color(0xFF10B981).withValues(alpha: 0.3),
        ),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isMe 
                    ? AppTheme.primary.withValues(alpha: 0.2)
                    : const Color(0xFF10B981).withValues(alpha: 0.2),
                child: Text(
                  playerName[0].toUpperCase(),
                  style: AppTheme.labelMedium.copyWith(
                    color: isMe ? AppTheme.primary : const Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                playerName,
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            answer,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        children: [
          // Match Factor Circle (for Compatibility questions)
          if (matchFactor > 0) ...[
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_getMatchColor(), _getMatchColor().withValues(alpha: 0.8)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _getMatchColor().withValues(alpha: 0.3),
                    offset: const Offset(0, 8),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${matchFactor.toInt()}%',
                    style: AppTheme.displayLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 48,
                    ),
                  ),
                  Text(
                    'Match Factor',
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Compatibility',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),
          ],
          
          // Like Percentage Circle (for Discussion questions)
          if (likePercentage > 0) ...[
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEC4899).withValues(alpha: 0.3),
                    offset: const Offset(0, 8),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${likePercentage.toInt()}%',
                    style: AppTheme.displayLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 48,
                    ),
                  ),
                  Text(
                    'Liked Answers',
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Discussion',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),
          ],
          
          // Similarity Evaluation
          Container(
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
                Text(
                  _getSimilarityEvaluation(),
                  style: AppTheme.headlineMedium.copyWith(
                    color: _getMatchColor(),
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spaceSM),
                Text(
                  'You and ${widget.otherPlayerName} answered ${(matchFactor / 100 * questions.length).toInt()} out of ${questions.length} questions the same way.',
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Question Breakdown
          _buildQuestionBreakdown(),
          
          const SizedBox(height: AppTheme.spaceLG),
          
          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildQuestionBreakdown() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question Breakdown',
            style: AppTheme.titleLarge.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          ...questions.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> question = entry.value;
            bool isMatch = myAnswers[index] == otherAnswers[index];
            
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                color: isMatch 
                  ? const Color(0xFF10B981).withValues(alpha: 0.1)
                  : const Color(0xFFEF4444).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(
                  color: isMatch 
                    ? const Color(0xFF10B981).withValues(alpha: 0.3)
                    : const Color(0xFFEF4444).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isMatch ? Icons.check_circle : Icons.cancel,
                    color: isMatch ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    size: 20,
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          question['question'],
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'You: ${myAnswers[index]} • ${widget.otherPlayerName}: ${otherAnswers[index]}',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () {
                  // Play again functionality
                  setState(() {
                    currentQuestionIndex = 0;
                    myAnswers.clear();
                    otherAnswers.clear();
                    gameCompleted = false;
                    matchFactor = 0.0;
                  });
                },
                child: Center(
                  child: Text(
                    'Play Again',
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMD),
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.primary),
              boxShadow: AppTheme.shadowSmall,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () => Navigator.pop(context),
                child: Center(
                  child: Text(
                    'Back to Menu',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}