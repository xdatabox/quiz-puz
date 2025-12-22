import 'package:flutter/material.dart';
import 'design_system.dart';
import 'components/modern_components.dart';
import 'common_bottom_nav.dart';

class ModernProfileScreen extends StatefulWidget {
  const ModernProfileScreen({super.key});

  @override
  State<ModernProfileScreen> createState() => _ModernProfileScreenState();
}

class _ModernProfileScreenState extends State<ModernProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _achievementController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _achievementController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    
    _animationController.forward();
    
    // Start achievement animations after main animation
    Future.delayed(const Duration(milliseconds: 600), () {
      _achievementController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _achievementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: AppTheme.spaceXS),
                        _buildProfileSection(),
                        const SizedBox(height: AppTheme.spaceXS),
                        _buildStatsSection(),
                        const SizedBox(height: AppTheme.spaceXS),
                        _buildAchievementsSection(),
                        const SizedBox(height: AppTheme.spaceXS),
                        _buildSettingsSection(),
                        const SizedBox(height: AppTheme.spaceLG),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 1),
    );
  }

  Widget _buildHeader() {
    return SlideTransition(
      position: _slideAnimation,
      child: Row(
        children: [
          MagicCard(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Text(
              'My Profile',
              style: AppTheme.headlineLarge,
            ),
          ),
          MagicCard(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            onTap: () {
              // Edit profile
            },
            child: const Icon(
              Icons.edit_rounded,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return SlideTransition(
      position: _slideAnimation,
      child: MagicCard(
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        child: Column(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radius3XL),
                boxShadow: AppTheme.shadowFloating,
                border: Border.all(
                  color: Colors.white,
                  width: 4,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radius3XL),
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            Text(
              'Alex Johnson',
              style: AppTheme.displaySmall.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            Text(
              'Quiz Enthusiast • Pro Member',
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StatusBadge(
                  text: 'Level 12',
                  color: AppTheme.warning,
                  icon: Icons.star_rounded,
                ),
                SizedBox(width: AppTheme.spaceSM),
                StatusBadge(
                  text: '2.4k Online',
                  color: AppTheme.success,
                  isLive: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return SlideTransition(
      position: _slideAnimation,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MagicSectionHeader(
            title: 'Performance Stats',
            subtitle: 'Your learning journey',
            icon: Icons.analytics_rounded,
          ),
          SizedBox(height: AppTheme.spaceXS),
          Row(
            children: [
              Expanded(
                child: MagicStatsCard(
                  title: 'Total\nPoints',
                  value: '12,847',
                  icon: Icons.emoji_events_rounded,
                  color: AppTheme.warning,
                  backgroundColor: AppTheme.warningBg,
                  trend: '+247',
                  showTrend: true,
                ),
              ),
              SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: MagicStatsCard(
                  title: 'Streak\nDays',
                  value: '15',
                  icon: Icons.local_fire_department_rounded,
                  color: AppTheme.error,
                  backgroundColor: AppTheme.errorBg,
                  trend: '+3',
                  showTrend: true,
                ),
              ),
            ],
          ),
          SizedBox(height: AppTheme.spaceXS),
          Row(
            children: [
              Expanded(
                child: MagicStatsCard(
                  title: 'Rank\nPosition',
                  value: '#23',
                  icon: Icons.trending_up_rounded,
                  color: AppTheme.success,
                  backgroundColor: AppTheme.successBg,
                  trend: '+5',
                  showTrend: true,
                ),
              ),
              SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: MagicStatsCard(
                  title: 'Accuracy\nRate',
                  value: '94%',
                  icon: Icons.gps_fixed_rounded,
                  color: AppTheme.info,
                  backgroundColor: AppTheme.infoBg,
                  trend: '+2%',
                  showTrend: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection() {
    final achievements = [
      {
        'title': 'Quiz Master',
        'description': 'Complete 50 quizzes with 90%+ accuracy',
        'icon': Icons.school_rounded,
        'isUnlocked': true,
        'progress': '50/50 completed',
      },
      {
        'title': 'Speed Demon',
        'description': 'Answer 10 questions in under 30 seconds',
        'icon': Icons.flash_on_rounded,
        'isUnlocked': true,
        'progress': 'Completed',
      },
      {
        'title': 'Perfectionist',
        'description': 'Score 100% on 10 consecutive quizzes',
        'icon': Icons.auto_awesome_rounded,
        'isUnlocked': false,
        'progress': '7/10 completed',
      },
      {
        'title': 'Social Butterfly',
        'description': 'Challenge 25 friends to multiplayer quizzes',
        'icon': Icons.people_rounded,
        'isUnlocked': false,
        'progress': '12/25 completed',
      },
    ];

    return SlideTransition(
      position: _slideAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MagicSectionHeader(
            title: 'Achievements',
            subtitle: 'Your learning milestones',
            icon: Icons.emoji_events_rounded,
            enableGlow: true,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          ...achievements.asMap().entries.map((entry) {
            final index = entry.key;
            final achievement = entry.value;
            
            return AnimatedBuilder(
              animation: _achievementController,
              builder: (context, child) {
                final delay = index * 0.1;
                final progress = (_achievementController.value - delay).clamp(0.0, 1.0);
                
                return Transform.translate(
                  offset: Offset(0, 50 * (1 - progress)),
                  child: Opacity(
                    opacity: progress.clamp(0.0, 1.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
                      child: AchievementCard(
                        title: achievement['title'] as String,
                        description: achievement['description'] as String,
                        icon: achievement['icon'] as IconData,
                        isUnlocked: achievement['isUnlocked'] as bool,
                        progress: achievement['progress'] as String,
                        onTap: () {
                          // Handle achievement tap
                        },
                      ),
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

  Widget _buildSettingsSection() {
    final settingsItems = [
      {
        'title': 'Theme Settings',
        'subtitle': 'Light, Dark, or System',
        'icon': Icons.palette_rounded,
        'trailing': const StatusBadge(
          text: 'Light',
          color: AppTheme.primary,
        ),
      },
      {
        'title': 'Notifications',
        'subtitle': 'Quiz reminders and achievements',
        'icon': Icons.notifications_rounded,
        'trailing': Switch(
          value: true,
          onChanged: (value) {},
          activeThumbColor: AppTheme.success,
        ),
      },
      {
        'title': 'Privacy Settings',
        'subtitle': 'Manage your data and visibility',
        'icon': Icons.privacy_tip_rounded,
        'trailing': const Icon(
          Icons.arrow_forward_ios_rounded,
          color: AppTheme.textTertiary,
          size: 16,
        ),
      },
      {
        'title': 'Help & Support',
        'subtitle': 'Get help or contact support',
        'icon': Icons.help_rounded,
        'trailing': const Icon(
          Icons.arrow_forward_ios_rounded,
          color: AppTheme.textTertiary,
          size: 16,
        ),
      },
    ];

    return SlideTransition(
      position: _slideAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MagicSectionHeader(
            title: 'Settings',
            subtitle: 'Customize your experience',
            icon: Icons.settings_rounded,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          ...settingsItems.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
              child: MagicCard(
                onTap: () {
                  // Handle setting tap
                },
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppTheme.glassGradient,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                        border: Border.all(
                          color: AppTheme.primary.withValues(alpha:0.2),
                        ),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: AppTheme.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: AppTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTheme.space2XS),
                          Text(
                            item['subtitle'] as String,
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    item['trailing'] as Widget,
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}