import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'design_system.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _celebrationController;
  late AnimationController _floatingController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _floatingAnimation;
  late List<AnimationController> _podiumControllers;
  late List<Animation<double>> _podiumAnimations;
  late List<AnimationController> _cardControllers;
  late List<Animation<double>> _cardAnimations;

  // Sample data for top 3 winners
  final List<Map<String, dynamic>> topWinners = [
    {
      'name': 'Alex Johnson',
      'score': '2840',
      'position': 1,
      'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      'country': 'USA'
    },
    {
      'name': 'Sarah Chen',
      'score': '2566',
      'position': 2,
      'avatar': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
      'country': 'Canada'
    },
    {
      'name': 'Mike Rodriguez',
      'score': '2410',
      'position': 3,
      'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
      'country': 'Spain'
    },
  ];

  // Complete leaderboard
  final List<Map<String, dynamic>> allRankings = [
    {
      'name': 'Alex Johnson',
      'score': '2840',
      'position': 1,
      'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      'country': 'USA',
      'isCurrentUser': false
    },
    {
      'name': 'Sarah Chen',
      'score': '2566',
      'position': 2,
      'avatar': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
      'country': 'Canada',
      'isCurrentUser': false
    },
    {
      'name': 'Mike Rodriguez',
      'score': '2410',
      'position': 3,
      'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
      'country': 'Spain',
      'isCurrentUser': false
    },
    {
      'name': 'Emma Davis',
      'score': '2355',
      'position': 4,
      'avatar': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
      'country': 'UK',
      'isCurrentUser': false
    },
    {
      'name': 'John Smith',
      'score': '2290',
      'position': 5,
      'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop&crop=face',
      'country': 'Australia',
      'isCurrentUser': false
    },
    {
      'name': 'Lisa Brown',
      'score': '2225',
      'position': 6,
      'avatar': 'https://images.unsplash.com/photo-1544725176-7c40e5a71c5e?w=150&h=150&fit=crop&crop=face',
      'country': 'Germany',
      'isCurrentUser': false
    },
    {
      'name': 'You',
      'score': '2160',
      'position': 7,
      'avatar': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&h=150&fit=crop&crop=face',
      'country': 'Your Country',
      'isCurrentUser': true
    },
    {
      'name': 'Tom Garcia',
      'score': '2095',
      'position': 8,
      'avatar': 'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=150&h=150&fit=crop&crop=face',
      'country': 'Mexico',
      'isCurrentUser': false
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );

    _floatingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.linear),
    );

    // Podium animations
    _podiumControllers = List.generate(3, (index) => AnimationController(
      duration: Duration(milliseconds: 600 + (index * 200)),
      vsync: this,
    ));

    _podiumAnimations = _podiumControllers.map((controller) => 
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.bounceOut),
      )
    ).toList();

    // Card animations
    _cardControllers = List.generate(allRankings.length, (index) => AnimationController(
      duration: Duration(milliseconds: 300 + (index * 100)),
      vsync: this,
    ));

    _cardAnimations = _cardControllers.map((controller) => 
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      )
    ).toList();
  }

  void _startAnimations() {
    _fadeController.forward();
    
    Future.delayed(const Duration(milliseconds: 300), () {
      _celebrationController.repeat(reverse: true);
      _floatingController.repeat();
      
      // Start podium animations with stagger
      for (int i = 0; i < _podiumControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 200), () {
          _podiumControllers[i].forward();
        });
      }
      
      // Start card animations with stagger
      for (int i = 0; i < _cardControllers.length; i++) {
        Future.delayed(Duration(milliseconds: 800 + (i * 100)), () {
          _cardControllers[i].forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _celebrationController.dispose();
    _floatingController.dispose();
    for (final controller in _podiumControllers) {
      controller.dispose();
    }
    for (final controller in _cardControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF667EEA).withValues(alpha:0.8),
              const Color(0xFF764BA2).withValues(alpha:0.9),
              AppTheme.backgroundPrimary,
            ],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.5,
              colors: [
                Colors.white.withValues(alpha:0.1),
                Colors.transparent,
                Colors.black.withValues(alpha:0.1),
              ],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Stack(
                children: [
                  // Floating celebration particles
                  ..._buildFloatingParticles(),
                  
                  // Main content
                  Column(
                    children: [
                      _buildEnhancedHeader(),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              _buildCelebrationPodium(),
                              const SizedBox(height: 30),
                              _buildTopRankingsSection(),
                              const SizedBox(height: 100),
                            ],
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
      ),
    );
  }

  List<Widget> _buildFloatingParticles() {
    return List.generate(15, (index) {
      return AnimatedBuilder(
        animation: _floatingController,
        builder: (context, child) {
          final offsetY = math.sin(_floatingAnimation.value * 2 * math.pi + index) * 10;
          final offsetX = math.cos(_floatingAnimation.value * 2 * math.pi + index * 0.5) * 5;
          
          return Positioned(
            left: 30.0 + (index * 25.0) % (MediaQuery.of(context).size.width - 60),
            top: 100.0 + (index * 40.0) % 400 + offsetY,
            child: Transform.translate(
              offset: Offset(offsetX, 0),
              child: Opacity(
                opacity: 0.6,
                child: Icon(
                  index % 3 == 0 ? Icons.star : index % 3 == 1 ? Icons.emoji_events : Icons.diamond,
                  color: [
                    const Color(0xFFFFD700),
                    const Color(0xFFFF6B6B),
                    const Color(0xFF4ECDC4),
                    const Color(0xFF45B7D1),
                    const Color(0xFFFFA726),
                  ][index % 5],
                  size: 12 + (index % 3) * 4,
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildEnhancedHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha:0.9),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha:0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF667EEA),
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667EEA).withValues(alpha:0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Text(
              'Rankings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildCelebrationPodium() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Celebration header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _celebrationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_celebrationAnimation.value * 0.2),
                    child: const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 30,
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              const Text(
                'Top Champions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedBuilder(
                animation: _celebrationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_celebrationAnimation.value * 0.2),
                    child: const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 30,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 30),
          
          // Podium with winners
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                // Background podium steps
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildPodiumStep(2, 80, const Color(0xFFC0C0C0)),
                      _buildPodiumStep(1, 100, const Color(0xFFFFD700)),
                      _buildPodiumStep(3, 60, const Color(0xFFCD7F32)),
                    ],
                  ),
                ),
                
                // Winner avatars
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: _buildWinnerAvatar(topWinners[1], 1),
                      ),
                      _buildWinnerAvatar(topWinners[0], 0),
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: _buildWinnerAvatar(topWinners[2], 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumStep(int position, double height, Color color) {
    return AnimatedBuilder(
      animation: _podiumAnimations[position - 1],
      builder: (context, child) {
        return Transform.scale(
          scale: _podiumAnimations[position - 1].value,
          child: Container(
            width: 80,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color,
                  color.withValues(alpha:0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha:0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$position',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha:0.3),
                      offset: const Offset(1, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWinnerAvatar(Map<String, dynamic> winner, int animationIndex) {
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFC0C0C0), // Silver
      const Color(0xFFCD7F32), // Bronze
    ];
    
    return AnimatedBuilder(
      animation: _podiumAnimations[animationIndex],
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _podiumAnimations[animationIndex].value)),
          child: Container(
            width: winner['position'] == 1 ? 85 : 75,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: _getWinnerCardGradient(winner['position']),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors[winner['position'] - 1].withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors[winner['position'] - 1].withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.8),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Subtle radial highlight background inside the card
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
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
                // Trophy for first place
                if (winner['position'] == 1)
                  AnimatedBuilder(
                    animation: _celebrationController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _celebrationAnimation.value * 0.1,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Icon(
                            Icons.emoji_events,
                            color: colors[winner['position'] - 1],
                            size: 28,
                          ),
                        ),
                      );
                    },
                  ),
                
                // Avatar
                Container(
                  width: winner['position'] == 1 ? 60 : 50,
                  height: winner['position'] == 1 ? 60 : 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors[winner['position'] - 1].withValues(alpha: 0.2),
                        colors[winner['position'] - 1].withValues(alpha: 0.1),
                      ],
                    ),
                    border: Border.all(
                      color: colors[winner['position'] - 1],
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors[winner['position'] - 1].withValues(alpha: 0.4),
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
                    child: ClipOval(
                      child: Image.network(
                        winner['avatar'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: colors[winner['position'] - 1].withValues(alpha:0.2),
                            child: Center(
                              child: Text(
                                winner['name'].split(' ').map((n) => n[0]).join(),
                                style: TextStyle(
                                  fontSize: winner['position'] == 1 ? 18 : 16,
                                  fontWeight: FontWeight.bold,
                                  color: colors[winner['position'] - 1],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Name
                Text(
                  winner['name'].split(' ')[0],
                  style: TextStyle(
                    fontSize: winner['position'] == 1 ? 13 : 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                  textAlign: TextAlign.center,
                ),
                
                // Score
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors[winner['position'] - 1].withValues(alpha: 0.15),
                        colors[winner['position'] - 1].withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: colors[winner['position'] - 1].withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    winner['score'],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: colors[winner['position'] - 1],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
          ),
        );
      },
    );
  }

  Widget _buildTopRankingsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
       
          const SizedBox(height: 15),
          
          // All rankings
          ...List.generate(allRankings.length, (index) {
            final ranking = allRankings[index];
            final isTop3 = ranking['position'] <= 3;
            
            return AnimatedBuilder(
              animation: _cardAnimations[index],
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 30 * (1 - _cardAnimations[index].value)),
                  child: Opacity(
                    opacity: _cardAnimations[index].value.clamp(0.0, 1.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: _buildRankingCard(ranking, isTop3),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRankingCard(Map<String, dynamic> ranking, bool isTop3) {
    final isCurrentUser = ranking['isCurrentUser'] ?? false;
    final position = ranking['position'];
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: _getCardGradient(position, isCurrentUser, isTop3),
        borderRadius: BorderRadius.circular(16),
        border: isCurrentUser ? Border.all(
          color: const Color(0xFF667EEA), 
          width: 2,
        ) : Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isTop3 
                ? _getPositionColor(position).withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.08),
            blurRadius: isTop3 ? 15 : 12,
            offset: const Offset(0, 4),
          ),
          if (isCurrentUser)
            BoxShadow(
              color: const Color(0xFF667EEA).withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Row(
        children: [
          // Position
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: _getPositionGradient(ranking['position'], isTop3),
              shape: BoxShape.circle,
              boxShadow: isTop3 ? [
                BoxShadow(
                  color: _getPositionColor(ranking['position']).withValues(alpha:0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.8),
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ] : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: isTop3 && ranking['position'] <= 3
                  ? const Icon(
                      Icons.emoji_events,
                      color: Colors.white,
                      size: 20,
                    )
                  : Text(
                      '${ranking['position']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Avatar
          Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isTop3 
                  ? LinearGradient(
                      colors: [
                        _getPositionColor(ranking['position']).withValues(alpha: 0.3),
                        _getPositionColor(ranking['position']).withValues(alpha: 0.1),
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        Colors.grey.withValues(alpha: 0.2),
                        Colors.grey.withValues(alpha: 0.1),
                      ],
                    ),
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: Image.network(
                  ranking['avatar'],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFF667EEA).withValues(alpha:0.1),
                      child: Center(
                        child: Text(
                          ranking['name'].split(' ').map((n) => n[0]).join(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF667EEA),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Name and info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ranking['name'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ranking['country'],
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isTop3 
                    ? [
                        const Color(0xFF667EEA).withValues(alpha: 0.15),
                        const Color(0xFF764BA2).withValues(alpha: 0.1),
                      ]
                    : [
                        const Color(0xFF667EEA).withValues(alpha: 0.08),
                        const Color(0xFF667EEA).withValues(alpha: 0.05),
                      ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF667EEA).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Text(
              ranking['score'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isTop3 
                    ? const Color(0xFF667EEA)
                    : const Color(0xFF667EEA).withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPositionColor(int position) {
    switch (position) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return const Color(0xFF94A3B8);
    }
  }

  LinearGradient _getCardGradient(int position, bool isCurrentUser, bool isTop3) {
    if (isCurrentUser) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF8FAFF),
          Color(0xFFE8F2FF),
          Color(0xFFF0F7FF),
        ],
      );
    }
    
    if (isTop3) {
      switch (position) {
        case 1:
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFDF7),
              Color(0xFFFFF9E6),
              Color(0xFFFFFBF0),
            ],
          );
        case 2:
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFAFAFA),
              Color(0xFFF5F5F5),
              Color(0xFFF8F8F8),
            ],
          );
        case 3:
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFDF9F5),
              Color(0xFFFBF4ED),
              Color(0xFFFEF7F1),
            ],
          );
        default:
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFCFCFC),
              Color(0xFFFFFFFF),
            ],
          );
      }
    }
    
    // Default gradient for non-top3 positions
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFFFAFAFA),
        Color(0xFFFFFFFF),
      ],
    );
  }

  LinearGradient _getPositionGradient(int position, bool isTop3) {
    if (!isTop3) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF9CA3AF),
          Color(0xFF6B7280),
        ],
      );
    }
    
    switch (position) {
      case 1:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE135),
            Color(0xFFFFD700),
            Color(0xFFB8860B),
          ],
        );
      case 2:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE5E5E5),
            Color(0xFFC0C0C0),
            Color(0xFF9C9C9C),
          ],
        );
      case 3:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDEB887),
            Color(0xFFCD7F32),
            Color(0xFFA0522D),
          ],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9CA3AF),
            Color(0xFF6B7280),
          ],
        );
    }
  }

  LinearGradient _getWinnerCardGradient(int position) {
    switch (position) {
      case 1:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFEF7),
            Color(0xFFFFFAE6),
            Color(0xFFFFFCF0),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        );
      case 2:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFCFCFC),
            Color(0xFFF8F8F8),
            Color(0xFFFAFAFA),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        );
      case 3:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFEFBF7),
            Color(0xFFFDF6F0),
            Color(0xFFFEF9F3),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFAFAFA),
          ],
        );
    }
  }
}
