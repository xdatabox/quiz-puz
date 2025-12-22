import 'package:flutter/material.dart';
import 'game_types_screen.dart';
import 'design_system.dart';
import 'components/modern_components.dart';
import 'side_navigation_drawer.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'Unlocked', 'In Progress', 'Locked'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const SideNavigationDrawer(),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildCategoryFilter(),
              Expanded(
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
                        child: Column(
                          children: [
                            const SizedBox(height: AppTheme.spaceMD),
                            _buildStatsGrid(),
                            const SizedBox(height: AppTheme.spaceMD),
                            _buildAchievementsGrid(),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return MagicAppBar(
      title: 'Skills & Achievements',
      showBackButton: true,
      actions: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GameTypesScreen()),
              );
            },
            icon: const Icon(
              Icons.add_rounded,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceXS),
        GestureDetector(
          onTap: () {
            Scaffold.of(context).openEndDrawer();
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD, vertical: AppTheme.spaceXS),
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return Container(
            margin: const EdgeInsets.only(right: AppTheme.spaceSM),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMD,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppTheme.glassBorder,
                    ),
                  ),
                  child: Text(
                    category,
                    style: AppTheme.titleSmall.copyWith(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildStatsGrid() {
    final stats = [
      {
        'title': 'Total Points',
        'value': '15,420',
        'icon': Icons.stars_rounded,
        'color': AppTheme.warning,
      },
      {
        'title': 'Global Rank',
        'value': '#247',
        'icon': Icons.leaderboard_rounded,
        'color': AppTheme.primary,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Stats',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppTheme.spaceMD,
            mainAxisSpacing: AppTheme.spaceMD,
            childAspectRatio: 1.5,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                border: Border.all(color: AppTheme.glassBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [stat['color'] as Color, (stat['color'] as Color).withValues(alpha:0.7)],
                        ),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                      ),
                      child: Icon(
                        stat['icon'] as IconData,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    Text(
                      stat['value'] as String,
                      style: AppTheme.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      stat['title'] as String,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAchievementsGrid() {
    final achievements = [
      {
        'title': 'First Steps',
        'description': 'Complete your first quiz',
        'icon': Icons.flag_rounded,
        'isUnlocked': true,
        'unlockedDate': '2024-01-15',
        'progress': 1.0,
        'color': AppTheme.success,
      },
      {
        'title': 'Quick Learner',
        'description': 'Score 80% or higher in 5 quizzes',
        'icon': Icons.speed_rounded,
        'isUnlocked': true,
        'unlockedDate': '2024-02-03',
        'progress': 1.0,
        'color': AppTheme.primary,
      },
      {
        'title': 'History Buff',
        'description': 'Win 10 History quizzes',
        'icon': Icons.history_edu_rounded,
        'isUnlocked': true,
        'unlockedDate': '2024-02-20',
        'progress': 1.0,
        'color': AppTheme.warning,
      },
      {
        'title': 'Science Master',
        'description': 'Win 10 Science quizzes',
        'icon': Icons.science_rounded,
        'isUnlocked': true,
        'unlockedDate': '2024-03-10',
        'progress': 1.0,
        'color': AppTheme.info,
      },
      {
        'title': 'Streak Master',
        'description': 'Win 5 quizzes in a row',
        'icon': Icons.local_fire_department_rounded,
        'isUnlocked': false,
        'progress': 0.6,
        'currentValue': 3,
        'targetValue': 5,
        'color': AppTheme.error,
      },
      {
        'title': 'Knowledge Expert',
        'description': 'Answer 1000 questions correctly',
        'icon': Icons.psychology_rounded,
        'isUnlocked': false,
        'progress': 0.8,
        'currentValue': 800,
        'targetValue': 1000,
        'color': AppTheme.info,
      },
    ];

    final filteredAchievements = achievements.where((achievement) {
      if (_selectedCategory == 'All') return true;
      if (_selectedCategory == 'Unlocked') return achievement['isUnlocked'] as bool;
      if (_selectedCategory == 'In Progress') return !(achievement['isUnlocked'] as bool) && (achievement['progress'] as double) > 0;
      if (_selectedCategory == 'Locked') return !(achievement['isUnlocked'] as bool) && (achievement['progress'] as double) == 0;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Achievements',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppTheme.spaceMD,
            mainAxisSpacing: AppTheme.spaceMD,
            childAspectRatio: 0.85,
          ),
          itemCount: filteredAchievements.length,
          itemBuilder: (context, index) {
            final achievement = filteredAchievements[index];
            final isUnlocked = achievement['isUnlocked'] as bool;
            
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                border: Border.all(
                  color: isUnlocked ? (achievement['color'] as Color).withValues(alpha: 0.3) : AppTheme.glassBorder,
                  width: isUnlocked ? 2 : 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  onTap: () => _showAchievementDialog(achievement),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spaceMD),
                          decoration: BoxDecoration(
                            gradient: isUnlocked 
                                ? LinearGradient(
                                    colors: [achievement['color'] as Color, (achievement['color'] as Color).withValues(alpha:0.7)],
                                  )
                                : LinearGradient(
                                    colors: [AppTheme.textTertiary, AppTheme.textTertiary.withValues(alpha:0.7)],
                                  ),
                            borderRadius: BorderRadius.circular(AppTheme.radius3XL),
                          ),
                          child: Icon(
                            achievement['icon'] as IconData,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceMD),
                        Text(
                          achievement['title'] as String,
                          style: AppTheme.titleSmall.copyWith(
                            color: isUnlocked ? AppTheme.textPrimary : AppTheme.textTertiary,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppTheme.spaceXS),
                        Text(
                          achievement['description'] as String,
                          style: AppTheme.bodySmall.copyWith(
                            color: isUnlocked ? AppTheme.textSecondary : AppTheme.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        if (isUnlocked) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXS, vertical: AppTheme.space2XS),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withValues(alpha:0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTheme.success,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Unlocked',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: AppTheme.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Column(
                            children: [
                              LinearProgressIndicator(
                                value: achievement['progress'] as double,
                                backgroundColor: AppTheme.glassBorder,
                                valueColor: AlwaysStoppedAnimation<Color>(achievement['color'] as Color),
                                minHeight: 4,
                              ),
                              const SizedBox(height: AppTheme.spaceXS),
                              Text(
                                '${(achievement['currentValue'] ?? 0)}/${achievement['targetValue'] ?? 0}',
                                style: AppTheme.labelSmall.copyWith(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _showAchievementDialog(Map<String, dynamic> achievement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [achievement['color'] as Color, (achievement['color'] as Color).withValues(alpha:0.7)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radius3XL),
              ),
              child: Icon(
                achievement['icon'] as IconData,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              achievement['title'] as String,
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              achievement['description'] as String,
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (achievement['isUnlocked'] as bool) ...[
              const SizedBox(height: AppTheme.spaceMD),
              Text(
                'Unlocked on ${achievement['unlockedDate']}',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              const SizedBox(height: AppTheme.spaceMD),
              LinearProgressIndicator(
                value: achievement['progress'] as double,
                backgroundColor: AppTheme.glassBorder,
                valueColor: AlwaysStoppedAnimation<Color>(achievement['color'] as Color),
              ),
              const SizedBox(height: AppTheme.spaceXS),
              Text(
                '${((achievement['progress'] as double) * 100).round()}% Complete',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: AppTheme.labelLarge.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}