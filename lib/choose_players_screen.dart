import 'package:flutter/material.dart';
import 'design_system.dart';
import 'story_selection_screen.dart';
import 'quiz_screen.dart';
import 'invitation_screen.dart';
import 'invite_players_screen.dart';
import 'get_to_know_setup_screen.dart';
import 'get_to_know_game_screen.dart' as gtk;
import 'custom_quiz_builder_screen.dart';

class ChoosePlayersScreen extends StatefulWidget {
  final String gameType;
  final String gameTitle;
  final String selectedCategory;
  final int questionCount;
  final bool isUnlimitedTime;
  final bool isUnlimitedDiscussion;
  final int discussionTime;
  final bool isOnlineMode;
  final List<String>? invitedPlayers; // Auto-add invited players
  final List<CustomQuestion>? customQuestions; // Custom quiz questions
  final Set<int>? initialSelectedQuestionTypes;

  const ChoosePlayersScreen({
    super.key,
    required this.gameType,
    required this.gameTitle,
    required this.selectedCategory,
    required this.questionCount,
    required this.isUnlimitedTime,
    required this.isUnlimitedDiscussion,
    required this.discussionTime,
    this.isOnlineMode = false,
    this.invitedPlayers,
    this.customQuestions,
    this.initialSelectedQuestionTypes,
  });

  @override
  State<ChoosePlayersScreen> createState() => _ChoosePlayersScreenState();
}

class _ChoosePlayersScreenState extends State<ChoosePlayersScreen> with TickerProviderStateMixin {
  final List<String> _players = [];
  final TextEditingController _playerController = TextEditingController();
  bool _enableTeams = false;
  int _teamCount = 2;
  final Map<int, List<String>> _teams = {}; // Team assignments
  bool _showTeamAssignment = false;
  // Creator / owner handling
  final String _ownerName = 'Alex Johnson';
  bool _includeOwner = true; // whether to include creator in player list
  bool _showOwner = true; // whether to show creator at all (hidden for story games)
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
    
