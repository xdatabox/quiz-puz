import 'package:flutter/material.dart';
import 'dart:ui';
import 'design_system.dart';
import 'game_types_screen.dart';
import 'dart:math' as math;

class LeaderboardScreen extends StatefulWidget {
  final bool isEmbedded;
  
  const LeaderboardScreen({super.key, this.isEmbedded = false});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _podiumController;
  late AnimationController _floatingController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _podiumAnimation;
  late Animation<double> _floatingAnimation;
  late List<Animation<double>> _cardAnimations;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _podiumController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    )..repeat();
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    ));
    
    _podiumAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _podiumController,
      curve: Curves.elasticOut,
    ));
    
    _floatingAnimation = CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    );
    
    // Staggered animations for player cards
    _cardAnimations = List.generate(10, (index) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          0.4 + (0.05 * index),
          0.7 + (0.05 * index),
          curve: Curves.elasticOut,
        ),
      ));
    });
    
    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 800), () {
      _podiumController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _podiumController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPlayers = [
      {
        'name': 'Alex "Lightning" Johnson',
        'points': 2840,
        'avatar': '⚡',
        'rank': 1,
        'streak': 12,
        'badges': ['🏆', '🔥', '🎯'],
        'level': 'Grandmaster',
        'country': '🇺🇸',
      },
      {
        'name': 'Sarah "Quantum" Chen',
        'points': 2635,
        'avatar': '🧠',
        'rank': 2,
        'streak': 8,
        'badges': ['🥇', '💎', '🚀'],
        'level': 'Master',
        'country': '🇨🇳',
      },
      {
        'name': 'Mike "Prodigy" Wilson',
        'points': 2410,
        'avatar': '🎓',
        'rank': 3,
        'streak': 15,
        'badges': ['🥉', '⭐', '🎖️'],
        'level': 'Expert',
        'country': '🇬🇧',
      },
    ];

    final otherPlayers = [
      {'name': 'Emma "Phoenix" Davis', 'points': 2280, 'avatar': '🔥', 'rank': 4, 'streak': 6, 'level': 'Expert', 'country': '🇨🇦'},
      {'name': 'John "Sage" Smith', 'points': 2150, 'avatar': '🧙‍♂️', 'rank': 5, 'streak': 4, 'level': 'Expert', 'country': '🇦🇺'},
      {'name': 'Lisa "Ninja" Brown', 'points': 2050, 'avatar': '🥷', 'rank': 6, 'streak': 9, 'level': 'Advanced', 'country': '🇩🇪'},
      {'name': 'You', 'points': 1980, 'avatar': '🎮', 'rank': 7, 'streak': 3, 'level': 'Advanced', 'country': '🌍', 'isCurrentUser': true},
      {'name': 'Tom "Blaze" Garcia', 'points': 1850, 'avatar': '💥', 'rank': 8, 'streak': 2, 'level': 'Advanced', 'country': '🇪🇸'},
      {'name': 'Amy "Spark" White', 'points': 1720, 'avatar': '✨', 'rank': 9, 'streak': 7, 'level': 'Intermediate', 'country': '🇫🇷'},
      {'name': 'Chris "Storm" Lee', 'points': 1650, 'avatar': '⛈️', 'rank': 10, 'streak': 1, 'level': 'Intermediate', 'country': '🇰🇷'},
    ];

    Widget content = Stack(
      children: [
        // Floating background elements
        ..._buildFloatingElements(),
        
        FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(widget.isEmbedded ? AppTheme.spaceSM : AppTheme.spaceXL),
            child: Column(
              children: [
                // Hero Statistics Section
                _buildHeroSection(),
                
                const SizedBox(height: AppTheme.space2XL),
                
                // 3D Championship Podium
                AnimatedBuilder(
                  animation: _podiumAnimation,
                  child: _build3DChampionshipPodium(topPlayers),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 0.8 + (0.2 * _podiumAnimation.value),
                      child: Opacity(
                        opacity: _podiumAnimation.value.clamp(0.0, 1.0),
                        child: child!,
                      ),
                    );
                  },
                ),

                const SizedBox(height: AppTheme.space3XL),

                // Section Header with competitive stats
                _buildSectionHeader(),
                
                const SizedBox(height: AppTheme.spaceSM),

                // Enhanced Player Rankings
                ...otherPlayers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final player = entry.value;
                  
                  return AnimatedBuilder(
                    animation: _cardAnimations[index],
                    builder: (context, child) {
                      final slideOffset = 50 * (1 - _cardAnimations[index].value);
                      return Transform.translate(
                        offset: Offset(index % 2 == 0 ? -slideOffset : slideOffset, 0),
                        child: Opacity(
                          opacity: _cardAnimations[index].value.clamp(0.0, 1.0),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
                            child: _buildEnhancedPlayerCard(player, index),
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              _buildModernHeader(),
              Expanded(child: content),
            ],
          ),
        ),
        ),
      ),
      floatingActionButton: _buildModernFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  List<Widget> _buildFloatingElements() {
    return List.generate(12, (index) {
      return AnimatedBuilder(
        animation: _floatingAnimation,
        builder: (context, child) {
          final angle = (_floatingAnimation.value * 2 * math.pi) + (index * 0.5);
          final offset = math.sin(angle) * (10 + index * 3);
          final icons = ['🏆', '🥇', '🥈', '🥉', '⭐', '🔥', '💎', '🎯', '🚀', '⚡', '👑', '🎖️'];
          return Positioned(
            top: 60 + (index * 70) + offset,
            left: index % 2 == 0 ? -15 : null,
            right: index % 2 == 1 ? -15 : null,
            child: Opacity(
              opacity: 0.05 + (0.03 * math.sin(_floatingAnimation.value * 2 * math.pi + index * 0.3)),
              child: Text(
                icons[index % icons.length],
                style: TextStyle(
                  fontSize: 20 + (index % 3) * 8,
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Row(
        children: [
          MagicCard(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            width: 48,
            height: 48,
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppTheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Champions Arena',
                  style: AppTheme.headlineLarge.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Global Elite Leaderboard',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space2XL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha:0.1),
            offset: const Offset(0, 15),
            blurRadius: 40,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha:0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Column(
              children: [
                // Header with trophy
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceMD),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFB800)]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withValues(alpha:0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Text('👑', style: TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: AppTheme.spaceMD),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Season 2024',
                          style: AppTheme.headlineLarge.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Winter Championship',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.space2XL),
                
                // Stats grid
                Row(
                  children: [
                    Expanded(child: _buildStatCard('1.2M+', 'Total Players', '👥')),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(child: _buildStatCard('48hr', 'Time Left', '⏰')),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(child: _buildStatCard('₿0.5', 'Prize Pool', '💰')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, String emoji) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha:0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.primary.withValues(alpha:0.1)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            value,
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTheme.labelMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Gradient for top-3 podium cards (non-kiddish, premium look)
  LinearGradient _getPodiumCardGradient(int position) {
    switch (position) {
      case 1: // Gold theme
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFEF7),
            Color(0xFFFFFAE6),
            Color(0xFFFFFCF0),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      case 2: // Silver theme
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFCFCFC),
            Color(0xFFF7F7F7),
            Color(0xFFF9F9F9),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      case 3: // Bronze theme
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFEFBF7),
            Color(0xFFFDF6F0),
            Color(0xFFFEF9F3),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xFFFAFAFA),
          ],
        );
    }
  }

  Widget _buildModernPodiumPlayer(Map<String, dynamic> player, int position) {
    final isFirst = position == 1;
    final sizes = {1: 75.0, 2: 65.0, 3: 65.0};
    final crownColors = {
      1: const Color(0xFFFFD700), // Gold
      2: const Color(0xFFC0C0C0), // Silver
      3: const Color(0xFFCD7F32), // Bronze
    };

    return Container(
      width: sizes[position]! + 20,
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: _getPodiumCardGradient(position),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(
          color: crownColors[position]!.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: crownColors[position]!.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.7),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle inner radial highlight
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.6),
                    radius: 0.9,
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Foreground content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isFirst)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    color: crownColors[position],
                    size: 28,
                  ),
                ),

              // Avatar
              Container(
                width: sizes[position]!,
                height: sizes[position]!,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      crownColors[position]!.withValues(alpha: 0.2),
                      crownColors[position]!.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(
                    color: crownColors[position]!,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: crownColors[position]!.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      player['avatar'],
                      style: TextStyle(
                        fontSize: isFirst ? 22 : 18,
                        fontWeight: FontWeight.w700,
                        color: crownColors[position],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Position Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: crownColors[position],
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  boxShadow: [
                    BoxShadow(
                      color: crownColors[position]!.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '$position',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isFirst ? 14 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Name
              Text(
                (player['name'] as String).split(' ')[0],
                style: TextStyle(
                  fontSize: isFirst ? 14 : 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              // Points
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      crownColors[position]!.withValues(alpha: 0.15),
                      crownColors[position]!.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                  border: Border.all(
                    color: crownColors[position]!.withValues(alpha: 0.3),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  '${player['points']}',
                  style: TextStyle(
                    fontSize: isFirst ? 12 : 10,
                    fontWeight: FontWeight.w600,
                    color: crownColors[position],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build3DChampionshipPodium(List<Map<String, dynamic>> topPlayers) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Second place
          if (topPlayers.length > 1)
            _buildModernPodiumPlayer(topPlayers[1], 2),
          // First place (center, taller)
          if (topPlayers.isNotEmpty)
            _buildModernPodiumPlayer(topPlayers[0], 1),
          // Third place
          if (topPlayers.length > 2)
            _buildModernPodiumPlayer(topPlayers[2], 3),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: AppTheme.glassGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: const Icon(
              Icons.leaderboard_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Global Rankings',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Compete with players worldwide',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedPlayerCard(Map<String, dynamic> player, int index) {
    final isCurrentUser = player['isCurrentUser'] == true;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: isCurrentUser ? AppTheme.primaryGradient : AppTheme.glassGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: isCurrentUser ? AppTheme.primary : AppTheme.glassBorder,
          width: isCurrentUser ? 2 : 1,
        ),
        boxShadow: isCurrentUser ? AppTheme.shadowFloating : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isCurrentUser ? Colors.white : AppTheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Center(
              child: Text(
                '${player['rank']}',
                style: AppTheme.titleMedium.copyWith(
                  color: isCurrentUser ? AppTheme.primary : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrentUser ? Colors.white.withValues(alpha: 0.2) : AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Center(
              child: Text(
                player['avatar'] as String,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          
          // Player info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player['name'] as String,
                  style: AppTheme.titleMedium.copyWith(
                    color: isCurrentUser ? Colors.white : AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${player['level']} • ${player['streak']} day streak',
                  style: AppTheme.bodySmall.copyWith(
                    color: isCurrentUser ? Colors.white.withValues(alpha: 0.8) : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Points
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceMD,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              color: isCurrentUser ? Colors.white.withValues(alpha: 0.2) : AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            ),
            child: Text(
              '${player['points']}',
              style: AppTheme.titleMedium.copyWith(
                color: isCurrentUser ? Colors.white : AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernFAB() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha:0.3),
            offset: const Offset(0, 8),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(
                color: AppTheme.glassWhite,
                width: 2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GameTypesScreen(),
                    ),
                  );
                },
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
