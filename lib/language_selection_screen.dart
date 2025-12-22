import 'package:flutter/material.dart';
import 'design_system.dart';
import 'services/language_service.dart';
import 'l10n/app_localizations.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  
  const LanguageSelectionScreen({super.key, required this.onLanguageChanged});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? selectedLanguage;

  @override
  void initState() {
    super.initState();
    _loadCurrentLanguage();
  }

  void _loadCurrentLanguage() async {
    final currentLocale = await LanguageService.getCurrentLanguage();
    setState(() {
      selectedLanguage = LanguageService.getLanguageName(currentLocale);
    });
  }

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
                      Expanded(
                        child: Text(
                          l10n.selectLanguage,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Language Options
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.language,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Language List
                        Expanded(
                          child: ListView.builder(
                            itemCount: LanguageService.supportedLanguages.length,
                            itemBuilder: (context, index) {
                              final languageName = LanguageService.supportedLanguages.keys.elementAt(index);
                              final locale = LanguageService.supportedLanguages[languageName]!;
                              final isSelected = selectedLanguage == languageName;
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  onTap: () => _selectLanguage(languageName, locale),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: isSelected 
                                          ? AppTheme.primaryGradient
                                          : LinearGradient(
                                              colors: [
                                                AppTheme.backgroundSecondary.withValues(alpha:0.1),
                                                AppTheme.backgroundSecondary.withValues(alpha:0.05),
                                              ],
                                            ),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected 
                                            ? AppTheme.primary.withValues(alpha:0.5)
                                            : AppTheme.primary.withValues(alpha:0.1),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: isSelected 
                                                ? Colors.white.withValues(alpha:0.2)
                                                : AppTheme.primary.withValues(alpha:0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            Icons.language,
                                            color: isSelected 
                                                ? Colors.white
                                                : AppTheme.primary,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                languageName,
                                                style: TextStyle(
                                                  color: isSelected 
                                                      ? Colors.white
                                                      : AppTheme.textPrimary,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _getLanguageCode(locale),
                                                style: TextStyle(
                                                  color: isSelected 
                                                      ? Colors.white.withValues(alpha:0.8)
                                                      : AppTheme.textSecondary,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        
                                        if (isSelected)
                                          Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha:0.2),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectLanguage(String languageName, Locale locale) {
    setState(() {
      selectedLanguage = languageName;
    });
    
    // Save language preference and notify parent
    widget.onLanguageChanged(locale);
    
    // Show confirmation and go back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language changed to $languageName'),
        backgroundColor: AppTheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Delay to show the selection animation before going back
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  String _getLanguageCode(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      default:
        return locale.languageCode.toUpperCase();
    }
  }
}
