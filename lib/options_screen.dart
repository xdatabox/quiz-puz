import 'package:flutter/material.dart';
import 'personalization_screen.dart';
import 'ranking_screen.dart';
import 'common_bottom_nav.dart';
import 'side_navigation_drawer.dart';
import 'design_system.dart';
import 'dart:ui';

class OptionsScreen extends StatefulWidget {
  const OptionsScreen({super.key});

  @override
  State<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends State<OptionsScreen> with TickerProviderStateMixin {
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
    _cardAnimations = List.generate(2, (index) {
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
                    padding: const EdgeInsets.all(AppTheme.spaceMD), // Reduced from spaceLG
                    child: Column(
                      children: [
                        const SizedBox(height: AppTheme.spaceMD), // Reduced from spaceXL
                        _buildOptionsMenuList(),
                        const SizedBox(height: AppTheme.spaceMD), // Reduced from spaceXL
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
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 3),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceMD, AppTheme.spaceSM, AppTheme.spaceMD, AppTheme.spaceSM), // Reduced padding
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
                    'Options',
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

  Widget _buildOptionsMenuList() {
    final menuItems = [
      {
        'icon': Icons.palette_rounded,
        'title': 'Personalization',
        'subtitle': 'Customize your app experience',
        'screen': const PersonalizationScreen(),
        'color': AppTheme.primary,
        'animation': _cardAnimations[0],
      },
      {
        'icon': Icons.leaderboard_rounded,
        'title': 'Ranking',
        'subtitle': 'View leaderboards and rankings',
        'screen': const RankingScreen(),
        'color': AppTheme.primaryLight,
        'animation': _cardAnimations[1],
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
            margin: const EdgeInsets.only(bottom: AppTheme.spaceMD), // Reduced from spaceLG
            child: _buildSimpleOptionCard(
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

  Widget _buildSimpleOptionCard({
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
            padding: const EdgeInsets.all(AppTheme.spaceSM), // Reduced from spaceXL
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
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(color: color.withValues(alpha:0.3)),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM), // Reduced from spaceXL
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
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