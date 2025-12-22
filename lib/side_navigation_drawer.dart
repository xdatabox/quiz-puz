import 'package:flutter/material.dart';
import 'result_history_screen.dart';
import 'help_center_screen.dart';
import 'about_us_screen.dart';
import 'feedback_screen.dart';
import 'language_selection_screen.dart';
import 'invitation_screen.dart';
import 'design_system.dart';
import 'dart:ui';

class SideNavigationDrawer extends StatelessWidget {
  const SideNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.glassWhite.withValues(alpha:0.9),
                    AppTheme.glassWhite.withValues(alpha:0.8),
                  ],
                ),
                border: const Border(
                  right: BorderSide(
                    color: AppTheme.glassBorder,
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.spaceMD),
                    
                    // Profile Section
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary.withValues(alpha:0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha:0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primary.withValues(alpha:0.1),
                        child: Text(
                          'AT',
                          style: AppTheme.titleMedium.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spaceSM),
                    
                    Text(
                      'Alex Thompson',
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    
                    const SizedBox(height: 2),
                    
                    Text(
                      'Quiz Master',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spaceMD),
                    
                    // Menu Items
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLG),
                        child: Column(
                          children: [
                            _buildModernMenuItem(
                              context,
                              icon: Icons.games_rounded,
                              iconColor: const Color(0xFF6C63FF),
                              title: 'Recent Games',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ResultHistoryScreen()),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.mail_rounded,
                              iconColor: const Color(0xFFFF6B6B),
                              title: 'Game Invitations',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const InvitationScreen()),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.person_add_rounded,
                              iconColor: const Color(0xFF00E676),
                              title: 'Invite Friend',
                              onTap: () {
                                Navigator.pop(context);
                                _showInviteFriendDialog(context);
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.help_center_rounded,
                              iconColor: const Color(0xFF2196F3),
                              title: 'Help Center',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const HelpCenterScreen()),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.language_rounded,
                              iconColor: const Color(0xFF4CAF50),
                              title: 'Language',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LanguageSelectionScreen(
                                      onLanguageChanged: (locale) {
                                        // Language change will be handled by the main app
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.info_rounded,
                              iconColor: const Color(0xFFFF9800),
                              title: 'About Us',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const AboutUsScreen()),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                            
                            _buildModernMenuItem(
                              context,
                              icon: Icons.feedback_rounded,
                              iconColor: const Color(0xFFE91E63),
                              title: 'Feedback',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const FeedbackScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Bottom Section
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceLG),
                      child: _buildModernMenuItem(
                        context,
                        icon: Icons.logout_rounded,
                        iconColor: const Color(0xFFFF5722),
                        title: 'Sign Out',
                        onTap: () {
                          Navigator.pop(context);
                          _showSignOutDialog(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernMenuItem(
    BuildContext context, {
    required IconData icon,
    Color? iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
        decoration: BoxDecoration(
          color: AppTheme.glassWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: AppTheme.glassBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha:0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (iconColor ?? AppTheme.primary).withValues(alpha:0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: (iconColor ?? AppTheme.primary).withValues(alpha:0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppTheme.primary,
                size: 16,
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),
            Expanded(
              child: Text(
                title,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppTheme.primary.withValues(alpha:0.6),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  void _showInviteFriendDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.glassWhiteStrong,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          ),
          title: Text(
            'Invite Friend',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Share your quiz achievements and challenge your friends to beat your score!',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
              ),
              child: Text(
                'Share',
                style: AppTheme.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                // Implement share functionality
              },
            ),
          ],
        );
      },
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.glassWhiteStrong,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          ),
          title: Text(
            'Sign Out',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to sign out?',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
              ),
              child: Text(
                'Sign Out',
                style: AppTheme.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                // Implement sign out functionality
              },
            ),
          ],
        );
      },
    );
  }
}
