import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math' as math;
import 'game_types_screen.dart';
import 'design_system.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late AnimationController _celebrationController;
  late AnimationController _floatingController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    )..repeat();
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _celebrationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.easeInOut,
    ));
    
    _floatingAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _celebrationController.dispose();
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
          child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Modern Header
                _buildModernHeader(),

                // Modern Tab Bar
                _buildModernTabBar(),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildQuizTab(),
                      _buildPersonalStatisticsTab(),
                      _buildActivityTab(),
                      _buildTop100Tab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              onTap: () => Navigator.pop(context),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Statistics',
            style: AppTheme.headlineLarge.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 40, height: 40),
        ],
      ),
    );
  }

  Widget _buildModernTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 3),
            blurRadius: 8,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryLight],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.all(4),
          labelColor: Colors.white,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: AppTheme.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          unselectedLabelStyle: AppTheme.labelMedium,
          tabs: const [
            Tab(
              icon: Icon(Icons.quiz_rounded, color: Color(0xFF6C63FF)),
              text: 'Quiz',
            ),
            Tab(
              icon: Icon(Icons.book_rounded, color: Color(0xFF00E676)),
              text: 'Story',
            ),
            Tab(
              icon: Icon(Icons.timeline_rounded, color: Color(0xFF2196F3)),
              text: 'Activity',
            ),
            Tab(
              icon: Icon(Icons.emoji_events_rounded, color: Color(0xFFFF9800)),
              text: 'Top 100',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizTab() {
    final isTabletLand = ResponsiveLayout.isTabletLandscape(context);
    final statsCols = isTabletLand ? 4 : 3;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Everyday Stats',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          // Better grid layout for stats
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: statsCols,
            mainAxisSpacing: AppTheme.spaceSM,
            crossAxisSpacing: AppTheme.spaceSM,
            childAspectRatio: 0.85,
            children: [
              _buildSimpleStatCard('450', 'Total Score', '(game score/ number of games)'),
              _buildSimpleStatCard('96', 'Best Score', ''),
              _buildSimpleStatCard('255', 'Games Played', ''),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLG),
          Text(
            'Personal Statistics',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          // Better grid layout for personal stats
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: statsCols,
            mainAxisSpacing: AppTheme.spaceSM,
            crossAxisSpacing: AppTheme.spaceSM,
            childAspectRatio: 0.85,
            children: [
              _buildSimpleStatCard('24', 'Games Won', ''),
              _buildSimpleStatCard('89', 'Personal Best', ''),
              _buildSimpleStatCard('7th', 'Avg. Rank', ''),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLG),
          Text(
            'Preferred Categories',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: statsCols,
              mainAxisSpacing: AppTheme.spaceSM,
              crossAxisSpacing: AppTheme.spaceSM,
              childAspectRatio: 2.2,
              children: [
                _buildCategoryChip('History', '10%', AppTheme.primaryLight),
                _buildCategoryChip('Geography', '23%', AppTheme.primary),
                _buildCategoryChip('Maths', '7%', AppTheme.primarySoft),
                _buildCategoryChip('English', '30%', AppTheme.primary),
                _buildCategoryChip('Politics', '12%', AppTheme.primaryLight),
                _buildCategoryChip('Tech', '18%', AppTheme.primarySoft),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalStatisticsTab() {
    final personalStats = [
      {'title': 'Highest Score', 'value': '98.5', 'icon': Icons.trending_up_rounded, 'color': const Color(0xFF00E676)},
      {'title': 'Lowest Score', 'value': '20.0', 'icon': Icons.trending_down_rounded, 'color': const Color(0xFFFF5722)},
      {'title': 'Average Score', 'value': '76.2', 'icon': Icons.analytics_rounded, 'color': const Color(0xFF2196F3)},
      {'title': 'Win Streak', 'value': '12', 'icon': Icons.local_fire_department_rounded, 'color': const Color(0xFFFF9800)},
      {'title': 'Total Quizzes', 'value': '147', 'icon': Icons.quiz_rounded, 'color': const Color(0xFF9C27B0)},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Personal Statistics',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          ...personalStats.map((stat) => Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: (stat['color'] as Color).withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(
                      color: (stat['color'] as Color).withValues(alpha:0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (stat['color'] as Color).withValues(alpha:0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    stat['icon'] as IconData,
                    color: stat['color'] as Color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Text(
                    stat['title'] as String,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Text(
                  stat['value'] as String,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildActivityTab() {
    final personalActivities = [
      {'title': 'Total Quiz Partners', 'value': '30'},
      {'title': 'Active Challenges', 'value': '5'},
      {'title': 'Completed Today', 'value': '3'},
      {'title': 'Weekly Average', 'value': '12'},
    ];

    final overallStats = [
      {'title': 'Total Players Online', 'value': '1,247'},
      {'title': 'Games Today', 'value': '856'},
      {'title': 'Active Rooms', 'value': '142'},
      {'title': 'Average Players', 'value': '950'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Personal Activity',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          ...personalActivities.map((activity) => Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  activity['title']!,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    activity['value']!,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
          const SizedBox(height: AppTheme.spaceLG),
          Text(
            'Overall Statistics',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          ...overallStats.map((stat) => Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  stat['title']!,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    stat['value']!,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildTop100Tab() {
    final topPlayers = [
      {'name': 'Alex Johnson', 'points': '2840', 'rank': 1},
      {'name': 'Sarah Chen', 'points': '2635', 'rank': 2},
      {'name': 'Mike Wilson', 'points': '2410', 'rank': 3},
      {'name': 'Emma Davis', 'points': '2280', 'rank': 4},
      {'name': 'John Smith', 'points': '2150', 'rank': 5},
      {'name': 'Lisa Brown', 'points': '2050', 'rank': 6},
      {'name': 'Tom Garcia', 'points': '1850', 'rank': 7},
      {'name': 'Amy White', 'points': '1720', 'rank': 8},
      {'name': 'Chris Lee', 'points': '1650', 'rank': 9},
      {'name': 'Rachel Green', 'points': '1580', 'rank': 10},
    ];

    final top3Winners = topPlayers.take(3).toList();
    final otherPlayers = topPlayers.skip(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Column(
        children: [
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Top 100 Leaderboard',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),
          
          // Top 3 Celebration Podium
          _buildCelebrationPodium(top3Winners),
          
          const SizedBox(height: AppTheme.space2XL),
          
          // Section divider
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceMD),
            child: Row(
              children: [
                const Expanded(child: Divider(color: AppTheme.glassBorder)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
                  child: Text(
                    'Other Top Players',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Expanded(child: Divider(color: AppTheme.glassBorder)),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.spaceMD),
          
          // Rest of the players
          ...otherPlayers.map((player) {
            final rank = player['rank'] as int;
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border: Border.all(color: AppTheme.glassBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Rank badge
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: Center(
                      child: Text(
                        '$rank',
                        style: AppTheme.titleSmall.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  // Small avatar
                  _buildNetworkAvatar(
                    player['name'] as String,
                    size: 36,
                    borderColor: AppTheme.primary,
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  // Name
                  Expanded(
                    child: Text(
                      player['name'] as String,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  // Points
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD,
                      vertical: AppTheme.spaceXS,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: Text(
                      '${player['points']} pts',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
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

  // Helpers for Top 100 top-3 visuals
  Color _crownColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppTheme.primary;
    }
  }

  LinearGradient _topCardGradient(int rank) {
    switch (rank) {
      case 1:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFEF7), Color(0xFFFFFAE6), Color(0xFFFFFCF0), Colors.white],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      case 2:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCFCFC), Color(0xFFF7F7F7), Color(0xFFF9F9F9), Colors.white],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      case 3:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEFBF7), Color(0xFFFDF6F0), Color(0xFFFEF9F3), Colors.white],
          stops: [0.0, 0.35, 0.75, 1.0],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFAFAFA)],
        );
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r"\s+"));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  Widget _buildCelebrationPodium(List<Map<String, dynamic>> top3Winners) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
      padding: const EdgeInsets.all(AppTheme.space2XL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
                      size: 32,
                    ),
                  );
                },
              ),
              const SizedBox(width: AppTheme.spaceMD),
              Text(
                'Champions',
                style: AppTheme.headlineLarge.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMD),
              AnimatedBuilder(
                animation: _celebrationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_celebrationAnimation.value * 0.2),
                    child: const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 32,
                    ),
                  );
                },
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.space2XL),
          
          // Winners podium
          SizedBox(
            height: 200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Second place
                if (top3Winners.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: _buildWinnerCard(top3Winners[1], 1),
                  ),
                // First place (center, taller)
                if (top3Winners.isNotEmpty)
                  _buildWinnerCard(top3Winners[0], 0),
                // Third place
                if (top3Winners.length > 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: _buildWinnerCard(top3Winners[2], 2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinnerCard(Map<String, dynamic> winner, int animationIndex) {
    final rank = winner['rank'] as int;
    final crownColor = _crownColor(rank);
    final isFirst = rank == 1;

    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 5 * math.sin(_floatingAnimation.value * 2 * math.pi + animationIndex)),
          child: Container(
            width: isFirst ? 85 : 75,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: _topCardGradient(rank),
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(
                color: crownColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: crownColor.withValues(alpha: 0.3),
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
                    // Trophy for first place
                    if (isFirst)
                      AnimatedBuilder(
                        animation: _celebrationController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _celebrationAnimation.value * 0.1,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Icon(
                                Icons.emoji_events,
                                color: crownColor,
                                size: 28,
                              ),
                            ),
                          );
                        },
                      ),
                    
                    // Avatar (network image with graceful fallback)
                    _buildNetworkAvatar(
                      winner['name'] as String,
                      size: isFirst ? 60 : 50,
                      borderColor: crownColor,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Name
                    Text(
                      (winner['name'] as String).split(' ')[0],
                      style: TextStyle(
                        fontSize: isFirst ? 13 : 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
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
                            crownColor.withValues(alpha: 0.15),
                            crownColor.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: crownColor.withValues(alpha: 0.3),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        winner['points'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: crownColor,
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

  // Build a circular avatar with network image seeded by the name, with border and fallback to initials
  Widget _buildNetworkAvatar(String name, {required double size, required Color borderColor}) {
    final url = _avatarUrl(name, (size * 2).toInt()); // higher resolution for crisp circle
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            borderColor.withValues(alpha: 0.2),
            borderColor.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.35),
            blurRadius: 10,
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
        clipBehavior: Clip.antiAlias,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: Colors.white),
            errorWidget: (context, url, error) => Center(
              child: Text(
                _initials(name),
                style: TextStyle(
                  fontSize: (size * 0.35),
                  fontWeight: FontWeight.bold,
                  color: borderColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _avatarUrl(String name, int size) {
    // Deterministic placeholder avatar seeded by user name
    final seed = Uri.encodeComponent(name);
    return 'https://i.pravatar.cc/$size?u=$seed';
  }

  Widget _buildCategoryChip(String name, String percentage, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceSM,
        vertical: AppTheme.spaceXS,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.15),
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: color.withValues(alpha:0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: AppTheme.labelSmall.copyWith(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            percentage,
            style: AppTheme.labelSmall.copyWith(
              fontSize: 9,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStatCard(String value, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTheme.displayLarge.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTheme.labelMedium.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.labelMedium.copyWith(
                fontSize: 8,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildModernFAB() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha:0.2),
            offset: const Offset(0, 4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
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
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GameTypesScreen()),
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
    );
  }
}
