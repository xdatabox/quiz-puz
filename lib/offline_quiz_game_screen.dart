import 'package:flutter/material.dart';
import 'models/game_mode.dart';
import 'offline_quiz_results_screen.dart';

class OfflineQuizGameScreen extends StatefulWidget {
  final GameSession gameSession;
  final int numberOfQuestions;

  const OfflineQuizGameScreen({
    Key? key,
    required this.gameSession,
    this.numberOfQuestions = 5,
  }) : super(key: key);

  @override
  State<OfflineQuizGameScreen> createState() => _OfflineQuizGameScreenState();
}

class _OfflineQuizGameScreenState extends State<OfflineQuizGameScreen> {
  int _currentQuestionIndex = 0;
  final Map<String, Map<int, String>> _playerAnswers = {};
  final Map<String, String> _currentQuestionAnswers = {};
  int _selectedPlayerIndex = 0; // Index of the currently selected player for answering
  
  // Sample questions pool - you can replace with your actual question data
  final List<Map<String, dynamic>> _allQuestions = [
    {
      'question': 'What is the capital of France?',
      'options': ['London', 'Berlin', 'Paris', 'Madrid'],
      'correctAnswer': 2,
    },
    {
      'question': 'Which planet is known as the Red Planet?',
      'options': ['Venus', 'Mars', 'Jupiter', 'Saturn'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is 2 + 2?',
      'options': ['3', '4', '5', '6'],
      'correctAnswer': 1,
    },
    {
      'question': 'Who painted the Mona Lisa?',
      'options': ['Van Gogh', 'Picasso', 'Da Vinci', 'Monet'],
      'correctAnswer': 2,
    },
    {
      'question': 'What is the largest ocean on Earth?',
      'options': ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
      'correctAnswer': 3,
    },
    {
      'question': 'Which gas makes up most of Earth\'s atmosphere?',
      'options': ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 'Hydrogen'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the smallest country in the world?',
      'options': ['Monaco', 'Vatican City', 'San Marino', 'Liechtenstein'],
      'correctAnswer': 1,
    },
    {
      'question': 'In which year did World War II end?',
      'options': ['1944', '1945', '1946', '1947'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the chemical symbol for gold?',
      'options': ['Go', 'Gd', 'Au', 'Ag'],
      'correctAnswer': 2,
    },
    {
      'question': 'Which continent is the largest?',
      'options': ['Africa', 'Asia', 'North America', 'Europe'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the fastest land animal?',
      'options': ['Lion', 'Cheetah', 'Leopard', 'Tiger'],
      'correctAnswer': 1,
    },
    {
      'question': 'How many sides does a hexagon have?',
      'options': ['5', '6', '7', '8'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the capital of Japan?',
      'options': ['Osaka', 'Kyoto', 'Tokyo', 'Hiroshima'],
      'correctAnswer': 2,
    },
    {
      'question': 'Which element has the atomic number 1?',
      'options': ['Helium', 'Hydrogen', 'Lithium', 'Carbon'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the longest river in the world?',
      'options': ['Amazon', 'Nile', 'Mississippi', 'Yangtze'],
      'correctAnswer': 1,
    },
    {
      'question': 'In which sport would you perform a slam dunk?',
      'options': ['Tennis', 'Basketball', 'Volleyball', 'Baseball'],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the hardest natural substance?',
      'options': ['Gold', 'Iron', 'Diamond', 'Platinum'],
      'correctAnswer': 2,
    },
    {
      'question': 'Which planet is closest to the Sun?',
      'options': ['Venus', 'Mercury', 'Earth', 'Mars'],
      'correctAnswer': 1,
    },
    {
      'question': 'What does "www" stand for?',
      'options': ['World Wide Web', 'World Wide Wait', 'World Wide Win', 'World Wide War'],
      'correctAnswer': 0,
    },
    {
      'question': 'How many minutes are in a full day?',
      'options': ['1440', '1400', '1480', '1500'],
      'correctAnswer': 0,
    },
  ];

  late List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    
    // Select the requested number of questions from the pool
    _questions = _allQuestions.take(widget.numberOfQuestions).toList();
    
    // Debug: Print the actual counts
    // print('DEBUG: Requested questions: ${widget.numberOfQuestions}');
    // print('DEBUG: Total questions pool: ${_allQuestions.length}');
    // print('DEBUG: Selected questions: ${_questions.length}');
    
    // Initialize answer storage for each player
    for (var player in widget.gameSession.players) {
      _playerAnswers[player.id] = {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = _questions[_currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentQuestionIndex + 1}/${_questions.length}'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple, Colors.purple],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Progress indicator
                LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _questions.length,
                  backgroundColor: Colors.white30,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                
                const SizedBox(height: 30),
                
                // Question info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.quiz,
                        color: Colors.deepPurple,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_getAnsweredCount()} answered',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Player selector
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Player to Answer:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<int>(
                        value: _selectedPlayerIndex,
                        onChanged: (int? newIndex) {
                          if (newIndex != null) {
                            setState(() {
                              _selectedPlayerIndex = newIndex;
                            });
                          }
                        },
                        items: widget.gameSession.players.asMap().entries.map((entry) {
                          return DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(
                              entry.value.name,
                              style: const TextStyle(fontSize: 16),
                            ),
                          );
                        }).toList(),
                        isExpanded: true,
                        style: const TextStyle(color: Colors.black87),
                        dropdownColor: Colors.white,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.deepPurple),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Question
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    currentQuestion['question'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Players and their answers
                Expanded(
                  child: Column(
                    children: [
                      // Show question options for reference
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha:0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Answer Options:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...currentQuestion['options'].asMap().entries.map((entry) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '${String.fromCharCode(65 + (entry.key as int))}. ${entry.value}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                      
                      // Players status summary
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha:0.8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Players Status:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: widget.gameSession.players.map((player) {
                                final hasAnswered = _currentQuestionAnswers.containsKey(player.id);
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: hasAnswered ? Colors.green[100] : Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: hasAnswered ? Colors.green : Colors.grey[300]!,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        player.name,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: hasAnswered ? Colors.green[800] : Colors.grey[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        hasAnswered ? Icons.check_circle : Icons.radio_button_unchecked,
                                        size: 12,
                                        color: hasAnswered ? Colors.green : Colors.grey[500],
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      
                      // Selected player answer input
                      Expanded(
                        child: SingleChildScrollView(
                          child: () {
                            final player = widget.gameSession.players[_selectedPlayerIndex];
                            final hasAnswered = _currentQuestionAnswers.containsKey(player.id);
                            final selectedAnswer = _currentQuestionAnswers[player.id];
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: hasAnswered ? Colors.green : Colors.grey[300]!,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Player name and status
                                  Row(
                                    children: [
                                      Icon(
                                        player.type == PlayerType.leader 
                                            ? Icons.star 
                                            : Icons.person,
                                        color: player.type == PlayerType.leader 
                                            ? Colors.amber 
                                            : Colors.deepPurple,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        player.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (hasAnswered)
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: 12),
                                  
                                  // Answer selection
                                  Row(
                                    children: currentQuestion['options'].asMap().entries.map<Widget>((entry) {
                                      final optionIndex = entry.key;
                                      final isSelected = selectedAnswer == optionIndex.toString();
                                      
                                      return Expanded(
                                        child: GestureDetector(
                                          onTap: () => _selectAnswerForPlayer(player.id, optionIndex),
                                          child: Container(
                                            margin: const EdgeInsets.only(right: 8),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isSelected ? Colors.deepPurple : Colors.grey[100],
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isSelected ? Colors.deepPurple : Colors.grey[300]!,
                                              ),
                                            ),
                                            child: Text(
                                              String.fromCharCode(65 + (optionIndex as int)),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: isSelected ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            );
                          }(),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Navigation buttons
                Row(
                  children: [
                    if (_currentQuestionIndex > 0)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _goToPreviousQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Previous Question'),
                        ),
                      ),
                    if (_currentQuestionIndex > 0)
                      const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _canProceed() ? _nextQuestion : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(_getNextButtonText()),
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

  void _selectAnswerForPlayer(String playerId, int answerIndex) {
    setState(() {
      _currentQuestionAnswers[playerId] = answerIndex.toString();
    });
  }

  int _getAnsweredCount() {
    return _currentQuestionAnswers.length;
  }

  bool _canProceed() {
    // Allow proceeding if at least one player has answered
    // In a real game, you might want to require all players to answer
    return _currentQuestionAnswers.isNotEmpty;
  }

  String _getNextButtonText() {
    if (_currentQuestionIndex == _questions.length - 1) {
      return 'Finish Quiz';
    } else {
      return 'Next Question';
    }
  }

  void _nextQuestion() {
    // Save current question answers to permanent storage
    for (var entry in _currentQuestionAnswers.entries) {
      _playerAnswers[entry.key]![_currentQuestionIndex] = entry.value;
    }

    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        // Move to next question
        _currentQuestionIndex++;
        _currentQuestionAnswers.clear(); // Clear answers for new question
      } else {
        // Quiz finished
        _finishQuiz();
      }
    });
  }

  void _goToPreviousQuestion() {
    setState(() {
      if (_currentQuestionIndex > 0) {
        // Save current answers first
        for (var entry in _currentQuestionAnswers.entries) {
          _playerAnswers[entry.key]![_currentQuestionIndex] = entry.value;
        }
        
        // Go to previous question
        _currentQuestionIndex--;
        
        // Load previous question answers
        _currentQuestionAnswers.clear();
        for (var player in widget.gameSession.players) {
          final previousAnswer = _playerAnswers[player.id]?[_currentQuestionIndex];
          if (previousAnswer != null) {
            _currentQuestionAnswers[player.id] = previousAnswer;
          }
        }
      }
    });
  }

  void _finishQuiz() {
    // Save final question answers
    for (var entry in _currentQuestionAnswers.entries) {
      _playerAnswers[entry.key]![_currentQuestionIndex] = entry.value;
    }
    
    // Calculate scores
    final updatedPlayers = <Player>[];
    
    for (var player in widget.gameSession.players) {
      int score = 0;
      final playerAnswers = _playerAnswers[player.id] ?? {};
      
      for (int i = 0; i < _questions.length; i++) {
        final playerAnswer = playerAnswers[i];
        final correctAnswer = _questions[i]['correctAnswer'];
        
        if (playerAnswer != null && int.parse(playerAnswer) == correctAnswer) {
          score++;
        }
      }
      
      updatedPlayers.add(player.copyWith(
        score: score,
        answers: Map<String, dynamic>.from(playerAnswers),
      ));
    }

    final updatedGameSession = GameSession(
      id: widget.gameSession.id,
      mode: widget.gameSession.mode,
      leaderId: widget.gameSession.leaderId,
      players: updatedPlayers,
      createdAt: widget.gameSession.createdAt,
      isActive: false,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OfflineQuizResultsScreen(
          gameSession: updatedGameSession,
          questions: _questions,
        ),
      ),
    );
  }
}