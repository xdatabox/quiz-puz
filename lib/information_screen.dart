import 'package:flutter/material.dart';
import 'help_center_screen.dart';
import 'terms_conditions_screen.dart';
import 'feedback_screen.dart';
import 'about_us_screen.dart';
import 'side_navigation_drawer.dart';
import 'common_bottom_nav.dart';
import 'design_system.dart';
import 'dart:ui';

class InformationScreen extends StatefulWidget {
  const InformationScreen({super.key});

  @override
  State<InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<InformationScreen> with TickerProviderStateMixin {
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
                        _buildHeroSection(),
                        const SizedBox(height: AppTheme.spaceSM),
                        _buildFeatureCards(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
      // Removed duplicate FAB - CommonBottomNav has its own FAB
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 2),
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
                    'Information Hub',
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

  Widget _buildHeroSection() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(_fadeAnimation),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXL,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhiteHover,
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMD),
                    const Expanded(
                      child: Text(
                        'Information & Support',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMD),
                const Text(
                  'Everything you need to know about our app, get help, or share feedback with our team.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 16,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),
                Row(
                  children: [
                    _buildQuickStat('24/7', 'Support'),
                    const SizedBox(width: AppTheme.spaceSM),
                    _buildQuickStat('1k+', 'Happy Users'),
                    const SizedBox(width: AppTheme.spaceSM),
                    _buildQuickStat('99%', 'Satisfaction'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.3,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textLight,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCards() {
    final features = [
      {
        'icon': Icons.support_agent_rounded,
        'title': 'Help Center',
        'description': 'Get instant support and find answers to common questions',
        'color': AppTheme.primary,
        'screen': const HelpCenterScreen(),
        'animation': _cardAnimations[0],
      },
      {
        'icon': Icons.rate_review_rounded,
        'title': 'Feedback',
        'description': 'Share your thoughts and help us improve the app experience',
        'color': AppTheme.primaryLight,
        'screen': const FeedbackScreen(),
        'animation': _cardAnimations[1],
      },
      {
        'icon': Icons.gavel_rounded,
        'title': 'Terms & Conditions',
        'description': 'Read our terms of service and privacy policies',
        'color': AppTheme.primarySoft,
        'screen': const TermsConditionsScreen(),
        'animation': _cardAnimations[2],
      },
      {
        'icon': Icons.groups_rounded,
        'title': 'About Us',
        'description': 'Learn about our team, mission, and company values',
        'color': AppTheme.primary,
        'screen': const AboutUsScreen(),
        'animation': _cardAnimations[3],
      },
    ];

    return Column(
      children: features.map((feature) {
        final index = features.indexOf(feature);
        return FadeTransition(
          opacity: feature['animation'] as Animation<double>,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(index.isEven ? -0.3 : 0.3, 0.2),
              end: Offset.zero,
            ).animate(feature['animation'] as Animation<double>),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spaceMD),
              child: _buildFeatureCard(
                icon: feature['icon'] as IconData,
                title: feature['title'] as String,
                description: feature['description'] as String,
                color: feature['color'] as Color,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => feature['screen'] as Widget,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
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
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: AppTheme.glassWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha:0.2),
                        color.withValues(alpha:0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(color: color.withValues(alpha:0.3)),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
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
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                          letterSpacing: 0.1,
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
                    border: Border.all(color: color.withValues(alpha:0.2)),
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