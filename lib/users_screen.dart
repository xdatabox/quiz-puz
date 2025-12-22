import 'package:flutter/material.dart';
import 'result_history_screen.dart';
import 'statistics_screen.dart';
import 'user_profile_screen.dart';
import 'skills_screen.dart';
import 'common_bottom_nav.dart';
import 'side_navigation_drawer.dart';
import 'design_system.dart';
import 'dart:ui';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> with TickerProviderStateMixin {


  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late List<Animation<double>> _cardAnimations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Staggered animations for menu items
    _cardAnimations = List.generate(4, (index) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          0.1 * index,
          0.5 + (0.1 * index),
          curve: Curves.easeOut,
        ),
      ));
    });
    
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
      drawer: const SideNavigationDrawer(),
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
                _buildModernHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Column(
                      children: [
                        const SizedBox(height: AppTheme.spaceMD),
                        _buildModernMenuList(),
                        const SizedBox(height: AppTheme.spaceMD),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
      // Removed duplicate FAB - CommonBottomNav has its own FAB
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 1),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              color: AppTheme.glassWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              children: [
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha:0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        border: Border.all(color: AppTheme.primary.withValues(alpha:0.3)),
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Dashboard',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    border: Border.all(color: AppTheme.primarySoft.withValues(alpha:0.3)),
                  ),
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: AppTheme.primarySoft,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernMenuList() {
    final menuItems = [
      {
        'icon': Icons.assessment_rounded,
        'title': 'Results',
        'subtitle': 'View your game history',
        'screen': const ResultHistoryScreen(),
        'color': AppTheme.primary,
        'animation': _cardAnimations[0],
      },
      {
        'icon': Icons.analytics_rounded,
        'title': 'Statistics', 
        'subtitle': 'Track your performance',
        'screen': const StatisticsScreen(),
        'color': AppTheme.primaryLight,
        'animation': _cardAnimations[1],
      },
      {
        'icon': Icons.person_rounded,
        'title': 'Profile',
        'subtitle': 'Manage your account',
        'screen': const UserProfileScreen(),
        'color': AppTheme.primarySoft,
        'animation': _cardAnimations[2],
      },
      {
        'icon': Icons.psychology_rounded,
        'title': 'Skills',
        'subtitle': 'Improve your abilities',
        'screen': const SkillsScreen(),
        'color': AppTheme.primary,
        'animation': _cardAnimations[3],
      },
    ];

    return Column(
      children: menuItems.asMap().entries.map((entry) {
        final item = entry.value;
        
        return AnimatedBuilder(
          animation: item['animation'] as Animation<double>,
          builder: (context, child) {
            return Opacity(
              opacity: (item['animation'] as Animation<double>).value.clamp(0.0, 1.0),
              child: Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
            child: _buildSimpleMenuCard(
              icon: item['icon'] as IconData,
              title: item['title'] as String,
              subtitle: item['subtitle'] as String,
              color: item['color'] as Color,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => item['screen'] as Widget,
                ),
              ),
            ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildSimpleMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: AppTheme.glassWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha:0.1),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(color: color.withValues(alpha:0.3)),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: color,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}