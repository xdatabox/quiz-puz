import 'package:flutter/material.dart';
import 'design_system.dart';
import 'choose_players_screen.dart';
import 'dart:ui';

class NewGameScreen extends StatefulWidget {
  final String gameType;

  const NewGameScreen({
    super.key,
    this.gameType = 'Quiz Game',
  });

  @override
  State<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends State<NewGameScreen> with TickerProviderStateMixin {
  final _gameTitleController = TextEditingController();
  bool _isOnlineSelected = true;
  String _selectedCategory = 'Select Game Categories';
  int _questionCount = 20;
  bool _isUnlimitedDiscussion = true;
  int _discussionTime = 6;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late List<Animation<double>> _cardAnimations;

  @override
  void initState() {
    super.initState();

    // Set default category based on game type
    if (widget.gameType == 'What happened?') {
      _selectedCategory = 'Select Story Category';
      // For Story games, set auto-generated title with naming convention
      _gameTitleController.text = _generateDefaultGameTitle();
    } else if (widget.gameType == 'Get to know') {
      _selectedCategory = 'Compatibility'; // Default to first category
      // For Get to Know games, set auto-generated title with category and random name
      String randomName = _generateRandomName();
      _gameTitleController.text = '$_selectedCategory with $randomName';
    } else {
      _selectedCategory = 'Select Game Category';
      // For other games, generate default title with new naming convention (user can edit)
      _gameTitleController.text = _generateDefaultGameTitle();
    }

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

    // Staggered animations for form sections
    _cardAnimations = List.generate(4, (index) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          0.1 * index,
          0.5 + (0.1 * index),
          curve: Curves.easeOut, // Changed from easeOutBack to prevent overshoot
        ),
      ));
    });

    _animationController.forward();
  }

  String _generateDefaultGameTitle() {
    // Generate default title with new naming convention: <game type>-<leader name>-<no. of leader's games of this type>
    String gameTypeShort = _getGameTypeShort(widget.gameType);
    String leaderName = "Alex"; // Owner/creator name (first name from "Alex Johnson")
    int gameNumber = 1; // In real app, get from user's game history for this specific game type
    return '$gameTypeShort-$leaderName-$gameNumber';
  }

  String _getGameTypeShort(String gameType) {
    switch (gameType) {
      case 'Everyday Tricks':
        return 'Tricks';
      case 'What happened?':
        return 'Story';
      case 'One is Correct':
        return 'Choose1';
      case 'Get to know':
        return 'GetToKnow';
      default:
        return 'Quiz';
    }
  }

  String _generateRandomName() {
    // List of common first names for random generation
    final List<String> names = [
      'Alex', 'Jordan', 'Taylor', 'Casey', 'Morgan', 'Riley', 'Avery', 'Quinn',
      'Sam', 'Jamie', 'Blake', 'Cameron', 'Drew', 'Emery', 'Finley', 'Hayden',
      'Kai', 'Logan', 'Micah', 'Noah', 'Oakley', 'Parker', 'River', 'Sage',
      'Skyler', 'Tatum', 'West', 'Zion', 'Eden', 'Indigo', 'Remi', 'Scout'
    ];

    // Generate random index
    final random = DateTime.now().millisecondsSinceEpoch % names.length;
    return names[random];
  }



  @override
  void dispose() {
    _animationController.dispose();
    _gameTitleController.dispose();
    super.dispose();
  }

  void _validateAndCreateGame() {
    // Validate game title
    if (_gameTitleController.text.trim().isEmpty) {
      _showValidationToast('Please enter a game title');
      return;
    }

    // Validate game title length
    if (_gameTitleController.text.trim().length < 3) {
      _showValidationToast('Game title must be at least 3 characters long');
      return;
    }

    // Validate category selection
    if (_selectedCategory == 'Select Game Categories' ||
        _selectedCategory == 'Select Story Category' ||
        _selectedCategory == 'Select Game Category') {
      _showValidationToast('Please select a category');
      return;
    }

    // Validate question count for non-story games
    if (widget.gameType != 'What happened?' && _questionCount < 1) {
      _showValidationToast('Question count must be at least 1');
      return;
    }

    // Validate discussion time if not unlimited
    if (!_isUnlimitedDiscussion && _discussionTime < 1) {
      _showValidationToast('Discussion time must be at least 1 second');
      return;
    }

    // All validations passed - navigate to next screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChoosePlayersScreen(
          gameType: widget.gameType,
          gameTitle: _gameTitleController.text.trim(),
          selectedCategory: _selectedCategory,
          questionCount: _questionCount,
          // Use the same toggle as 'Unlimited' time control from this screen
          isUnlimitedTime: _isUnlimitedDiscussion,
          isUnlimitedDiscussion: _isUnlimitedDiscussion,
          discussionTime: _discussionTime,
          isOnlineMode: _isOnlineSelected,
          // Pass initial selected question types for Get to Know games
          initialSelectedQuestionTypes: widget.gameType.toLowerCase() == 'get to know'
              ? _mapCategoryToQuestionTypes(_selectedCategory)
              : null,
        ),
      ),
    );
  }

  // Map the selected category string to a set of QuestionType values
  // Return a simple int-based set to avoid cross-file enum type issues.
  // 0 -> compatibility, 1 -> getToKnow, 2 -> discussion
  Set<int> _mapCategoryToQuestionTypes(String category) {
    switch (category) {
      case 'Compatibility':
        return {0};
      case 'Get to Know':
        return {1};
      case 'Discussion':
        return {2};
      default:
        return {0, 1, 2};
    }
  }

  void _showValidationToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Expanded(
              child: Text(
                message,
                style: AppTheme.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        ),
        margin: const EdgeInsets.all(AppTheme.spaceSM),
        duration: const Duration(seconds: 3),
        elevation: 6,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: GestureDetector(
          onTap: () {
            // Dismiss keyboard when tapping outside of text fields
            FocusScope.of(context).requestFocus(FocusNode());
          },
          child: Container(
            decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
            child: Container(
              decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
              child: SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Modern Header
                      _buildModernHeader(),

                      // Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppTheme.spaceSM),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Welcome Section
                              ScaleTransition(
                                scale: _cardAnimations[0],
                                child: _buildWelcomeSection(),
                              ),
                              const SizedBox(height: AppTheme.spaceMD),

                              // Game Title Section
                              ScaleTransition(
                                scale: _cardAnimations[1],
                                child: _buildModernGameTitleSection(),
                              ),
                              const SizedBox(height: AppTheme.spaceMD),

                              // Game Mode Section
                              ScaleTransition(
                                scale: _cardAnimations[2],
                                child: _buildModernGameModeSection(),
                              ),
                              const SizedBox(height: AppTheme.spaceMD),

                              // Game Settings Section
                              ScaleTransition(
                                scale: _cardAnimations[3],
                                child: _buildModernGameSettingsSection(),
                              ),
                              const SizedBox(height: AppTheme.spaceMD),
                            ],
                          ),
                        ),
                      ),

                      // Bottom Action
                      Padding(
                        padding: const EdgeInsets.all(AppTheme.spaceSM),
                        child: _buildModernCreateButton(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Row(
        children: [
          MagicCard(

            padding: const EdgeInsets.all(AppTheme.spaceSM),
            width: 56,
            height: 56,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Create New Game',
            style: AppTheme.headlineLarge.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48, height: 48),
        ],
      ),
    );
  }
  Widget _buildWelcomeSection() {
    return Container(
      // outer single box (no nested decorated child)
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: Colors.white, // the single box background
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          // soft glow / drop shadow
          BoxShadow(
            color: AppTheme.primary.withAlpha((255 * 0.08).round()),
            offset: const Offset(0, 10),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          // small icon background (optional) — keeps it minimal, not a full white pill
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF6B6B), // Vibrant red-orange
                  Color(0xFFFF8E53), // Orange
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.rocket_launch_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: AppTheme.spaceSM),

          // text column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Start Your Challenge',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Configure your game settings and invite players',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildModernGameTitleSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withAlpha((255 * 0.8).round()),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game Details',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),
                _buildModernTextField(
                  hint: widget.gameType == 'Get to know'
                      ? 'Auto-generated: <Category> with <member>'
                      : 'Auto-generated: <game type>-<your name>-<game #> - editable',
                  label: 'Game Title',
                  controller: _gameTitleController,
                  icon: Icons.sports_esports_rounded,
                  isReadOnly: widget.gameType == 'Get to know', // Only Get to know is read-only
                ),
                const SizedBox(height: AppTheme.spaceSM),
                _buildModernCategorySelector(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required String hint,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isReadOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite.withAlpha((255 * 0.6).round()),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        readOnly: isReadOnly,
        style: AppTheme.bodyLarge.copyWith(
          color: isReadOnly ? AppTheme.textSecondary : AppTheme.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF4ECDC4), // Vibrant teal
            size: 20,
          ),
          labelStyle: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textSecondary,
          ),
          hintStyle: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textLight,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(AppTheme.spaceSM),
        ),
      ),
    );
  }

  Widget _buildModernCategorySelector() {
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside of text fields
        FocusScope.of(context).requestFocus(FocusNode());
        // Then show the category selector
        _showCategorySelector();
      },
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        decoration: BoxDecoration(
          color: AppTheme.glassWhite.withAlpha((255 * 0.6).round()),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: AppTheme.glassBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (_selectedCategory.startsWith('Select')
                    ? const Color(0xFF9C27B0)
                    : _getCategoryColor(_selectedCategory)).withAlpha((255 * 0.1).round()),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                _selectedCategory.startsWith('Select')
                    ? Icons.category_rounded
                    : _getCategoryIcon(_selectedCategory),
                color: _selectedCategory.startsWith('Select')
                    ? const Color(0xFF9C27B0)
                    : _getCategoryColor(_selectedCategory),
                size: 18,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: Text(
                _selectedCategory,
                style: AppTheme.bodyLarge.copyWith(
                  color: _selectedCategory == 'Select Game Categories'
                      ? AppTheme.textLight
                      : AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_drop_down_rounded,
              color: Color(0xFF9C27B0), // Matching purple
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernGameModeSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withAlpha((255 * 0.8).round()),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game Mode',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),
                Row(
                  children: [
                    Expanded(
                      child: _buildModernModeCard(
                        false,
                        'Besides me',
                        'Play with someone next to you',
                        Icons.person_rounded,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: _buildModernModeCard(
                        true,
                        'Invite',
                        'Send invitation to play remotely',
                        Icons.mail_outline_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSM),
                // Mode explanation
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: _isOnlineSelected
                        ? const Color.fromRGBO(33, 150, 243, 0.1)
                        : const Color.fromRGBO(255, 152, 0, 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(
                      color: _isOnlineSelected
                          ? const Color.fromRGBO(33, 150, 243, 0.3)
                          : const Color.fromRGBO(255, 152, 0, 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isOnlineSelected ? Icons.info_outline : Icons.lightbulb_outline,
                        color: _isOnlineSelected
                            ? const Color(0xFF2196F3)
                            : const Color(0xFFFF9800),
                        size: 16,
                      ),
                      const SizedBox(width: AppTheme.spaceXS),
                      Expanded(
                        child: Text(
                          _isOnlineSelected
                              ? 'Players join via a game link. Great for remote play.'
                              : 'All players use this device. Perfect for local fun.',
                          style: AppTheme.labelMedium.copyWith(
                            color: _isOnlineSelected
                                ? const Color(0xFF2196F3)
                                : const Color(0xFFFF9800),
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
      ),
    );
  }

  Widget _buildModernModeCard(bool isOnline, String title, String subtitle, IconData icon) {
    final isSelected = _isOnlineSelected == isOnline;

    // Different colors for invite vs besides me modes
    final Color iconColor = isOnline
        ? const Color(0xFF2196F3) // Vibrant blue for invite mode
        : const Color(0xFFFF9800); // Vibrant orange for besides me mode

    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside of text fields
        FocusScope.of(context).requestFocus(FocusNode());
        setState(() {
          _isOnlineSelected = isOnline;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              iconColor.withAlpha((255 * 0.15).round()),
              iconColor.withAlpha((255 * 0.05).round()),
            ],
          )
              : null,
          color: !isSelected ? AppTheme.glassWhite.withAlpha((255 * 0.6).round()) : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected ? iconColor : AppTheme.glassBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? iconColor : iconColor.withAlpha((255 * 0.7).round()),
              size: 32,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              title,
              style: AppTheme.bodyLarge.copyWith(
                color: isSelected ? iconColor : AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              subtitle,
              style: AppTheme.labelMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernGameSettingsSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withAlpha((255 * 0.8).round()),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game Configuration',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),
                if (widget.gameType != 'What happened?') ...[
                  _buildModernSettingRow(
                    'Questions',
                    _buildModernQuestionCounter(),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                ],
                _buildModernSettingRow(
                  'Time of Discussion',
                  _buildModernTimeToggle(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  void _showCategorySelector() {
    // Get categories based on game type
    List<String> categories = _getCategoriesForGameType();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppTheme.spaceSM),
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTheme.radiusXL),
            topRight: Radius.circular(AppTheme.radiusXL),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select Categories', style: AppTheme.headlineMedium),
            const SizedBox(height: AppTheme.spaceSM),
            SizedBox(
              height: 300, // Set a fixed height for the list
              child: ListView(
                children: [
                  ...categories.map(
                        (category) => ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(category).withAlpha((255 * 0.1).round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getCategoryIcon(category),
                          color: _getCategoryColor(category),
                          size: 24,
                        ),
                      ),
                      title: Text(
                        category,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                          // Update the title for Get to know games when category changes
                          if (widget.gameType == 'Get to know') {
                            String randomName = _generateRandomName();
                            _gameTitleController.text = '$_selectedCategory with $randomName';
                          }
                        });
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getCategoriesForGameType() {
    switch (widget.gameType) {
      case 'What happened?': // Story game
        return ['AI', 'Blockchain', 'Gaming', 'AR/VR', 'IoT', 'Cloud'];
      case 'Get to know': // Get to know game with specific question types
        return ['Compatibility', 'Get to Know', 'Discussion'];
      case 'Everyday Tricks':
      case 'One is Correct':
      default: // Quiz games
        return ['Science', 'History', 'Sports', 'Entertainment', 'Geography', 'Technology', 'Arts', 'Literature'];
    }
  }

  IconData _getCategoryIcon(String category) {
    // Get to Know game categories
    if (category == 'Compatibility') return Icons.favorite_rounded;
    if (category == 'Get to Know') return Icons.people_rounded;
    if (category == 'Discussion') return Icons.chat_bubble_rounded;

    // Story game categories
    if (category == 'AI') return Icons.psychology_rounded;
    if (category == 'Blockchain') return Icons.link_rounded;
    if (category == 'Gaming') return Icons.videogame_asset_rounded;
    if (category == 'AR/VR') return Icons.view_in_ar_rounded;
    if (category == 'IoT') return Icons.devices_rounded;
    if (category == 'Cloud') return Icons.cloud_rounded;

    // General quiz categories
    switch (category) {
      case 'Science': return Icons.science_rounded;
      case 'History': return Icons.history_edu_rounded;
      case 'Sports': return Icons.sports_soccer_rounded;
      case 'Entertainment': return Icons.movie_rounded;
      case 'Geography': return Icons.public_rounded;
      case 'Technology': return Icons.computer_rounded;
      case 'Arts': return Icons.palette_rounded;
      case 'Literature': return Icons.book_rounded;
      default: return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    // Get to Know game categories with distinct colors
    if (category == 'Compatibility') return const Color(0xFFE91E63); // Pink for love/compatibility
    if (category == 'Get to Know') return const Color(0xFF2196F3); // Blue for getting to know
    if (category == 'Discussion') return const Color(0xFF4CAF50); // Green for discussion

    // Story game categories
    if (category == 'AI') return const Color(0xFF9C27B0); // Purple for AI
    if (category == 'Blockchain') return const Color(0xFFFF9800); // Orange for blockchain
    if (category == 'Gaming') return const Color(0xFFF44336); // Red for gaming
    if (category == 'AR/VR') return const Color(0xFF00BCD4); // Cyan for AR/VR
    if (category == 'IoT') return const Color(0xFF8BC34A); // Light green for IoT
    if (category == 'Cloud') return const Color(0xFF607D8B); // Blue grey for cloud

    // General quiz categories
    switch (category) {
      case 'Science': return const Color(0xFF4CAF50); // Green
      case 'History': return const Color(0xFF795548); // Brown
      case 'Sports': return const Color(0xFFFF5722); // Deep orange
      case 'Entertainment': return const Color(0xFFE91E63); // Pink
      case 'Geography': return const Color(0xFF2196F3); // Blue
      case 'Technology': return const Color(0xFF9C27B0); // Purple
      case 'Arts': return const Color(0xFFFF9800); // Orange
      case 'Literature': return const Color(0xFF673AB7); // Deep purple
      default: return const Color(0xFF757575); // Grey
    }
  }

  Widget _buildModernSettingRow(String label, Widget control) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: control,
        ),
      ],
    );
  }

  Widget _buildModernQuestionCounter() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite.withAlpha((255 * 0.6).round()),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              if (_questionCount > 5) {
                setState(() {
                  _questionCount -= 5;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              child: const Icon(
                Icons.remove_rounded,
                color: Color(0xFFFF5722), // Vibrant red for minus
                size: 20,
              ),
            ),
          ),
          Flexible(
            child: Text(
              '$_questionCount questions',
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          GestureDetector(
            onTap: () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              if (_questionCount < 50) {
                setState(() {
                  _questionCount += 5;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFF4CAF50), // Vibrant green for plus
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTimeToggle() {
    return Column(
      children: [
        // Switch Row
        Container(
          decoration: BoxDecoration(
            color: AppTheme.glassWhite.withAlpha((255 * 0.6).round()),
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(color: AppTheme.glassBorder, width: 1),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMD,
            vertical: AppTheme.spaceSM,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isUnlimitedDiscussion ? 'Unlimited' : '${_discussionTime}s',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Switch(
                value: !_isUnlimitedDiscussion,
                onChanged: (value) {
                  // Dismiss keyboard when tapping outside of text fields
                  FocusScope.of(context).requestFocus(FocusNode());
                  setState(() {
                    _isUnlimitedDiscussion = !value;
                  });
                },
                activeThumbColor: AppTheme.primary,
                inactiveThumbColor: AppTheme.textSecondary,
                inactiveTrackColor: AppTheme.textSecondary.withAlpha((255 * 0.3).round()),
              ),
            ],
          ),
        ),

        // Time Controls (only show when not unlimited)
        if (!_isUnlimitedDiscussion) ...[
          const SizedBox(height: AppTheme.spaceXS),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.glassWhite.withAlpha((255 * 0.6).round()),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder, width: 1),
            ),
            child: Row(
              children: [
                // Minus Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // Dismiss keyboard when tapping outside of text fields
                      FocusScope.of(context).requestFocus(FocusNode());
                      setState(() {
                        if (_discussionTime > 6) {
                          _discussionTime--;
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      child: const Icon(
                        Icons.remove_rounded,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),

                // Time Display
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha((255 * 0.1).round()),
                      border: const Border.symmetric(
                        vertical: BorderSide(color: AppTheme.glassBorder, width: 1),
                      ),
                    ),
                    child: Text(
                      '${_discussionTime}s',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Plus Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // Dismiss keyboard when tapping outside of text fields
                      FocusScope.of(context).requestFocus(FocusNode());
                      setState(() {
                        _discussionTime++;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildModernCreateButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary,
            AppTheme.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha((255 * 0.3).round()),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
        ),
        onPressed: () {
          // Dismiss keyboard when tapping outside of text fields
          FocusScope.of(context).requestFocus(FocusNode());
          _validateAndCreateGame();
        },
        child: Text(
          'Create Game',
          style: AppTheme.headlineMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
