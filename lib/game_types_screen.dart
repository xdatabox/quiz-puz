// Core Flutter framework and Material Design components
import 'package:flutter/material.dart';
// Navigation to new game creation screen
import 'new_game_screen.dart';
// Navigation to custom quiz manager
import 'custom_quiz_manager_screen.dart';
// App-wide design system and theming
import 'design_system.dart';
// UI effects and blur functionality
import 'dart:ui';
// Mathematical operations for animations
import 'dart:math' as math;

/// Game types selection screen displaying available quiz categories
/// Features animated card layouts and smooth transitions to game creation
/// Provides visual game statistics and difficulty indicators
class GameTypesScreen extends StatefulWidget {
  const GameTypesScreen({super.key});

  @override
  State<GameTypesScreen> createState() => _GameTypesScreenState();
}

/// Private state class managing game type animations and selection
class _GameTypesScreenState extends State<GameTypesScreen> with TickerProviderStateMixin {
  // Animation controllers for smooth UI transitions
  late AnimationController _animationController;   // Main screen entrance animation
  late AnimationController _floatingController;    // Floating element animations
  late List<Animation<double>> _cardAnimations;    // Individual card entrance effects
  late Animation<double> _heroAnimation;           // Hero transition animation
  late Animation<double> _floatingAnimation;       // Background floating elements
  int selectedIndex = -1;                          // Currently selected game type index

  // Static data for available game types with their properties and metadata
  final List<Map<String, dynamic>> gameTypes = [
    {
      'title': 'Everyday Tricks',
      'subtitle': '',
      'description': 'Quick trivia about everyday life. 🧠',
      'icon': Icons.lightbulb_rounded,
      'gradient': [const Color(0xFFFF9A56), const Color(0xFFFF6B35)],
      'stats': {'questions': '20', 'time': '5min', 'difficulty': 'Medium'},
      'achievements': 3,
      'players': '24.5K',
    },
    {
      'title': 'What happened?',
      'subtitle': '',
      'description': 'Guess the outcome from a short scenario. 🤔',
      'icon': Icons.history_rounded,
      'gradient': [const Color(0xFF56CCF2), const Color(0xFF2F80ED)],
      'stats': {'questions': '15', 'time': '4min', 'difficulty': 'Mixed'},
      'achievements': 5,
      'players': '18.2K',
    },
    {
      'title': 'One is Correct',
      'subtitle': '',
      'description': 'Choose the single correct option. ✅',
      'icon': Icons.check_circle_rounded,
      'gradient': [const Color(0xFF6BCF7F), const Color(0xFF4D9DE0)],
      'stats': {'questions': '10', 'time': '3min', 'difficulty': 'Hard'},
      'achievements': 8,
      'players': '41.8K',
    },
    {
      'title': 'Get to know',
      'subtitle': '',
      'description': 'Fun icebreakers & mini-profile questions. 💬',
      'icon': Icons.school_rounded,
      'gradient': [const Color(0xFF4285F4), const Color(0xFF1976D2)],
      'stats': {'questions': '25', 'time': '7min', 'difficulty': 'Educational'},
      'achievements': 6,
      'players': '32.1K',
    },
    {
      'title': 'Custom Quiz',
      'subtitle': 'CREATE',
      'description': 'Design your own questions & answers. 🎨',
      'icon': Icons.edit_note_rounded,
      'gradient': [const Color(0xFFE91E63), const Color(0xFF9C27B0)],
      'stats': {'questions': 'Your choice', 'time': 'Custom', 'difficulty': 'Your level'},
      'achievements': 0,
      'players': 'For creators!',
      'isCustomQuiz': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();
    
    _heroAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );
    
    _floatingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );
    
