import 'package:flutter/material.dart';
import 'design_system.dart';
import 'get_to_know_game_screen.dart';

class GetToKnowSetupScreen extends StatefulWidget {
  final String? invitedPlayerName; // Auto-filled when coming from invitation
  final bool isFromInvitation; // Flag to disable manual input
  final bool isOnlineMode; // Whether this is online or offline mode
  final Set<QuestionType>? initialSelectedQuestionTypes;

  const GetToKnowSetupScreen({
    super.key,
    this.invitedPlayerName,
    this.isFromInvitation = false,
    this.isOnlineMode = false, // Default to offline
    this.initialSelectedQuestionTypes,
  });

  @override
  State<GetToKnowSetupScreen> createState() => _GetToKnowSetupScreenState();
}

class _GetToKnowSetupScreenState extends State<GetToKnowSetupScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  GameMode selectedGameMode = GameMode.besideMe;
  late Set<QuestionType> selectedQuestionTypes;
  final TextEditingController _playerNameController = TextEditingController();
  bool _canStart = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Auto-fill player name if coming from invitation
    if (widget.isFromInvitation && widget.invitedPlayerName != null) {
      _playerNameController.text = widget.invitedPlayerName!;
      // Set game mode based on whether it's online or offline
      selectedGameMode = widget.isOnlineMode ? GameMode.invite : GameMode.besideMe;
    }
    // Initialize selected question types from incoming value if provided,
    // otherwise use the default set (all types).
    selectedQuestionTypes = widget.initialSelectedQuestionTypes ?? {
      QuestionType.compatibility,
      QuestionType.getToKnow,
      QuestionType.discussion,
    };
    
    _playerNameController.addListener(_updateCanStart);
    _animationController.forward();
    
    // Set initial state for _canStart
    _updateCanStart();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playerNameController.dispose();
    super.dispose();
  }

  void _updateCanStart() {
    setState(() {
      _canStart = _playerNameController.text.trim().isNotEmpty;
      // This setState will also update the header title
    });
  }

  String _getCategoryName() {
    // Determine the primary category based on selected question types
    if (selectedQuestionTypes.length == 1) {
      if (selectedQuestionTypes.contains(QuestionType.compatibility)) {
        return 'Compatibility';
      } else if (selectedQuestionTypes.contains(QuestionType.getToKnow)) {
        return 'Get to know';
      } else if (selectedQuestionTypes.contains(QuestionType.discussion)) {
        return 'Discussion';
      }
    }
    // If multiple or all types selected, default to "Get to know"
    return 'Get to know';
  }

  String _getDynamicTitle() {
    String playerName = _playerNameController.text.trim();
    if (playerName.isEmpty) {
      return 'Get to Know Game';
    }
    String category = _getCategoryName();
    return '$category with $playerName';
  }

  void _startGame() {
    if (!_canStart) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GetToKnowGameScreen(
          ownerName: 'Alex Johnson', // Owner's name
          otherPlayerName: _playerNameController.text.trim(),
          gameMode: selectedGameMode,
          selectedQuestionTypes: selectedQuestionTypes,
        ),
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
                    _buildHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildGameInfoCard(),
                            const SizedBox(height: AppTheme.spaceLG),
                            // Combined Player Name and Game Mode (side by side when from invitation)
                            if (widget.isFromInvitation)
                              _buildCombinedPlayerAndMode()
                            else
                              Column(
                                children: [
                                  _buildPlayerNameInput(),
                                  const SizedBox(height: AppTheme.spaceLG),
                                  _buildGameModeSelection(),
                                ],
                              ),
                            const SizedBox(height: AppTheme.spaceLG),
                            _buildQuestionTypeSelection(),
                            const SizedBox(height: AppTheme.spaceLG),
                            _buildQuestionTypesInfo(),
                          ],
                        ),
                      ),
                    ),
                    _buildStartButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowSmall,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                _getDynamicTitle(),
                style: AppTheme.headlineLarge.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildGameInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
              ),
              shape: BoxShape.circle,
              boxShadow: AppTheme.shadowMedium,
            ),
            child: const Icon(
              Icons.people_outline,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            'Discover Compatibility',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            'Answer questions together and find out how similar you are! Equal answers increase your match factor.',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCombinedPlayerAndMode() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Invited Player Section
        Expanded(
          child: _buildCompactPlayerNameInput(),
        ),
        const SizedBox(width: AppTheme.spaceMD),
        // Game Mode Section
        Expanded(
          child: _buildCompactGameModeSelection(),
        ),
      ],
    );
  }

  Widget _buildCompactPlayerNameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Invited Player',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXS),
      
        const SizedBox(height: AppTheme.spaceXS),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceSM),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.grey[100]!, Colors.grey[50]!]),
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(
              color: const Color.fromARGB(255, 83, 82, 82),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.mail,
                color: Colors.grey[400]!,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _playerNameController.text,
                      style: AppTheme.titleSmall.copyWith(
                        color: Colors.grey[600]!,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Invited player',
                      style: AppTheme.bodySmall.copyWith(
                        color: Colors.grey[500]!,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactGameModeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Game Mode',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXS),
  
        const SizedBox(height: AppTheme.spaceXS),
        _buildCompactGameModeCard(
          gameMode: widget.isOnlineMode ? GameMode.invite : GameMode.besideMe,
          title: widget.isOnlineMode ? 'Invite' : 'Besides me',
          description: widget.isOnlineMode ? 'Invite-mode' : 'Offline mode',
          icon: widget.isOnlineMode ? Icons.mail_outline : Icons.person,
          color: widget.isOnlineMode ? AppTheme.primary : const Color(0xFF10B981),
          isDisabled: true,
        ),
      ],
    );
  }

  Widget _buildCompactGameModeCard({
    required GameMode gameMode,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    bool isDisabled = false,
  }) {
    bool isSelected = selectedGameMode == gameMode;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: isSelected
          ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)])
          : LinearGradient(colors: [Colors.grey[100]!, Colors.grey[50]!]),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: isSelected ? color : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isSelected ? Colors.white : Colors.grey[400]!,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spaceXS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.titleSmall.copyWith(
                    color: isSelected ? Colors.white : Colors.grey[600]!,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  description,
                  style: AppTheme.bodySmall.copyWith(
                    color: isSelected ? Colors.white.withValues(alpha: 0.9) : Colors.grey[500]!,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerNameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isFromInvitation ? 'Invited Player' : 'Other Player\'s Name',
          style: AppTheme.headlineMedium.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.isFromInvitation) ...[
          const SizedBox(height: AppTheme.spaceXS),
        
        ],
        const SizedBox(height: AppTheme.spaceSM),
        Container(
          decoration: BoxDecoration(
            color: widget.isFromInvitation ? Colors.grey[50] : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(
              color: widget.isFromInvitation 
                ? Colors.grey[300]! 
                : AppTheme.glassBorder,
            ),
            boxShadow: widget.isFromInvitation ? [] : AppTheme.shadowSmall,
          ),
          child: TextField(
            controller: _playerNameController,
            enabled: !widget.isFromInvitation, // Disable when from invitation
            style: AppTheme.bodyLarge.copyWith(
              color: widget.isFromInvitation 
                ? Colors.grey[600] 
                : AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: widget.isFromInvitation 
                ? 'Player added via invitation'
                : 'Enter the other player\'s name',
              hintStyle: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textSecondary,
              ),
              prefixIcon: Icon(
                widget.isFromInvitation ? Icons.mail : Icons.person_outline,
                color: widget.isFromInvitation 
                  ? Colors.grey[400] 
                  : AppTheme.primary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(AppTheme.spaceMD),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGameModeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Game Mode',
          style: AppTheme.headlineMedium.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.isFromInvitation) ...[
          const SizedBox(height: AppTheme.spaceXS),
         
        ],
        const SizedBox(height: AppTheme.spaceSM),
        if (widget.isFromInvitation) 
          // Show only invite mode when from invitation
          _buildGameModeCard(
            gameMode: GameMode.invite,
            title: 'Invite',
            description: 'Invite-mode',
            icon: Icons.mail_outline,
            color: AppTheme.primary,
            isDisabled: true, // Disable interaction
          )
        else
          // Show both modes for manual setup
          Row(
            children: [
              Expanded(
                child: _buildGameModeCard(
                  gameMode: GameMode.besideMe,
                  title: 'Besides me',
                  description: 'Play with someone next to you',
                  icon: Icons.person,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: _buildGameModeCard(
                  gameMode: GameMode.invite,
                  title: 'Invite',
                  description: 'Send an invitation to play remotely',
                  icon: Icons.mail_outline,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildGameModeCard({
    required GameMode gameMode,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    bool isDisabled = false,
  }) {
    bool isSelected = selectedGameMode == gameMode;
    
    return Container(
      height: isDisabled ? 80 : 120, // Reduced height for disabled cards
      decoration: BoxDecoration(
        gradient: isSelected
          ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)])
          : isDisabled 
            ? LinearGradient(colors: [Colors.grey[100]!, Colors.grey[50]!])
            : AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: isSelected ? color : (isDisabled ? Colors.grey[300]! : AppTheme.glassBorder),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected ? AppTheme.shadowGlow : (isDisabled ? [] : AppTheme.shadowSmall),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          onTap: isDisabled ? null : () {
            setState(() {
              selectedGameMode = gameMode;
            });
          },
          child: Padding(
            padding: EdgeInsets.all(isDisabled ? 8 : AppTheme.spaceMD),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected 
                    ? Colors.white 
                    : (isDisabled ? Colors.grey[400]! : color),
                  size: isDisabled ? 20 : 32,
                ),
                SizedBox(height: isDisabled ? 2 : AppTheme.spaceXS),
                Text(
                  title,
                  style: AppTheme.titleMedium.copyWith(
                    color: isSelected 
                      ? Colors.white 
                      : (isDisabled ? Colors.grey[600]! : AppTheme.textPrimary),
                    fontWeight: FontWeight.w600,
                    fontSize: isDisabled ? 12 : null,
                  ),
                ),
                SizedBox(height: isDisabled ? 1 : 2),
                Text(
                  description,
                  style: AppTheme.bodySmall.copyWith(
                    color: isSelected 
                      ? Colors.white.withValues(alpha: 0.9) 
                      : (isDisabled ? Colors.grey[500]! : AppTheme.textSecondary),
                    fontSize: isDisabled ? 10 : null,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionTypeSelection() {
    // Show a read-only summary of selected question types (no need to reselect here)
    // Question Types UI removed per request — show compact placeholder
    return const SizedBox.shrink();
  }

  // _buildQuestionTypeSummaryItem removed — question types UI replaced with a compact placeholder


  Widget _buildQuestionTypesInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question Types',
            style: AppTheme.titleLarge.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          if (selectedQuestionTypes.contains(QuestionType.compatibility))
            _buildQuestionTypeInfo(
              icon: Icons.favorite,
              title: 'Type 1: Compatibility',
              description: 'Simple choices to test how similar you are. Equal answers increase your match factor.',
              example: '"Do you prefer beach or mountains?"',
              color: const Color(0xFFEF4444),
            ),
          if (selectedQuestionTypes.contains(QuestionType.compatibility) && 
              selectedQuestionTypes.contains(QuestionType.getToKnow))
            const SizedBox(height: AppTheme.spaceMD),
          if (selectedQuestionTypes.contains(QuestionType.getToKnow))
            _buildQuestionTypeInfo(
              icon: Icons.person_outline,
              title: 'Type 2: Get to Know',
              description: 'Questions to learn more about each other',
              example: '"What\'s your favorite type of music?"',
              color: const Color(0xFF8B5CF6),
            ),
          if (selectedQuestionTypes.contains(QuestionType.getToKnow) && 
              selectedQuestionTypes.contains(QuestionType.discussion))
            const SizedBox(height: AppTheme.spaceMD),
          if (selectedQuestionTypes.contains(QuestionType.discussion))
            _buildQuestionTypeInfo(
              icon: Icons.chat_bubble_outline,
              title: 'Type 3: Discussion',
              description: 'Deeper topics for meaningful conversations',
              example: '"Is passion or security more important?"',
              color: const Color(0xFF06B6D4),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionTypeInfo({
    required IconData icon,
    required String title,
    required String description,
    required String example,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: AppTheme.spaceMD),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                example,
                style: AppTheme.bodySmall.copyWith(
                  color: color,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: _canStart
            ? const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight])
            : LinearGradient(colors: [Colors.grey[300]!, Colors.grey[400]!]),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          boxShadow: _canStart ? AppTheme.shadowMedium : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            onTap: _canStart ? () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              _startGame();
            } : null,
            child: Center(
              child: Text(
                'Start Game',
                style: AppTheme.titleLarge.copyWith(
                  color: _canStart ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}