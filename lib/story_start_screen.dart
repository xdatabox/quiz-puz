import 'package:flutter/material.dart';
import 'dart:async';
import 'design_system.dart';

class StoryStartScreen extends StatefulWidget {
  final Map<String, dynamic> story;
  final List<String> players;
  final String category;
  final bool isUnlimitedDiscussion;
  final int discussionTime;

  const StoryStartScreen({
    super.key,
    required this.story,
    required this.players,
    required this.category,
    this.isUnlimitedDiscussion = true,
    this.discussionTime = 0,
  });

  @override
  State<StoryStartScreen> createState() => _StoryStartScreenState();
}

class _StoryStartScreenState extends State<StoryStartScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool isGameStarted = false;
  bool isGamePaused = false;
  int currentPlayerIndex = 0;
  List<Map<String, dynamic>> playerResponses = [];
  late List<String> _allPlayers;
  String currentQuestion = '';
  int yesCount = 0;
  int noCount = 0;
  bool showYesNoButtons = false;
  String? selectedWinner;
  // Think-time tracking
  int _elapsedSeconds = 0;
  Timer? _turnTimer;
  final Map<String, List<int>> _thinkTimes = {};
  // Temporary per-player vote selections for parallel voting (index -> 'yes'|'no')
  final Map<int, String> _playerVotes = {};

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
    
    // Initialize player responses
    // Story games: Owner should NOT be playing (they're just the facilitator/leader)
    _allPlayers = List<String>.from(widget.players);

    for (String player in _allPlayers) {
      playerResponses.add({
        'name': player,
        'responses': <String>[],
        'score': 0,
      });
    }
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _turnTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      isGameStarted = true;
      currentQuestion = 'What do you think happened in this story?';
    });
    _startTurnTimer();
  }

  void _pauseGame() {
    setState(() {
      isGamePaused = !isGamePaused;
    });
    if (isGamePaused) {
      _turnTimer?.cancel();
    } else {
      _startTurnTimer(resume: true);
    }
  }

  void _recordResponse(String response, bool isCorrect) {
    if (currentPlayerIndex < playerResponses.length) {
      // store think-time for the current player when recording a response
      final current = _allPlayers[currentPlayerIndex];
      _storeThinkTime(current);
      setState(() {
        playerResponses[currentPlayerIndex]['responses'].add(response);
        if (isCorrect) {
          playerResponses[currentPlayerIndex]['score']++;
        }
        // legacy serial flow: move to next player when leader records for current
        currentPlayerIndex = (currentPlayerIndex + 1) % _allPlayers.length;
      });
      // reset timer for next player
      _resetTurnTimer();
    }
  }

  // Record response for a specific player without advancing the current player index.
  // This enables presenting the same question to all players (parallel mode)
  void _recordResponseForPlayer(int playerIndex, String response, bool isCorrect) {
    if (playerIndex < 0 || playerIndex >= playerResponses.length) return;
    final playerName = _allPlayers[playerIndex];
    // store think-time for this player
    _storeThinkTime(playerName);
    setState(() {
      playerResponses[playerIndex]['responses'].add(response);
      if (isCorrect) {
        playerResponses[playerIndex]['score']++;
      }
    });
  }

  // Toggle/set a player's vote locally and update the on-screen totals.
  // Auto-commits the vote immediately
  void _setPlayerVote(int playerIndex, String vote) {
    final previous = _playerVotes[playerIndex];
    if (previous == vote) return; // no change

    setState(() {
      // adjust totals
      if (previous == 'yes') yesCount--;
      if (previous == 'no') noCount--;

      if (vote == 'yes') yesCount++;
      if (vote == 'no') noCount++;

      _playerVotes[playerIndex] = vote;
    });
    
    // Auto-commit immediately
    final isYes = vote == 'yes';
    _recordResponseForPlayer(playerIndex, isYes ? 'Yes vote' : 'No vote', isYes);
  }

  void _startTurnTimer({bool resume = false}) {
    if (widget.isUnlimitedDiscussion) return;
    _turnTimer?.cancel();
    _turnTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || isGamePaused) return;
      setState(() {
        _elapsedSeconds++;
      });
      if (_elapsedSeconds >= widget.discussionTime && !widget.isUnlimitedDiscussion) {
        // auto-stop on timeout
        _turnTimer?.cancel();
      }
    });
  }

  void _storeThinkTime(String player) {
    if (widget.isUnlimitedDiscussion) return;
    final used = _elapsedSeconds.clamp(0, widget.discussionTime);
    _thinkTimes.putIfAbsent(player, () => <int>[]).add(used);
  }

  void _resetTurnTimer() {
    _turnTimer?.cancel();
    _elapsedSeconds = 0;
    _startTurnTimer();
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _outlineIconButton({
    required IconData icon,
    String? tooltip,
    required VoidCallback onTap,
    Color? color,
    double? width,
  }) {
    return SizedBox(
      height: 44,
      width: width ?? 44,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: color?.withValues(alpha: 0.3) ?? AppTheme.glassBorder,
            width: color != null ? 2 : 1,
          ),
        ),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          icon: Icon(
            icon, 
            color: color ?? AppTheme.textSecondary, 
            size: 22,
          ),
        ),
      ),
    );
  }

  void _showResults() {
    // Sort players by score
    final sortedPlayers = List<Map<String, dynamic>>.from(playerResponses);
    sortedPlayers.sort((a, b) => b['score'].compareTo(a['score']));
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTheme.radiusXL),
            topRight: Radius.circular(AppTheme.radiusXL),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              'Game Results',
              style: AppTheme.headlineLarge.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Expanded(
              child: ListView.builder(
                itemCount: sortedPlayers.length,
                itemBuilder: (context, index) {
                  final player = sortedPlayers[index];
                  final isWinner = index == 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    decoration: BoxDecoration(
                      gradient: isWinner 
                          ? const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)])
                          : AppTheme.card3DGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      boxShadow: isWinner ? AppTheme.shadowGlow : AppTheme.shadowMedium,
                    ),
                    child: Row(
                      children: [
                        if (isWinner)
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 32,
                          )
                        else
                          CircleAvatar(
                            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                            child: Text(
                              '${index + 1}',
                              style: AppTheme.titleMedium.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        const SizedBox(width: AppTheme.spaceMD),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                player['name'],
                                style: AppTheme.titleMedium.copyWith(
                                  color: isWinner ? Colors.white : AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${player['responses'].length} responses',
                                style: AppTheme.bodySmall.copyWith(
                                  color: isWinner 
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSM,
                            vertical: AppTheme.spaceXS,
                          ),
                          decoration: BoxDecoration(
                            color: isWinner 
                                ? Colors.white.withValues(alpha: 0.2)
                                : AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                          ),
                          child: Text(
                            '${player['score']} pts',
                            style: AppTheme.labelLarge.copyWith(
                              color: isWinner ? Colors.white : AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  onTap: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: Center(
                    child: Text(
                      'Finish Game',
                      style: AppTheme.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.spaceMD),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStoryCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          if (!isGameStarted) _buildPlayersGrid(),
                          if (isGameStarted && !isGamePaused) _buildGameInterface(),
                          if (isGamePaused) _buildPauseInterface(),
                        ],
                      ),
                    ),
                  ),
                  if (!isGameStarted) _buildStartButton(),
                  if (isGameStarted) _buildGameControls(),
                ],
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
          Column(
            children: [
              Text(
                widget.story['title'],
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (isGameStarted)
                Text(
                  'Current: ${_allPlayers[currentPlayerIndex]}${widget.isUnlimitedDiscussion ? '' : ' • ${_formatTime(_elapsedSeconds)}'}',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildStoryCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (widget.story['color'] as Color? ?? AppTheme.primary).withValues(alpha: 0.1),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: widget.story['color'] as Color? ?? AppTheme.primary, width: 2),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: (widget.story['color'] as Color? ?? AppTheme.primary).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Icon(
                  widget.story['icon'] as IconData? ?? Icons.auto_stories_rounded,
                  color: widget.story['color'] as Color? ?? AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: Text(
                  widget.story['title'] as String,
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            widget.story['description'] as String,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Players Ready (${widget.players.length})',
          style: AppTheme.headlineMedium.copyWith(
            color: AppTheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: ResponsiveLayout.adaptiveGridDelegate(
            context,
            // Reduced max extents to make tiles more compact on all breakpoints
            mobileMaxExtent: 260,
            tabletMaxExtent: 240,
            desktopMaxExtent: 300,
            mainAxisSpacing: AppTheme.spaceXS,
            crossAxisSpacing: AppTheme.spaceXS,
            // Increase aspect ratio so tiles become shorter (less tall)
            childAspectRatio: 2.8,
          ),
          itemCount: _allPlayers.length,
          itemBuilder: (context, index) {
            final player = _allPlayers[index];
            return Container(
              padding: const EdgeInsets.all(AppTheme.spaceXS),
              decoration: BoxDecoration(
                gradient: AppTheme.card3DGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border: Border.all(color: AppTheme.glassBorder),
                boxShadow: AppTheme.shadowMedium,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
                    child: Text(
                      player[0].toUpperCase(),
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          player,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Ready',
                          style: AppTheme.labelSmall.copyWith(
                            color: AppTheme.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.success,
                    size: 14,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGameInterface() {
    final currentPlayer = widget.players[currentPlayerIndex];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(color: AppTheme.glassBorder),
            boxShadow: AppTheme.shadowSmall,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: AppTheme.textSecondary, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Current: $currentPlayer',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!widget.isUnlimitedDiscussion)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _elapsedSeconds > widget.discussionTime * 0.8 
                                ? const Color(0xFFEF4444) 
                                : _elapsedSeconds > widget.discussionTime * 0.6
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFF10B981),
                            _elapsedSeconds > widget.discussionTime * 0.8 
                                ? const Color(0xFFDC2626) 
                                : _elapsedSeconds > widget.discussionTime * 0.6
                                ? const Color(0xFFD97706)
                                : const Color(0xFF059669),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        boxShadow: AppTheme.shadowSmall,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Thinking: ${_formatTime(_elapsedSeconds)}',
                            style: AppTheme.labelMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (widget.discussionTime > 0) ...[
                            const SizedBox(width: 4),
                            Text(
                              '/ ${_formatTime(widget.discussionTime)}',
                              style: AppTheme.labelSmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  border: Border.all(color: AppTheme.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.help_outline_rounded,
                          color: AppTheme.textSecondary,
                          size: 18,
                        ),
                        const SizedBox(width: AppTheme.spaceXS),
                        Text(
                          'Question',
                          style: AppTheme.labelMedium.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      currentQuestion,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        _buildLeaderControls(),
      ],
    );
  }

  Widget _buildPauseInterface() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      child: Column(
        children: [
          const Icon(
            Icons.pause_circle_filled_rounded,
            size: 64,
            color: AppTheme.warning,
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            'Game Paused',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.warning,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Take your time to discuss or clarify the story.',
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryLight],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          boxShadow: AppTheme.shadowGlow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            onTap: _startGame,
            child: Center(
              child: Text(
                'Start Game',
                style: AppTheme.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameControls() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: AppTheme.shadowMedium,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radiusXL),
          topRight: Radius.circular(AppTheme.radiusXL),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _buildModernButton(
                icon: isGamePaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                label: isGamePaused ? 'Resume' : 'Pause',
                onTap: _pauseGame,
                gradient: isGamePaused 
                    ? const LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)])
                    : const LinearGradient(colors: [Color(0xFFFF9800), Color(0xFFFFB74D)]),
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Expanded(
              child: _buildModernButton(
                icon: Icons.assessment_rounded,
                label: 'Results',
                onTap: _showResults,
                gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF64B5F6)]),
              ),
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Expanded(
              child: _buildModernButton(
                icon: Icons.emoji_events_rounded,
                label: selectedWinner != null ? 'Winner' : 'Winner',
                onTap: () {
                  if (selectedWinner != null) {
                    _declareWinner(selectedWinner!);
                  } else {
                    // Show winner selection
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (context) => Container(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        decoration: BoxDecoration(
                          gradient: selectedWinner != null
                              ? const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)])
                              : const LinearGradient(colors: [
                                  AppTheme.primary,
                                  AppTheme.primaryLight,
                                ]),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceMD),
                            Text(
                              'Select Winner',
                              style: AppTheme.headlineMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceMD),
                            ...widget.players.map((player) => 
                              Container(
                                margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                    onTap: () {
                                      Navigator.pop(context);
                                      setState(() {
                                        selectedWinner = player;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(AppTheme.spaceMD),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.card3DGradient,
                                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                        border: Border.all(color: AppTheme.glassBorder),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                                            child: Text(
                                              player[0].toUpperCase(),
                                              style: AppTheme.titleMedium.copyWith(
                                                color: AppTheme.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppTheme.spaceMD),
                                          Expanded(
                                            child: Text(
                                              player,
                                              style: AppTheme.titleMedium.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 16,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceSM),
                          ],
                        ),
                      ),
                    );
                  }
                },
                gradient: selectedWinner != null
                    ? const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)])
                    : const LinearGradient(colors: [
                        AppTheme.primary,
                        AppTheme.primaryLight,
                      ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required LinearGradient gradient,
    bool fullWidth = false,
  }) {
    return Container(
      height: 56,
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withValues(alpha: 0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: AppTheme.spaceXS),
                Flexible(
                  child: Text(
                    label,
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderControls() {
    return Column(
      children: [
        if (!showYesNoButtons) ...[
          Row(
            children: [
              _outlineIconButton(
                icon: Icons.check_rounded,
                tooltip: 'Correct',
                onTap: () => _recordResponse('Correct guess', true),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              _outlineIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Incorrect',
                onTap: () => _recordResponse('Incorrect guess', false),
              ),
            ],
          ),
        ] else ...[
          // Clean Y/N Interface Design
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Individual Player Cards
              ...widget.players.asMap().entries.map((entry) {
                int index = entry.key;
                String player = entry.value;
                bool isCurrentPlayer = index == currentPlayerIndex;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(
                      color: isCurrentPlayer ? AppTheme.primary : Colors.grey.withValues(alpha: 0.2),
                      width: isCurrentPlayer ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Player Avatar
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCurrentPlayer ? AppTheme.primary : Colors.grey.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            player.substring(0, 1).toUpperCase(),
                            style: AppTheme.titleMedium.copyWith(
                              color: isCurrentPlayer ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSM),
                      // Player Name and Thinking Time
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              player,
                              style: AppTheme.titleMedium.copyWith(
                                color: Colors.black87,
                                fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                            if (!widget.isUnlimitedDiscussion && _thinkTimes.containsKey(player)) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 12,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Avg: ${_formatTime(_thinkTimes[player]!.isEmpty ? 0 : (_thinkTimes[player]!.reduce((a, b) => a + b) / _thinkTimes[player]!.length).round())}',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: Colors.grey[600],
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_thinkTimes[player]!.length} turns',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: Colors.grey[500],
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ] else if (!widget.isUnlimitedDiscussion && isCurrentPlayer) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 12,
                                    color: _elapsedSeconds > widget.discussionTime * 0.8 
                                        ? Colors.red[600]
                                        : _elapsedSeconds > widget.discussionTime * 0.6
                                        ? Colors.orange[600]
                                        : Colors.green[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Thinking: ${_formatTime(_elapsedSeconds)}',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: _elapsedSeconds > widget.discussionTime * 0.8 
                                          ? Colors.red[600]
                                          : _elapsedSeconds > widget.discussionTime * 0.6
                                          ? Colors.orange[600]
                                          : Colors.green[600],
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Yes/No Buttons
                      Row(
                        children: [
                          // Yes button
                          GestureDetector(
                            onTap: () => _setPlayerVote(index, 'yes'),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _playerVotes[index] == 'yes' ? Colors.green[600] : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.check,
                                  size: 18,
                                  color: _playerVotes[index] == 'yes' ? Colors.white : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          // No button
                          GestureDetector(
                            onTap: () => _setPlayerVote(index, 'no'),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _playerVotes[index] == 'no' ? Colors.red[600] : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: _playerVotes[index] == 'no' ? Colors.white : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
              
              const SizedBox(height: AppTheme.spaceSM),
              
              // Leader Controls
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Leader Controls',
                      style: AppTheme.titleMedium.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    
                    // Vote Summary (read-only display)
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.green[600],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Yes: $yesCount',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.red[600],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'No: $noCount',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.red[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _declareWinner(String winner) {
    // Update the winner's score
    final winnerIndex = playerResponses.indexWhere((player) => player['name'] == winner);
    if (winnerIndex >= 0) {
      setState(() {
        playerResponses[winnerIndex]['score'] += 10; // Bonus points for winning
      });
    }
    
    // Show winner announcement
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        content: Container(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Text(
                'Winner Declared!',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              Text(
                '$winner has won the story game!',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Continue',
                        style: AppTheme.titleMedium.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showResults();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        ),
                      ),
                      child: Text(
                        'Show Results',
                        style: AppTheme.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