    // Staggered animations for cards
    _cardAnimations = List.generate(gameTypes.length, (index) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          0.2 + (0.1 * index),
          0.6 + (0.1 * index),
          curve: Curves.elasticOut,
        ),
      ));
    });
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _floatingController.dispose();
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
          child: Stack(
          children: [
            // Background floating elements
            ..._buildFloatingElements(),
            
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Hero Header
                    AnimatedBuilder(
                      animation: _heroAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -30 * (1 - _heroAnimation.value)),
                          child: Opacity(
                            opacity: _heroAnimation.value.clamp(0.0, 1.0),
                            child: _buildHeroHeader(),
                          ),
                        );
                      },
                    ),
                    
                    // Game Modes Content
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLG),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Stats Bar
                          AnimatedBuilder(
                            animation: _heroAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, 20 * (1 - _heroAnimation.value)),
                                child: Opacity(
                                  opacity: _heroAnimation.value.clamp(0.0, 1.0),
                                  child: _buildStatsBar(),
                                ),
                              );
                            },
                          ),
                          
                          const SizedBox(height: AppTheme.space2XL),
                          
                          // Game Types List
                          ...gameTypes.asMap().entries.map((entry) {
                            final index = entry.key;
                            final gameType = entry.value;
                            return AnimatedBuilder(
                              animation: _cardAnimations[index],
                              builder: (context, child) {
                                final scale = 0.8 + (0.2 * _cardAnimations[index].value);
                                return Transform.scale(
                                  scale: scale,
                                  child: Transform.translate(
                                    offset: Offset(0, 50 * (1 - _cardAnimations[index].value)),
                                    child: Opacity(
                                      opacity: _cardAnimations[index].value.clamp(0.0, 1.0),
                                      child: Padding(
                                        padding: const EdgeInsets.only(bottom: AppTheme.spaceLG),
                                        child: _buildCreativeGameCard(gameType, index),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                          
                          const SizedBox(height: AppTheme.space2XL),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  List<Widget> _buildFloatingElements() {
    return List.generate(6, (index) {
      return AnimatedBuilder(
        animation: _floatingAnimation,
        builder: (context, child) {
          final offset = math.sin(_floatingAnimation.value * 2 * math.pi + index) * 10;
          return Positioned(
            top: 100 + (index * 80) + offset,
            right: -20 + (index % 2 == 0 ? -10 : 10),
            child: Opacity(
              opacity: 0.1,
              child: Container(
                width: 40 + (index % 3) * 20,
                height: 40 + (index % 3) * 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha:0.3),
                      AppTheme.primaryLight.withValues(alpha:0.3),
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

  Widget _buildHeroHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLG, AppTheme.spaceMD, AppTheme.spaceLG, AppTheme.spaceMD),
      child: Row(
        children: [
          // Back button
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary, size: 20),
            ),
          ),
          const Expanded(
            child: Text(
              'Game Types',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 40), // Balance for back button
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.glassWhite, AppTheme.glassWhite.withValues(alpha:0.8)],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('🏆', '1.2M+', 'Players'),
          _buildStatDivider(),
          _buildStatItem('⚡', '24/7', 'Available'),
          _buildStatDivider(),
          _buildStatItem('🎯', '95%', 'Accuracy'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, String label) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: AppTheme.spaceXS),
            Text(
              value,
              style: AppTheme.headlineMedium.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: AppTheme.labelMedium.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.glassBorder.withValues(alpha:0.0),
            AppTheme.glassBorder,
            AppTheme.glassBorder.withValues(alpha:0.0),
          ],
        ),
      ),
    );
  }

  Widget _buildCreativeGameCard(Map<String, dynamic> gameType, int index) {
    final isSelected = selectedIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
        Future.delayed(const Duration(milliseconds: 200), () {
          _navigateToNewGame();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: Matrix4.diagonal3Values(
          isSelected ? 0.98 : 1.0,
          isSelected ? 0.98 : 1.0,
          1.0,
        ),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            boxShadow: [
              BoxShadow(
                color: gameType['gradient'][0].withValues(alpha:0.3),
                offset: const Offset(0, 10),
                blurRadius: 30,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      gameType['gradient'][0].withValues(alpha:0.9),
                      gameType['gradient'][1].withValues(alpha:0.8),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha:0.2)),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                ),
                child: Stack(
                  children: [
                    // Background pattern
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha:0.1),
                        ),
                      ),
                    ),
                    
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceLG),
                      child: Row(
                        children: [
                          // Left content
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Subtitle (optional)
                                if ((gameType['subtitle'] as String).isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppTheme.spaceMD,
                                      vertical: AppTheme.spaceXS,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha:0.2),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                    ),
                                    child: Text(
                                      gameType['subtitle'],
                                      style: AppTheme.labelSmall.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.spaceXS),
                                ],
                                
                                // Title
                                Text(
                                  gameType['title'],
                                  style: AppTheme.headlineLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1,
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spaceXS),
                                
                                // Description
                                Expanded(
                                  child: Text(
                                    gameType['description'],
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.white.withValues(alpha:0.9),
                                      height: 1.4,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                
                                // Stats row
                                Row(
                                  children: [
                                    _buildMiniStat(Icons.group_rounded, gameType['players']),
                                    const SizedBox(width: AppTheme.spaceMD),
                                    _buildMiniStat(Icons.stars_rounded, '${gameType['achievements']}'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          // Right icon section
                          Expanded(
                            flex: 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha:0.2),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withValues(alpha:0.3)),
                                  ),
                                  child: Icon(
                                    gameType['icon'],
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spaceMD),
                                
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.spaceSM,
                                    vertical: AppTheme.spaceXS,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha:0.2),
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                  ),
                                  child: Text(
                                    'Start →',
                                    style: AppTheme.labelSmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white.withValues(alpha:0.8),
          size: 14,
        ),
        const SizedBox(width: AppTheme.spaceXS),
        Text(
          value,
          style: AppTheme.labelSmall.copyWith(
            color: Colors.white.withValues(alpha:0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _navigateToNewGame() {
    if (selectedIndex >= 0 && selectedIndex < gameTypes.length) {
      final selectedGame = gameTypes[selectedIndex];
      
      if (selectedGame['isCustomQuiz'] == true) {
        // Navigate to custom quiz manager
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CustomQuizManagerScreen(),
          ),
        );
      } else {
        // Navigate to existing game creation flow
        final selectedGameType = selectedGame['title'];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewGameScreen(gameType: selectedGameType),
          ),
        );
      }
    }
  }
}