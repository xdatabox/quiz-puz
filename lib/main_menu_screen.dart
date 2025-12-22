import 'package:flutter/material.dart';
import 'design_system.dart';
import 'components/modern_components.dart';
import 'result_history_screen.dart';
import 'statistics_screen.dart';
import 'user_profile_screen.dart';
import 'skills_screen.dart';
import 'game_types_screen.dart';
import 'side_navigation_drawer.dart';
import 'common_bottom_nav.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> 
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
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
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      drawer: const SideNavigationDrawer(),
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
                    padding: const EdgeInsets.all(AppTheme.spaceSM),
                    child: AdaptiveContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildModernHeader(),
                          const SizedBox(height: AppTheme.spaceSM),
                          _buildWelcomeSection(),
                          const SizedBox(height: AppTheme.spaceSM),
                          _buildStatsGrid(),
                          const SizedBox(height: AppTheme.spaceSM),
                          _buildMenuSection(),
                          const SizedBox(height: AppTheme.space4XL),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radius3XL),
          boxShadow: AppTheme.shadowFloating,
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GameTypesScreen()),
            );
          },
          backgroundColor: AppTheme.primary,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radius3XL),
            ),
            child: const Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 1),
    );
  }

  Widget _buildModernHeader() {
    return SlideTransition(
      position: _slideAnimation,
      child: Row(
        children: [
          MagicCard(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            onTap: () => Scaffold.of(context).openDrawer(),
            child: const Icon(
              Icons.menu_rounded,
              color: AppTheme.textPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard',
                  style: AppTheme.headlineLarge,
                ),
                Text(
                  'Manage your learning journey',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          MagicCard(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            onTap: () {
              // Handle notifications
            },
            child: const Icon(
              Icons.notifications_outlined,
              color: AppTheme.textPrimary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return SlideTransition(
      position: _slideAnimation,
      child: MagicCard(
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                boxShadow: AppTheme.shadowMedium,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back!',
                    style: AppTheme.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    'Ready to continue your learning?',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  const StatusBadge(
                    text: 'Pro Member',
                    color: AppTheme.warning,
                    icon: Icons.star_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return SlideTransition(
      position: _slideAnimation,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MagicSectionHeader(
            title: 'Your Progress',
            subtitle: 'Track your achievements',
            icon: Icons.trending_up_rounded,
          ),
          SizedBox(height: AppTheme.spaceSM),
          Row(
            children: [
              Expanded(
                child: MagicStatsCard(
                  title: 'Quizzes\nCompleted',
                  value: '47',
                  icon: Icons.quiz_rounded,
                  color: AppTheme.success,
                  backgroundColor: AppTheme.successBg,
                  trend: '+12%',
                  showTrend: true,
                ),
              ),
              SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: MagicStatsCard(
                  title: 'Success\nRate',
                  value: '92%',
                  icon: Icons.emoji_events_rounded,
                  color: AppTheme.warning,
                  backgroundColor: AppTheme.warningBg,
                  trend: '+5%',
                  showTrend: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    final menuItems = [
      {
        'title': 'Results',
        'subtitle': 'View your quiz history',
        'icon': Icons.analytics_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ResultHistoryScreen()),
        ),
      },
      {
        'title': 'Statistics',
        'subtitle': 'Detailed performance analysis',
        'icon': Icons.pie_chart_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        ),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StatisticsScreen()),
        ),
      },
      {
        'title': 'Profile',
        'subtitle': 'Manage your account',
        'icon': Icons.person_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
        ),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const UserProfileScreen()),
        ),
      },
      {
        'title': 'Skills',
        'subtitle': 'Track your expertise',
        'icon': Icons.emoji_events_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
        ),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SkillsScreen()),
        ),
      },
    ];

    return SlideTransition(
      position: _slideAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MagicSectionHeader(
            title: 'Quick Actions',
            subtitle: 'Access your favorite features',
            icon: Icons.rocket_launch_rounded,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: ResponsiveLayout.adaptiveGridDelegate(
              context,
              mobileMaxExtent: 340,
              tabletMaxExtent: 340,
              desktopMaxExtent: 400,
              childAspectRatio: 1.2,
              crossAxisSpacing: AppTheme.spaceMD,
              mainAxisSpacing: AppTheme.spaceMD,
            ),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return MagicActionCard(
                title: item['title'] as String,
                subtitle: item['subtitle'] as String,
                icon: item['icon'] as IconData,
                gradient: item['gradient'] as LinearGradient,
                onTap: item['onTap'] as VoidCallback,
                enableParticles: index == 0, // Enable particles for first item
              );
            },
          ),
        ],
      ),
    );
  }
}
