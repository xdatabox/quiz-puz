import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_system.dart';
import 'game_summary_screen.dart';

class AllGamesScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> games;
  final String sectionType;

  const AllGamesScreen({
    super.key,
    required this.title,
    required this.games,
    required this.sectionType,
  });

  @override
  State<AllGamesScreen> createState() => _AllGamesScreenState();
}

class _AllGamesScreenState extends State<AllGamesScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredGames = [];
  String selectedFilter = 'All';
  
  final List<String> filterOptions = ['All', 'Open', 'Finished', 'Timed Out'];

  @override
  void initState() {
    super.initState();
    filteredGames = List.from(widget.games);
    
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
    
    _animationController.forward();
    
    _searchController.addListener(_filterGames);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterGames() {
    setState(() {
      filteredGames = widget.games.where((game) {
        final matchesSearch = game['title']
            .toString()
            .toLowerCase()
            .contains(_searchController.text.toLowerCase());
        
        final matchesFilter = selectedFilter == 'All' || 
            _getGameStatus(game).toLowerCase() == selectedFilter.toLowerCase();
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  String _getGameStatus(Map<String, dynamic> game) {
    // Return explicit status if provided
    if (game.containsKey('gameStatus')) {
      return game['gameStatus'];
    }
    
    // For game invitations, determine status based on invitation state
    final hour = int.tryParse(game['time'].toString().split(':')[0]) ?? 0;
    if (widget.sectionType == 'Game Invitations') {
      // Logic for invitation status (waiting, accepted, refused)
      if (hour < 8) return 'Waiting';
      if (hour >= 8 && hour < 16) return 'Accepted';
      return 'Refused';
    } else {
      // For unfinished games: Open, Finished, or Timed Out
      if (hour < 10) return 'Open';
      if (hour >= 10 && hour < 14) return 'Finished';
      return 'Timed Out';
    }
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
                  _buildSearchBar(),
                  _buildFilterChips(),
                  Expanded(
                    child: _buildGamesList(),
                  ),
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
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  '${filteredGames.length} ${filteredGames.length == 1 ? 'game' : 'games'}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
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

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: AppTheme.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search games...',
                hintStyle: GoogleFonts.poppins(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
              ),
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus(); // Dismiss keyboard
                _searchController.clear();
              },
              child: const Icon(
                Icons.clear_rounded,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceMD),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
        itemCount: filterOptions.length,
        itemBuilder: (context, index) {
          final filter = filterOptions[index];
          final isSelected = selectedFilter == filter;
          
          return Container(
            margin: const EdgeInsets.only(right: AppTheme.spaceSM),
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus(); // Dismiss keyboard
                setState(() {
                  selectedFilter = filter;
                });
                _filterGames();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD,
                  vertical: AppTheme.spaceSM,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppTheme.glassBorder,
                  ),
                  boxShadow: isSelected ? AppTheme.shadowGlow : AppTheme.shadowSmall,
                ),
                child: Text(
                  filter,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGamesList() {
    if (filteredGames.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      itemCount: filteredGames.length,
      itemBuilder: (context, index) {
        final game = filteredGames[index];
        return _buildGameCard(game, index);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLG),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            'No games found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Try adjusting your search or filter criteria',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(Map<String, dynamic> game, int index) {
    final status = _getGameStatus(game);
    final statusColor = _getStatusColor(status);
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          onTap: () {
            FocusScope.of(context).unfocus(); // Dismiss keyboard
            _navigateToGameDetails(game);
          },
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (game['gradient'][0] as Color).withValues(alpha: 0.05),
                  Colors.white,
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(
                color: (game['gradient'][0] as Color).withValues(alpha: 0.2),
              ),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: game['gradient']),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    boxShadow: [
                      BoxShadow(
                        color: (game['gradient'][0] as Color).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    game['icon'] as IconData,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              game['title'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceSM,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              status,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            game['time'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          const Icon(
                            Icons.group_rounded,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            game['players'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: (game['details'] as List<String>).map((detail) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundSecondary,
                              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                            ),
                            child: Text(
                              detail,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSM),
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
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      // Game invitation statuses
      case 'waiting':
        return AppTheme.warning;
      case 'accepted':
        return AppTheme.success;
      case 'refused':
        return AppTheme.error;
      // Unfinished game statuses
      case 'open':
        return AppTheme.primary;
      case 'finished':
        return AppTheme.success;
      case 'timed out':
        return AppTheme.error;
      // Legacy statuses for backward compatibility
      case 'active':
        return AppTheme.success;
      case 'paused':
        return AppTheme.warning;
      case 'recent':
        return AppTheme.textSecondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  void _navigateToGameDetails(Map<String, dynamic> game) {
    // Convert the game card data to game summary format
    final gameData = {
      'title': game['title'],
      'status': widget.sectionType == 'Unfinished Games' ? 'unfinished' : 'invited',
      'type': 'Quiz',
      'questionCount': 10,
      'difficulty': 'Medium',
      'category': (game['details'] as List<String>).join(', '),
      'players': ['Player 1', 'Player 2', 'Player 3'],
      'maxPlayers': 4,
      'availability': {
        'available': ['Player 1', 'Player 2'],
        'busy': ['Player 3'],
        'unknown': <String>[],
      },
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameSummaryScreen(game: gameData),
      ),
    );
  }
}