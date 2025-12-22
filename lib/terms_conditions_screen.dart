import 'package:flutter/material.dart';
import 'design_system.dart';
import 'components/modern_components.dart';
import 'side_navigation_drawer.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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
              Expanded(
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: SingleChildScrollView(
                        child: AdaptiveContainer(
                          child: Column(
                            children: [
                              const SizedBox(height: AppTheme.spaceMD),
                              _buildSummaryCard(),
                              const SizedBox(height: AppTheme.spaceSM),
                              _buildTermsGrid(),
                              const SizedBox(height: 100),
                            ],
                          ),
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
      title: 'Terms & Conditions',
      showBackButton: true,
      actions: [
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

  Widget _buildSummaryCard() {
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
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.info, AppTheme.info.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radius3XL),
              ),
              child: const Icon(
                Icons.description_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              'Terms & Conditions',
              style: AppTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              'Last updated: August 29, 2025',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsGrid() {
    final terms = [
      {
        'title': 'Acceptance of Terms',
        'content': 'By downloading and using this quiz application, you agree to be bound by these terms and conditions.',
        'icon': Icons.check_circle_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'User Accounts',
        'content': 'You are responsible for maintaining the confidentiality of your account and password.',
        'icon': Icons.account_circle_rounded,
        'color': AppTheme.primary,
      },
      {
        'title': 'Content Usage',
        'content': 'All quiz content is proprietary and protected by intellectual property laws.',
        'icon': Icons.copyright_rounded,
        'color': AppTheme.warning,
      },
      {
        'title': 'Privacy Policy',
        'content': 'We collect and process your data in accordance with our Privacy Policy.',
        'icon': Icons.privacy_tip_rounded,
        'color': AppTheme.info,
      },
      {
        'title': 'Limitation of Liability',
        'content': 'Our liability is limited to the maximum extent permitted by applicable law.',
        'icon': Icons.gavel_rounded,
        'color': AppTheme.error,
      },
      {
        'title': 'Contact Information',
        'content': 'For questions about these terms, please contact our support team.',
        'icon': Icons.contact_support_rounded,
        'color': AppTheme.info,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Points',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: ResponsiveLayout.adaptiveGridDelegate(
            context,
            mobileMaxExtent: 560,
            tabletMaxExtent: 560,
            desktopMaxExtent: 600,
            mainAxisSpacing: AppTheme.spaceMD,
            crossAxisSpacing: AppTheme.spaceMD,
            childAspectRatio: 3.0,
          ),
          itemCount: terms.length,
          itemBuilder: (context, index) {
            final term = terms[index];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                border: Border.all(color: AppTheme.glassBorder),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  onTap: () => _showTermDialog(term),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spaceSM),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [term['color'] as Color, (term['color'] as Color).withValues(alpha:0.7)],
                            ),
                            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          ),
                          child: Icon(
                            term['icon'] as IconData,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceMD),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                term['title'] as String,
                                style: AppTheme.titleSmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppTheme.spaceXS),
                              Text(
                                term['content'] as String,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppTheme.textTertiary,
                          size: 16,
                        ),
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

  void _showTermDialog(Map<String, dynamic> term) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        title: Text(
          term['title'] as String,
          style: AppTheme.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          term['content'] as String,
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Understood',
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
