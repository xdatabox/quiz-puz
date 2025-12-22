import 'package:flutter/material.dart';
import 'design_system.dart';
import 'l10n/app_localizations.dart';
import 'language_selection_screen.dart';

class LocalizationDemoScreen extends StatelessWidget {
  const LocalizationDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundSecondary.withValues(alpha:0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha:0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Multilingual Demo',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LanguageSelectionScreen(
                                onLanguageChanged: (locale) {
                                  // This would trigger app-wide language change
                                },
                              ),
                            ),
                          );
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha:0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha:0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.language,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Demo cards showing localized content
                        _buildDemoCard(
                          title: l10n.appTitle,
                          subtitle: 'App Title',
                          icon: Icons.quiz,
                          gradient: AppTheme.primaryGradient,
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDemoCard(
                          title: l10n.welcome,
                          subtitle: 'Welcome Message',
                          icon: Icons.waving_hand,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDemoCard(
                          title: l10n.getStarted,
                          subtitle: 'Get Started Button',
                          icon: Icons.play_arrow,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF9800), Color(0xFFFFC107)],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDemoCard(
                          title: l10n.quiz,
                          subtitle: 'Quiz Section',
                          icon: Icons.quiz,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDemoCard(
                          title: l10n.leaderboard,
                          subtitle: 'Leaderboard',
                          icon: Icons.leaderboard,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2196F3), Color(0xFF03DAC6)],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDemoCard(
                          title: l10n.settings,
                          subtitle: 'Settings',
                          icon: Icons.settings,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF607D8B), Color(0xFF455A64)],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Language info
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.backgroundSecondary.withValues(alpha:0.1),
                                AppTheme.backgroundSecondary.withValues(alpha:0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha:0.2),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppTheme.primary,
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'The app now supports English, Spanish, French, and German. Tap the language icon above to switch languages.',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha:0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
