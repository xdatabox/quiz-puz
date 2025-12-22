import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'design_system.dart';
import 'custom_quiz_builder_screen.dart';
import 'choose_players_screen.dart';

class CustomQuizManagerScreen extends StatefulWidget {
  const CustomQuizManagerScreen({super.key});

  @override
  State<CustomQuizManagerScreen> createState() => _CustomQuizManagerScreenState();
}

class _CustomQuizManagerScreenState extends State<CustomQuizManagerScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  List<SavedCustomQuiz> _savedQuizzes = [];
  bool _isLoading = true;
  String _selectedGameType = 'All';
  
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
    
    _loadSavedQuizzes();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedQuizzes() async {
    setState(() => _isLoading = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedQuizzes = prefs.getStringList('custom_quizzes') ?? [];
      
      setState(() {
        _savedQuizzes = savedQuizzes
            .map((quizJson) => SavedCustomQuiz.fromJson(jsonDecode(quizJson)))
            .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });
    } catch (e) {
      _showMessage('Failed to load saved quizzes: $e', isError: true);
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _deleteQuiz(int index) async {
    final quiz = _savedQuizzes[index];
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quiz'),
        content: Text('Are you sure you want to delete "${quiz.gameTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final savedQuizzes = prefs.getStringList('custom_quizzes') ?? [];
        savedQuizzes.removeAt(index);
        await prefs.setStringList('custom_quizzes', savedQuizzes);
        
        setState(() {
          _savedQuizzes.removeAt(index);
        });
        
        _showMessage('Quiz deleted successfully');
      } catch (e) {
        _showMessage('Failed to delete quiz: $e', isError: true);
      }
    }
  }

  void _playQuiz(SavedCustomQuiz quiz) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChoosePlayersScreen(
          gameType: quiz.gameType,
          gameTitle: quiz.gameTitle,
          selectedCategory: quiz.category,
          questionCount: quiz.questions.length,
          isUnlimitedTime: true,
          isUnlimitedDiscussion: true,
          discussionTime: 60,
          isOnlineMode: quiz.isOnlineMode,
          customQuestions: quiz.questions,
        ),
      ),
    );
  }

  void _editQuiz(SavedCustomQuiz quiz) {
    // For now, create a new quiz builder with the existing questions loaded
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomQuizBuilderScreen(
          gameType: quiz.gameType,
          gameTitle: quiz.gameTitle,
          category: quiz.category,
          isOnlineMode: quiz.isOnlineMode,
        ),
      ),
    ).then((_) {
      _loadSavedQuizzes(); // Refresh the list after editing
    });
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
      ),
    );
  }

  List<SavedCustomQuiz> get filteredQuizzes {
    if (_selectedGameType == 'All') {
      return _savedQuizzes;
    }
    return _savedQuizzes.where((quiz) => quiz.gameType == _selectedGameType).toList();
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
                  _buildFilterTabs(),
                  Expanded(
                    child: _isLoading
                        ? _buildLoadingState()
                        : filteredQuizzes.isEmpty
                            ? _buildEmptyState()
                            : _buildQuizList(),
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
                    'My Custom Quizzes',
                    style: AppTheme.headlineLarge.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_savedQuizzes.length} quizzes created',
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

  Widget _buildFilterTabs() {
    final gameTypes = ['All', 'Everyday Tricks', 'What happened?', 'One is Correct', 'Get to know'];
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: gameTypes.length,
        itemBuilder: (context, index) {
          final gameType = gameTypes[index];
          final isSelected = _selectedGameType == gameType;
          
          return Padding(
            padding: const EdgeInsets.only(right: AppTheme.spaceSM),
            child: FilterChip(
              selected: isSelected,
              label: Text(gameType),
              onSelected: (selected) {
                setState(() {
                  _selectedGameType = gameType;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: AppTheme.primary.withValues(alpha:0.2),
              checkmarkColor: AppTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                side: BorderSide(
                  color: isSelected ? AppTheme.primary : Colors.grey[300]!,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppTheme.primary),
          SizedBox(height: AppTheme.spaceMD),
          Text(
            'Loading your quizzes...',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppTheme.spaceLG),
            Text(
              _selectedGameType == 'All' 
                  ? 'No custom quizzes yet'
                  : 'No $_selectedGameType quizzes yet',
              style: AppTheme.headlineSmall.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              'Create your own quiz questions and\nchallenge your friends!',
              style: AppTheme.bodyLarge.copyWith(
                color: Colors.grey[500],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceXL),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomQuizBuilderScreen(
                      gameType: 'Everyday Tricks',
                      gameTitle: 'My First Custom Quiz',
                      category: 'Custom',
                      isOnlineMode: false,
                    ),
                  ),
                ).then((_) {
                  _loadSavedQuizzes();
                });
              },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Create Your First Quiz'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceLG,
                  vertical: AppTheme.spaceMD,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      itemCount: filteredQuizzes.length,
      itemBuilder: (context, index) {
        return _buildQuizCard(filteredQuizzes[index], index);
      },
    );
  }

  Widget _buildQuizCard(SavedCustomQuiz quiz, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                  child: Icon(
                    _getGameTypeIcon(quiz.gameType),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.gameTitle,
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceSM,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha:0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                            ),
                            child: Text(
                              quiz.gameType,
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          Text(
                            '${quiz.questions.length} questions',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
                      Text(
                        'Created ${_formatDate(quiz.createdAt)}',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _editQuiz(quiz),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _deleteQuiz(index),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red[600],
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM),
                ElevatedButton.icon(
                  onPressed: () => _playQuiz(quiz),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Play'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                  ),
                ),
              ],
            ),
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

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

// Data model for saved custom quiz
class SavedCustomQuiz {
  final String gameType;
  final String gameTitle;
  final String category;
  final bool isOnlineMode;
  final List<CustomQuestion> questions;
  final DateTime createdAt;

  SavedCustomQuiz({
    required this.gameType,
    required this.gameTitle,
    required this.category,
    required this.isOnlineMode,
    required this.questions,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'gameType': gameType,
      'gameTitle': gameTitle,
      'category': category,
      'isOnlineMode': isOnlineMode,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static SavedCustomQuiz fromJson(Map<String, dynamic> json) {
    return SavedCustomQuiz(
      gameType: json['gameType'],
      gameTitle: json['gameTitle'],
      category: json['category'],
      isOnlineMode: json['isOnlineMode'],
      questions: (json['questions'] as List)
          .map((q) => CustomQuestion.fromJson(q))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}