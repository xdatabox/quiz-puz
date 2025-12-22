import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'design_system.dart';
import 'story_start_screen.dart';
import 'l10n/app_localizations.dart';

class StoryPlayersReadyScreen extends StatefulWidget {
  final List<String> players;
  final String category;
  final String selectedStory;
  final String storySolution;
  final int questionCount;
  final Map<String, dynamic>? storyData;
  final bool isUnlimitedDiscussion;
  final int discussionTime;

  const StoryPlayersReadyScreen({
    super.key,
    required this.players,
    required this.category,
    required this.selectedStory,
    required this.storySolution,
    required this.questionCount,
    this.storyData,
    this.isUnlimitedDiscussion = true,
    this.discussionTime = 0,
  });

  @override
  State<StoryPlayersReadyScreen> createState() => _StoryPlayersReadyScreenState();
}

class _StoryPlayersReadyScreenState extends State<StoryPlayersReadyScreen>
    with TickerProviderStateMixin {
  late List<String> _orderedPlayers;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _showSolution = true;

  @override
  void initState() {
    super.initState();
    // Story games: Owner should NOT be included (they're just the facilitator)
    // The players list passed from choose_players_screen should not contain owner
    _orderedPlayers = List.from(widget.players);
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _reorderPlayer(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final String player = _orderedPlayers.removeAt(oldIndex);
      _orderedPlayers.insert(newIndex, player);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spaceSM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Game Info
                        _buildGameInfo(),
                        
                        const SizedBox(height: AppTheme.spaceMD),
                        
                        // Story Solution for Leader
                        _buildSolutionCard(),
                        
                        const SizedBox(height: AppTheme.spaceMD),
                        
                        // Player Order Section
                        _buildPlayerOrderSection(),
                        
                        const SizedBox(height: AppTheme.spaceMD),
                        
                        // Instructions
                        _buildInstructions(),
                      ],
                    ),
                  ),
                ),
                
                // Bottom Actions
                _buildBottomActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: Row(
        children: [
          MagicCard(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            width: 48,
            height: 48,
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary, size: 24),
          ),
          Expanded(
            child: Center(
              child: Text(
                l10n.playersReady,
                style: AppTheme.headlineLarge.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${_orderedPlayers.length}',
                  style: AppTheme.labelMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameInfo() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceXS),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                l10n.storyGameSetup,
                style: AppTheme.headlineSmall.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spaceXS),
          
          Row(
            children: [
              _buildInfoChip(widget.selectedStory, Icons.book_rounded),
              const SizedBox(width: AppTheme.spaceXS),
              _buildInfoChip(widget.category, Icons.category_rounded),
              const SizedBox(width: AppTheme.spaceXS),
              _buildInfoChip(widget.questionCount == -1 ? '∞ Q' : '${widget.questionCount} Q', Icons.quiz_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceXS,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusXS),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSolutionCard() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFEF3C7),
            Color(0xFFFFE4B5),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.1),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceXS),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.visibility_rounded,
                    color: Color(0xFFD97706),
                    size: 16,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceXS),
                Text(
                  l10n.storySolutionLeaderOnly,
                  style: AppTheme.headlineSmall.copyWith(
                    color: const Color(0xFFD97706),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showSolution = !_showSolution;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceXS,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD97706).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showSolution 
                              ? Icons.visibility_off_rounded 
                              : Icons.visibility_rounded,
                          color: const Color(0xFFD97706),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _showSolution ? l10n.hide : l10n.show,
                          style: AppTheme.labelSmall.copyWith(
                            color: const Color(0xFFD97706),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Solution content
          if (_showSolution)
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceSM, 
                0, 
                AppTheme.spaceSM, 
                AppTheme.spaceSM,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.2)),
                ),
                child: Text(
                  widget.storySolution,
                  style: AppTheme.bodyMedium.copyWith(
                    color: const Color(0xFF78350F),
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerOrderSection() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceXS),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.swap_vert_rounded,
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                l10n.playerOrder,
                style: AppTheme.headlineSmall.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceXS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.1),
                      AppTheme.primaryLight.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.touch_app_rounded,
                      color: AppTheme.primary,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.dragToReorder,
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spaceXS),
          
          // Reorderable player list
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            onReorder: _reorderPlayer,
            itemCount: _orderedPlayers.length,
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final double animValue = Curves.easeInOut.transform(animation.value);
                  final double elevation = ui.lerpDouble(0, 6, animValue)!;
                  final double scale = ui.lerpDouble(1, 1.02, animValue)!;
                  return Transform.scale(
                    scale: scale,
                    child: Material(
                      elevation: elevation,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                      child: child!,
                    ),
                  );
                },
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final player = _orderedPlayers[index];
              final isLeader = index == 0;
              final l10n = AppLocalizations.of(context)!;
              
              return ReorderableDragStartListener(
                key: ValueKey(player),
                index: index,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                    child: Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    gradient: isLeader
                        ? const LinearGradient(
                            colors: [
                              Color(0xFFFFD700),
                              Color(0xFFFFE135),
                            ],
                          )
                        : AppTheme.card3DGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(
                      color: isLeader 
                          ? const Color(0xFFD97706).withValues(alpha: 0.4)
                          : AppTheme.glassBorder,
                      width: isLeader ? 2 : 1,
                    ),
                    boxShadow: isLeader
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                              offset: const Offset(0, 4),
                              blurRadius: 12,
                            ),
                          ]
                        : AppTheme.shadowSmall,
                  ),
                  child: Row(
                    children: [
                      // Position indicator
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isLeader 
                              ? const Color(0xFFD97706)
                              : AppTheme.primary.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            isLeader ? '👑' : '${index + 1}',
                            style: TextStyle(
                              color: isLeader ? Colors.white : AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: isLeader ? 16 : 14,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: AppTheme.spaceSM),
                      
                      // Player info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              player,
                              style: AppTheme.bodyLarge.copyWith(
                                color: isLeader ? const Color(0xFF78350F) : AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              isLeader ? l10n.storyLeader : l10n.player,
                              style: AppTheme.bodySmall.copyWith(
                                color: isLeader 
                                    ? const Color(0xFF92400E)
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Drag handle
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: (isLeader ? const Color(0xFFD97706) : AppTheme.textSecondary)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                        ),
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: isLeader ? const Color(0xFFD97706) : AppTheme.textSecondary,
                          size: 20,
                        ),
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
      ),
    );
  }

  Widget _buildInstructions() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.05),
            AppTheme.primaryLight.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                l10n.instructions,
                style: AppTheme.headlineSmall.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spaceXS),
          
          Text(
            l10n.storyInstructions,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryLight]
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.4),
                offset: const Offset(0, 8),
                blurRadius: 20,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StoryStartScreen(
                      players: _orderedPlayers,
                      story: widget.storyData ?? {
                        'title': widget.selectedStory,
                        'description': widget.storySolution,
                        'questionCount': widget.questionCount,
                        'color': AppTheme.primary,
                        'icon': Icons.auto_stories_rounded,
                      },
                      category: widget.category,
                      isUnlimitedDiscussion: widget.isUnlimitedDiscussion,
                      discussionTime: widget.discussionTime,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                    const SizedBox(width: AppTheme.spaceXS),
                    Text(
                      l10n.startGame,
                      style: AppTheme.headlineSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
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
}
