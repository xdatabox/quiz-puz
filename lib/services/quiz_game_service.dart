import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_mode.dart';

class QuizGameService extends ChangeNotifier {
  static final QuizGameService _instance = QuizGameService._internal();
  factory QuizGameService() => _instance;
  QuizGameService._internal();

  GameSession? _currentSession;
  List<GameSession> _gameHistory = [];

  GameSession? get currentSession => _currentSession;
  List<GameSession> get gameHistory => _gameHistory;

  // Sample questions - replace with your actual question data source
  final List<Map<String, dynamic>> _sampleQuestions = [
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
  ];

  List<Map<String, dynamic>> get questions => _sampleQuestions;

  Future<void> loadGameHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList('quiz_game_history') ?? [];
      
      _gameHistory = historyJson
          .map((json) => GameSession.fromJson(jsonDecode(json)))
          .toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading game history: $e');
    }
  }

  Future<void> saveGameSession(GameSession session) async {
    try {
      _currentSession = session;
      
      // Add to history if game is finished
      if (!session.isActive) {
        _gameHistory.insert(0, session);
        
        // Keep only last 10 games
        if (_gameHistory.length > 10) {
          _gameHistory = _gameHistory.take(10).toList();
        }
        
        // Save to persistent storage
        final prefs = await SharedPreferences.getInstance();
        final historyJson = _gameHistory
            .map((game) => jsonEncode(game.toJson()))
            .toList();
        
        await prefs.setStringList('quiz_game_history', historyJson);
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving game session: $e');
    }
  }

  GameSession createOfflineSession({
    required List<Player> players,
  }) {
    final session = GameSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mode: GameMode.offline,
      leaderId: 'leader',
      players: players,
      createdAt: DateTime.now(),
    );
    
    _currentSession = session;
    notifyListeners();
    
    return session;
  }

  Future<GameSession?> createOnlineSession({
    required String gameName,
    required bool allowTeams,
    required bool enableChat,
    required bool enableAudio,
  }) async {
    //   Implement online session creation
    // This would involve server communication
    throw UnimplementedError('Online mode requires server implementation');
  }

  Future<GameSession?> joinOnlineSession(String inviteCode) async {
    //   Implement joining online session
    // This would involve server communication
    throw UnimplementedError('Online mode requires server implementation');
  }

  void clearCurrentSession() {
    _currentSession = null;
    notifyListeners();
  }

  // Calculate statistics from game history
  Map<String, dynamic> getPlayerStatistics() {
    if (_gameHistory.isEmpty) {
      return {
        'totalGames': 0,
        'totalWins': 0,
        'averageScore': 0.0,
        'bestScore': 0,
        'winRate': 0.0,
      };
    }

    int totalGames = _gameHistory.length;
    int totalWins = 0;
    int totalScore = 0;
    int bestScore = 0;
    int totalQuestions = 0;

    for (var game in _gameHistory) {
      if (game.players.isNotEmpty) {
        // Find the winner (highest score)
        var winner = game.players.reduce((a, b) => a.score > b.score ? a : b);
        
        // Check if current user won (assuming leader for offline games)
        var currentUserPlayer = game.players.firstWhere(
          (p) => p.type == PlayerType.leader,
          orElse: () => game.players.first,
        );
        
        if (currentUserPlayer.score == winner.score) {
          totalWins++;
        }
        
        totalScore += currentUserPlayer.score;
        if (currentUserPlayer.score > bestScore) {
          bestScore = currentUserPlayer.score;
        }
        
        // Estimate total questions based on answers
        if (currentUserPlayer.answers.isNotEmpty) {
          totalQuestions += currentUserPlayer.answers.length;
        }
      }
    }

    double averageScore = totalQuestions > 0 ? (totalScore / totalQuestions) * 100 : 0.0;
    double winRate = totalGames > 0 ? (totalWins / totalGames) * 100 : 0.0;

    return {
      'totalGames': totalGames,
      'totalWins': totalWins,
      'averageScore': averageScore,
      'bestScore': bestScore,
      'winRate': winRate,
    };
  }
}