    // Automatically add invited players for Get to Know game
    if (widget.gameType.toLowerCase() == 'get to know' && widget.invitedPlayers != null) {
      _players.addAll(widget.invitedPlayers!);
    }
    // Owner visibility and inclusion rules
    _showOwner = !widget.gameType.toLowerCase().contains('story');
    if (widget.gameType.toLowerCase() == 'get to know') {
      // In Get to Know, owner must be included and cannot be excluded
      _includeOwner = true;
    } else {
      // Default include owner for other modes (can be toggled)
      _includeOwner = _showOwner;
    }
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playerController.dispose();
    super.dispose();
  }

  void _addPlayer() {
    if (_playerController.text.trim().isNotEmpty) {
      // For Get to Know games in ONLINE mode, limit to exactly 1 other player (you + 1 = 2 total)
      if (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode && _players.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Get to Know games are limited to 2 players total (you + 1 other)',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
      
      setState(() {
        _players.add(_playerController.text.trim());
        _playerController.clear();
      });
    }
  }

  void _removePlayer(int index) {
    final playerName = _players[index];
    setState(() {
      _players.removeAt(index);
      // Remove player from teams if they were assigned
      for (int teamIndex = 0; teamIndex < _teamCount; teamIndex++) {
        _teams[teamIndex]?.remove(playerName);
      }
    });
  }

  void _createTeams() {
    setState(() {
      _teams.clear();
      // Initialize empty teams
      for (int i = 0; i < _teamCount; i++) {
        _teams[i] = [];
      }
      _showTeamAssignment = true;
    });
  }

  void _autoAssignTeams() {
    // Get all players including owner if applicable
    final allPlayers = List<String>.from(_players);
    if (_showOwner && _includeOwner) {
      allPlayers.insert(0, _ownerName);
    }
    
    if (allPlayers.length < 4) return; // Need at least 4 players for team mode
    
    setState(() {
      _teams.clear();
      
      // Calculate optimal team count to avoid single-player teams
      int optimalTeamCount = _teamCount;
      
      // If we have fewer players than teams, reduce team count
      if (allPlayers.length < _teamCount) {
        optimalTeamCount = allPlayers.length ~/ 2; // At least 2 players per team
        if (optimalTeamCount < 2) optimalTeamCount = 1; // Minimum 1 team
      }
      
      // If distribution would create single-player teams, adjust team count
      int playersPerTeam = allPlayers.length ~/ optimalTeamCount;
      int remainder = allPlayers.length % optimalTeamCount;
      
      // Ensure no team gets only 1 player (unless total players is 2-3)
      if (playersPerTeam == 1 && remainder > 0 && allPlayers.length > 3) {
        optimalTeamCount = allPlayers.length ~/ 2; // Force at least 2 players per team
        if (optimalTeamCount < 2) optimalTeamCount = 2;
      }
      
      // Initialize teams
      for (int i = 0; i < optimalTeamCount; i++) {
        _teams[i] = [];
      }
      
      // Distribute players to avoid single-player teams
      List<String> shuffledPlayers = List.from(allPlayers)..shuffle();
      
      if (allPlayers.length <= 3) {
        // Special case: 2-3 players -> 1 team
        _teams[0] = List.from(shuffledPlayers);
      } else {
        // Distribute players ensuring minimum 2 per team
        int currentTeam = 0;
        for (int i = 0; i < shuffledPlayers.length; i++) {
          _teams[currentTeam]!.add(shuffledPlayers[i]);
          
          // Move to next team, but ensure we don't leave the last player alone
          if (currentTeam < optimalTeamCount - 1) {
            int remainingPlayers = shuffledPlayers.length - i - 1;
            int remainingTeams = optimalTeamCount - currentTeam;
            
            // Only move to next team if remaining players can fill remaining teams with at least 1 each
            // and the current team has at least 2 players
            if (remainingPlayers >= remainingTeams && _teams[currentTeam]!.length >= 2) {
              currentTeam++;
            }
          }
        }
      }
      
      // Clean up any empty teams
      _teams.removeWhere((key, value) => value.isEmpty);
      
      _showTeamAssignment = true;
    });
  }

  void _assignPlayerToTeam(String player, int fromTeam, int toTeam) {
    setState(() {
      // Check if moving this player would leave the source team with only 1 player
      if (fromTeam != -1 && _teams[fromTeam] != null) {
        int sourceTeamSize = _teams[fromTeam]!.length;
        
        // Don't allow move if it would leave source team with only 1 player
        // (unless it's the only way to balance teams)
        if (sourceTeamSize == 2) {
          // Check if there are other teams with only 1 player that need this player more
          bool hasOtherSinglePlayerTeams = _teams.values.any((team) => team.length == 1);
          
          // Only allow the move if we're moving to a team that currently has 1 player
          // or if there are no other single-player teams
          if (!hasOtherSinglePlayerTeams && _teams[toTeam] != null && _teams[toTeam]!.length > 1) {
            // Show a warning but allow the move
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Warning: This will leave a team with only 1 player'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
      
      // Perform the assignment
      if (fromTeam != -1) {
        _teams[fromTeam]?.remove(player);
      }
      _teams[toTeam]?.add(player);
    });
  }

  int _getPlayerTeam(String player) {
    for (int teamIndex = 0; teamIndex < _teamCount; teamIndex++) {
      if (_teams[teamIndex]?.contains(player) == true) {
        return teamIndex;
      }
    }
    return -1; // Not assigned to any team
  }

  bool get _canEnableTeams => ['Everyday Tricks', 'One is Correct'].contains(widget.gameType);

  /// Validates player count based on game mode (individual vs team)
  bool _validatePlayerCount() {
    // Special validation for Get to Know games: exactly 1 other player
    if (widget.gameType.toLowerCase() == 'get to know') {
      return _players.length == 1; // You + 1 other = 2 total players
    }
    
    // Calculate total players including owner if applicable
    final totalPlayers = _players.length + ((_showOwner && _includeOwner) ? 1 : 0);
    
    if (!_enableTeams) {
      // Individual mode: only need 1 invited player (you + them = 2 total)
      return _players.isNotEmpty;
    } else {
      // Team mode: need minimum 4 total players for 2 teams of 2
      if (totalPlayers < 4) {
        return false;
      }
      
      // If teams are assigned, check each team has at least 2 players
      if (_showTeamAssignment) {
        for (int i = 0; i < _teamCount; i++) {
          final teamPlayers = _teams[i] ?? [];
          if (teamPlayers.isNotEmpty && teamPlayers.length < 2) {
            return false; // Team has less than 2 players
          }
        }
        // Also check that all players are assigned to teams
        return !_players.any((player) => _getPlayerTeam(player) == -1);
      }
      
      return true; // Teams not assigned yet, but we have enough players
    }
  }

  /// Returns appropriate player requirement text based on game mode
  String _getPlayerRequirementText() {
    if (!_enableTeams) {
      return 'Add at least 1 player to start a 2-player game';
    } else {
      return 'Add at least 4 players for team mode (2 players per team)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = ResponsiveLayout.isLandscape(context);
    final isTablet = ResponsiveLayout.isTablet(context);
    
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
                child: isLandscape && isTablet 
                    ? _buildLandscapeLayout()
                    : _buildPortraitLayout(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGameInfoCard(),
                const SizedBox(height: AppTheme.spaceMD),
                _buildAddPlayerSection(),
                const SizedBox(height: AppTheme.spaceMD),
                _buildPlayersList(),
                if (_canEnableTeams) ...[
                  const SizedBox(height: AppTheme.spaceMD),
                  _buildTeamSection(),
                ],
              ],
            ),
          ),
        ),
        _buildBottomActions(),
      ],
    );
  }

  Widget _buildLandscapeLayout() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column: Game info and add players
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGameInfoCard(),
                      const SizedBox(height: AppTheme.spaceMD),
                      _buildAddPlayerSection(),
                    ],
                  ),
                ),
              ),
              // Right column: Players list and team section
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPlayersList(),
                      if (_canEnableTeams) ...[
                        const SizedBox(height: AppTheme.spaceMD),
                        _buildTeamSection(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildBottomActions(),
      ],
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
              boxShadow: AppTheme.shadowMedium,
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
          const Spacer(),
          Text(
            'Choose Players',
            style: AppTheme.headlineLarge.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildGameInfoCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Game Setup',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          _buildInfoRow('Game Type', widget.gameType),
          _buildInfoRow('Title', widget.gameTitle),
          _buildInfoRow('Category', widget.selectedCategory),
          _buildInfoRow('Questions', widget.questionCount == -1 ? 'Unlimited' : '${widget.questionCount}'),
          _buildInfoRow('Discussion Time', widget.isUnlimitedDiscussion ? 'Unlimited' : '${widget.discussionTime}s'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPlayerSection() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Add Players',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.isOnlineMode) ...[
                const SizedBox(width: AppTheme.spaceSM),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.success, Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                    boxShadow: AppTheme.shadowSmall,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Online',
                        style: AppTheme.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          if (widget.isOnlineMode) ...[
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.success,
                    size: 16,
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  Expanded(
                    child: Text(
                      'You can invite friends from your contacts or send invitations',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  // Stack Invitations and Invite Players vertically
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const InvitationScreen()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceXS,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.success,
                            borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                          ),
                          child: Text(
                            'Invitations',
                            style: AppTheme.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
                      GestureDetector(
                        onTap: () async {
                          final List<String>? invitedPlayers = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const InvitePlayersScreen()),
                          );
                          
                          // Add newly invited players to the players list
                          if (invitedPlayers != null && invitedPlayers.isNotEmpty) {
                            setState(() {
                              for (String player in invitedPlayers) {
                                if (!_players.contains(player)) {
                                  _players.add(player);
                                }
                              }
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceXS,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                          ),
                          child: Text(
                            'Invite Players',
                            style: AppTheme.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
          ],
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? Colors.grey.shade200 : Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(color: AppTheme.glassBorder),
                    boxShadow: AppTheme.shadowSmall,
                  ),
                  child: TextField(
                    controller: _playerController,
                    enabled: !(widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode),
                    decoration: InputDecoration(
                      hintText: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode)
                          ? 'Get to Know games: 2 players only (you + 1 invited player)'
                          : 'Enter player name',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(AppTheme.spaceMD),
                      hintStyle: TextStyle(
                        color: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode)
                            ? Colors.grey.shade600 
                            : null,
                        fontSize: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? 12 : null,
                      ),
                    ),
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              GestureDetector(
                onTap: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? null : () {
                  // Dismiss keyboard when tapping outside of text fields
                  FocusScope.of(context).requestFocus(FocusNode());
                  _addPlayer();
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode)
                        ? LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade500])
                        : const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    boxShadow: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? [] : AppTheme.shadowGlow,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                      onTap: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? null : _addPlayer,
                      child: Icon(
                        Icons.add_rounded,
                        color: (widget.gameType.toLowerCase() == 'get to know' && widget.isOnlineMode) ? Colors.grey.shade600 : Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.isOnlineMode) ...[
                const SizedBox(width: AppTheme.spaceSM),
                GestureDetector(
                  onTap: () {
                    // Dismiss keyboard when tapping outside of text fields
                    FocusScope.of(context).requestFocus(FocusNode());
                    // Then navigate to the invite screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const InvitePlayersScreen()),
                    ).then((invitedPlayers) {
                      if (invitedPlayers != null && invitedPlayers is List<String> && invitedPlayers.isNotEmpty) {
                        setState(() {
                          for (String player in invitedPlayers) {
                            if (!_players.contains(player)) {
                              _players.add(player);
                            }
                          }
                        });
                      }
                    });
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primarySoft, Color(0xFF7C3AED)],
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                      boxShadow: AppTheme.shadowGlow,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        onTap: () async {
                          final List<String>? invitedPlayers = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const InvitePlayersScreen()),
                          );
                          
                          // Add newly invited players to the players list
                          if (invitedPlayers != null && invitedPlayers.isNotEmpty) {
                            setState(() {
                              for (String player in invitedPlayers) {
                                if (!_players.contains(player)) {
                                  _players.add(player);
                                }
                              }
                            });
                          }
                        },
                        child: const Icon(
                          Icons.mail_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersList() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Players',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceSM,
                  vertical: AppTheme.spaceXS,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                ),
                child: Text(
                  // Show counts including owner when owner is included and visible
                  (() {
                    final base = _players.length;
                    final ownerCount = (_showOwner && _includeOwner) ? 1 : 0;
                    if (widget.gameType.toLowerCase() == 'get to know') {
                      return '${base + ownerCount}/1';
                    }
                    return '${base + ownerCount}';
                  })(),
                  style: AppTheme.labelMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          // Show owner row if applicable
          if (_showOwner) ...[
            Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(color: AppTheme.glassBorder),
                boxShadow: AppTheme.shadowSmall,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      _ownerName[0].toUpperCase(),
                      style: AppTheme.labelMedium.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Text(
                      _ownerName,
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.gameType.toLowerCase() != 'get to know')
                    Row(
                      children: [
                        Text('Include', style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary)),
                        const SizedBox(width: 8),
                        Switch(
                          value: _includeOwner,
                          onChanged: (val) {
                            setState(() {
                              _includeOwner = val;
                            });
                          },
                        ),
                      ],
                    )
                  else
                    // For Get to Know, owner is always included - show a small label
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                      ),
                      child: Text('You', style: AppTheme.labelSmall.copyWith(color: AppTheme.primary)),
                    ),
                ],
              ),
            ),
          ],

          if (_players.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceLG),
              child: Column(
                children: [
                  Icon(
                    Icons.group_add_rounded,
                    size: 48,
                    color: AppTheme.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  Text(
                    'No players added yet',
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    _getPlayerRequirementText(),
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textTertiary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...List.generate(_players.length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  border: Border.all(color: AppTheme.glassBorder),
                  boxShadow: AppTheme.shadowSmall,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                      child: Text(
                        _players[index][0].toUpperCase(),
                        style: AppTheme.labelMedium.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: Text(
                        _players[index],
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removePlayer(index),
                      icon: Icon(
                        Icons.remove_circle_rounded,
                        color: AppTheme.error.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTeamSection() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Team Mode',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Switch(
                value: _enableTeams,
                onChanged: (value) {
                  setState(() {
                    _enableTeams = value;
                  });
                },
                activeThumbColor: AppTheme.primary,
              ),
            ],
          ),
          if (_enableTeams) ...[
            const SizedBox(height: AppTheme.spaceSM),
            Row(
              children: [
                Text(
                  'Number of Teams: ',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                    boxShadow: AppTheme.shadowSmall,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _teamCount > 2 ? () {
                          setState(() {
                            _teamCount--;
                            _showTeamAssignment = false; // Reset team assignment
                          });
                        } : null,
                        icon: const Icon(Icons.remove_rounded),
                        iconSize: 20,
                      ),
                      Text(
                        '$_teamCount',
                        style: AppTheme.labelLarge.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        onPressed: _teamCount < 4 ? () {
                          setState(() {
                            _teamCount++;
                            _showTeamAssignment = false; // Reset team assignment
                          });
                        } : null,
                        icon: const Icon(Icons.add_rounded),
                        iconSize: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),
            
            // Team creation buttons - check total players including owner
            if ((_players.length + ((_showOwner && _includeOwner) ? 1 : 0)) >= 4) ...[
              Row(
                children: [
                  const Spacer(),
                  SizedBox(
                    width: 80,
                    height: 28,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        boxShadow: AppTheme.shadowSmall,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          onTap: _autoAssignTeams,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shuffle_rounded, color: Colors.white, size: 12),
                                const SizedBox(width: 3),
                                Text(
                                  'Auto',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  SizedBox(
                    width: 80,
                    height: 28,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.card3DGradient,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        boxShadow: AppTheme.shadowSmall,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          onTap: _createTeams,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.edit_rounded, color: AppTheme.primary, size: 12),
                                const SizedBox(width: 3),
                                Text(
                                  'Manual',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ],
            
            // Team assignment view
            if (_showTeamAssignment) ...[
              const SizedBox(height: AppTheme.spaceSM),
              _buildTeamAssignmentView(),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTeamAssignmentView() {
    final teamColors = [
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF10B981), // Green
      const Color(0xFFEF4444), // Red
      const Color(0xFFF59E0B), // Orange
    ];
    
    final teamNames = ['Team Alpha', 'Team Beta', 'Team Gamma', 'Team Delta'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Team Assignment',
              style: AppTheme.headlineSmall.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceSM,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.1),
                    AppTheme.primaryLight.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                boxShadow: AppTheme.shadowSmall,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.open_with_rounded,
                    color: AppTheme.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Drag & drop players between teams',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceXS),
        
        // Team columns
        SizedBox(
          height: 250,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_teamCount, (teamIndex) {
              final teamColor = teamColors[teamIndex % teamColors.length];
              final teamName = teamNames[teamIndex % teamNames.length];
              final teamPlayers = _teams[teamIndex] ?? [];
              
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: teamIndex < _teamCount - 1 ? AppTheme.spaceXS : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Team header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceXS,
                          vertical: AppTheme.spaceXS,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [teamColor, teamColor.withValues(alpha: 0.8)],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          boxShadow: [
                            BoxShadow(
                              color: teamColor.withValues(alpha: 0.3),
                              offset: const Offset(0, 2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              teamName,
                              style: AppTheme.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${teamPlayers.length} players',
                              style: AppTheme.labelSmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spaceXS),
                      
                      // Team players drop zone
                      Expanded(
                        child: DragTarget<String>(
                          builder: (context, candidateData, rejectedData) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppTheme.spaceXS),
                              decoration: BoxDecoration(
                                color: candidateData.isNotEmpty 
                                    ? teamColor.withValues(alpha: 0.1)
                                    : Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                border: Border.all(
                                  color: candidateData.isNotEmpty 
                                      ? teamColor
                                      : Colors.grey.withValues(alpha: 0.3),
                                  style: BorderStyle.solid,
                                  width: 2,
                                ),
                              ),
                              child: teamPlayers.isEmpty && candidateData.isEmpty
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.group_add_rounded,
                                          color: Colors.grey.withValues(alpha: 0.5),
                                          size: 32,
                                        ),
                                        const SizedBox(height: AppTheme.spaceXS),
                                        Text(
                                          'Drag players here',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: Colors.grey.withValues(alpha: 0.7),
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: teamPlayers.map((player) {
                                        return _buildDraggablePlayer(player, teamColor);
                                      }).toList(),
                                    ),
                            );
                          },
                          onAcceptWithDetails: (DragTargetDetails<String> details) {
                            final player = details.data;
                            final fromTeam = _getPlayerTeam(player);
                            _assignPlayerToTeam(player, fromTeam, teamIndex);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        
        const SizedBox(height: AppTheme.spaceXS),
        
        // Unassigned players
        if (_players.any((player) => _getPlayerTeam(player) == -1)) ...[
          Text(
            'Unassigned Players',
            style: AppTheme.labelLarge.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Wrap(
            spacing: AppTheme.spaceXS,
            runSpacing: AppTheme.spaceXS,
            children: _players.where((player) => _getPlayerTeam(player) == -1).map((player) {
              return _buildDraggablePlayer(player, Colors.grey);
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildDraggablePlayer(String player, Color color) {
    return Draggable<String>(
      data: player,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceSM,
            vertical: AppTheme.spaceXS,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.8)],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: Text(
            player,
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      childWhenDragging: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceSM,
          vertical: AppTheme.spaceXS,
        ),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          player,
          style: AppTheme.bodyMedium.copyWith(
            color: Colors.grey.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceSM,
          vertical: AppTheme.spaceXS,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          border: Border.all(color: color.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: color.withValues(alpha: 0.2),
              child: Text(
                player[0].toUpperCase(),
                style: AppTheme.labelSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Flexible(
              child: Text(
                player,
                style: AppTheme.bodyMedium.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    final bool canContinue = _validatePlayerCount();
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        boxShadow: AppTheme.shadowFloating,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: canContinue 
                    ? const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight])
                    : null,
                color: canContinue ? null : AppTheme.textTertiary,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                boxShadow: canContinue ? AppTheme.shadowGlow : AppTheme.shadowSmall,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  onTap: canContinue ? () {
                    // Navigate to next screen based on game type
                    _navigateToNextScreen();
                  } : null,
                  child: Center(
                    child: Text(
                      'Continue',
                      style: AppTheme.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToNextScreen() {
    // Build final players list including owner when appropriate
    final List<String> finalPlayers = List.from(_players);
    if (_includeOwner && _showOwner) {
      if (!finalPlayers.contains(_ownerName)) {
        finalPlayers.insert(0, _ownerName); // Add owner at the beginning
      }
    }

    if (widget.gameType == 'What happened?') {
      // Story game - navigate to story selection
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StorySelectionScreen(
            players: finalPlayers,
            category: widget.selectedCategory,
            isUnlimitedDiscussion: widget.isUnlimitedDiscussion,
            discussionTime: widget.discussionTime,
          ),
        ),
      );
    } else if (widget.gameType.toLowerCase() == 'get to know') {
      // Get to Know game - always include owner
      final List<String> gtkPlayers = List.from(_players);
      if (!gtkPlayers.contains(_ownerName)) {
        gtkPlayers.insert(0, _ownerName);
      }
      if (gtkPlayers.isNotEmpty) {
        // Find the invited player (not the owner)
        final invitedPlayer = gtkPlayers.firstWhere(
          (player) => player != _ownerName,
          orElse: () => gtkPlayers.first,
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GetToKnowSetupScreen(
              invitedPlayerName: invitedPlayer, // Pass the actual invited player, not the owner
              isFromInvitation: true,
              isOnlineMode: widget.isOnlineMode, // Pass online/offline mode
              initialSelectedQuestionTypes: widget.initialSelectedQuestionTypes?.map((i) {
                      switch (i) {
                        case 0:
                          return gtk.QuestionType.compatibility;
                        case 1:
                          return gtk.QuestionType.getToKnow;
                        case 2:
                          return gtk.QuestionType.discussion;
                        default:
                          return gtk.QuestionType.getToKnow;
                      }
                    }).toSet(),
            ),
          ),
        );
      } else {
        // No players, go to manual setup
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GetToKnowSetupScreen(
              initialSelectedQuestionTypes: widget.initialSelectedQuestionTypes?.map((i) {
                      switch (i) {
                        case 0:
                          return gtk.QuestionType.compatibility;
                        case 1:
                          return gtk.QuestionType.getToKnow;
                        case 2:
                          return gtk.QuestionType.discussion;
                        default:
                          return gtk.QuestionType.getToKnow;
                      }
                    }).toSet(),
            ),
          ),
        );
      }
    } else {
      // Quiz games - navigate directly to quiz screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            quizTitle: widget.gameTitle,
            categories: [widget.selectedCategory],
            players: finalPlayers,
            isUnlimitedTime: widget.isUnlimitedTime,
            timeoutSeconds: widget.discussionTime,
            questionCount: widget.questionCount,
            customQuestions: widget.customQuestions,
            isOnlineMode: widget.isOnlineMode,
          ),
        ),
      );
    }
  }
}
