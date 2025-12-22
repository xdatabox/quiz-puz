import 'package:flutter/material.dart';
import 'design_system.dart';
import 'enhanced_quiz_screen.dart';

class GameSummaryScreen extends StatefulWidget {
  final Map<String, dynamic> game;

  const GameSummaryScreen({
    super.key,
    required this.game,
  });

  @override
  State<GameSummaryScreen> createState() => _GameSummaryScreenState();
}

class _GameSummaryScreenState extends State<GameSummaryScreen> with TickerProviderStateMixin {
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
                          _buildGameInfoCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          _buildConfigurationCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          _buildPlayersCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          _buildAvailabilityCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          _buildActionButtons(),
                        ],
                      ),
                    ),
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
          const Spacer(),
          Text(
            'Game Summary',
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
    final gameStatus = widget.game['status'] as String;
    final isInvited = gameStatus == 'invited';
    final isUnfinished = gameStatus == 'unfinished';
    
    Color statusColor = AppTheme.primary;
    IconData statusIcon = Icons.gamepad_rounded;
    
    if (isInvited) {
      statusColor = AppTheme.warning;
      statusIcon = Icons.mail_outline_rounded;
    } else if (isUnfinished) {
      statusColor = AppTheme.error;
      statusIcon = Icons.pause_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.1),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: statusColor, width: 2),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [statusColor, statusColor.withValues(alpha: 0.8)],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              boxShadow: AppTheme.shadowGlow,
            ),
            child: Icon(
              statusIcon,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            widget.game['title'] as String,
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              gameStatus.toUpperCase(),
              style: AppTheme.labelMedium.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            isInvited 
                ? 'You have been invited to join this game'
                : isUnfinished
                    ? 'This game was paused and can be resumed'
                    : 'Game information and details',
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

  Widget _buildConfigurationCard() {
    final gameType = widget.game['type'] as String;
    final questionCount = widget.game['questionCount'] as int;
    final difficulty = widget.game['difficulty'] as String? ?? 'Medium';
    final category = widget.game['category'] as String? ?? 'General';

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
              const Icon(
                Icons.settings_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Text(
                'Game Configuration',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          _buildConfigRow('Game Type', gameType, Icons.gamepad_rounded),
          _buildConfigRow('Questions', '$questionCount', Icons.quiz_rounded),
          _buildConfigRow('Difficulty', difficulty, Icons.speed_rounded),
          _buildConfigRow('Category', category, Icons.category_rounded),
          if (widget.game['timeLimit'] != null)
            _buildConfigRow('Time Limit', '${widget.game['timeLimit']} min', Icons.timer_rounded),
        ],
      ),
    );
  }

  Widget _buildConfigRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
            ),
            child: Icon(
              icon,
              color: AppTheme.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersCard() {
    final players = widget.game['players'] as List<String>;
    final playersDetail = widget.game['playersDetail'] as List<Map<String, dynamic>>? ?? [];
    final maxPlayers = widget.game['maxPlayers'] as int? ?? players.length;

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
              const Icon(
                Icons.group_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Text(
                'Players (${players.length}/$maxPlayers)',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _showPlayerExchangeDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSM,
                    vertical: AppTheme.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.primarySoft, Color(0xFF8B5CF6)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Exchange',
                        style: AppTheme.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          // Header row
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
            ),
            child: Row(
              children: [
                const SizedBox(width: 38), // Avatar space
                const SizedBox(width: AppTheme.spaceSM),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Player',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Invitation',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Online/Ready',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          // Player status list with smaller, compact design
          Column(
            children: playersDetail.map((playerDetail) {
              return _buildCompactPlayerItem(playerDetail);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactPlayerItem(Map<String, dynamic> playerDetail) {
    final name = playerDetail['name'] as String;
    final invitationConfirmed = playerDetail['invitationConfirmed'] as bool;
    final confirmationTime = playerDetail['confirmationTime'] as int?;
    final isOnline = playerDetail['isOnline'] as bool;
    final isReady = playerDetail['isReady'] as bool;
    
    String confirmationText;
    if (invitationConfirmed && confirmationTime != null) {
      final time = DateTime.fromMillisecondsSinceEpoch(confirmationTime);
      final now = DateTime.now();
      final difference = now.difference(time);
      
      if (difference.inDays > 0) {
        confirmationText = '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        confirmationText = '${difference.inHours}h ago';
      } else {
        confirmationText = '${difference.inMinutes}m ago';
      }
    } else {
      confirmationText = 'Pending';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
            child: Text(
              name[0].toUpperCase(),
              style: AppTheme.labelSmall.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          
          // Player name
          Expanded(
            flex: 2,
            child: Text(
              name,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          // Invitation confirmation
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: invitationConfirmed ? AppTheme.success : AppTheme.error,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        invitationConfirmed ? Icons.check : Icons.close,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      invitationConfirmed ? 'Y' : 'N',
                      style: AppTheme.labelSmall.copyWith(
                        color: invitationConfirmed ? AppTheme.success : AppTheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  confirmationText,
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Online & Ready status
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isOnline ? AppTheme.success : AppTheme.textSecondary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isOnline ? Icons.check : Icons.close,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isOnline ? 'Y' : 'N',
                      style: AppTheme.labelSmall.copyWith(
                        color: isOnline ? AppTheme.success : AppTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isReady ? AppTheme.success : AppTheme.warning,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isReady ? Icons.check : Icons.schedule,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isReady ? 'Y' : 'N',
                      style: AppTheme.labelSmall.copyWith(
                        color: isReady ? AppTheme.success : AppTheme.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPlayerExchangeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          title: Row(
            children: [
              const Icon(Icons.swap_horiz_rounded, color: AppTheme.primary),
              const SizedBox(width: AppTheme.spaceXS),
              Text(
                'Exchange Player',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a player to replace with a new invitation:',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceMD),
              // List current players (excluding yourself)
              ...((widget.game['playersDetail'] as List<Map<String, dynamic>>?) ?? [])
                  .where((player) => player['name'] != 'You')
                  .map((player) => Container(
                        margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                            child: Text(
                              (player['name'] as String)[0].toUpperCase(),
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            player['name'] as String,
                            style: AppTheme.bodyMedium,
                          ),
                          subtitle: Text(
                            (player['invitationConfirmed'] as bool) ? 'Confirmed' : 'Pending',
                            style: AppTheme.bodySmall.copyWith(
                              color: (player['invitationConfirmed'] as bool) 
                                  ? AppTheme.success 
                                  : AppTheme.warning,
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _exchangePlayer(player['name'] as String),
                        ),
                      )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _exchangePlayer(String playerName) {
    Navigator.pop(context); // Close dialog
    
    // Show confirmation
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          title: const Icon(
            Icons.swap_horiz_rounded,
            color: AppTheme.warning,
            size: 48,
          ),
          content: Text(
            'Are you sure you want to replace $playerName with a new player? This will send them a removal notification and allow you to invite someone else.',
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _performPlayerExchange(playerName);
              },
              child: Text(
                'Replace',
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.warning,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _performPlayerExchange(String playerName) {
    // In a real app, this would handle the player exchange logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$playerName has been removed. You can now invite a new player.'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  Widget _buildAvailabilityCard() {
    final availability = widget.game['availability'] as Map<String, dynamic>? ?? {};
    final availablePlayers = availability['available'] as List<String>? ?? [];
    final busyPlayers = availability['busy'] as List<String>? ?? [];
    final unknownPlayers = availability['unknown'] as List<String>? ?? [];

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
              const Icon(
                Icons.schedule_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Text(
                'Player Availability',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          if (availablePlayers.isNotEmpty)
            _buildAvailabilitySection(
              'Available Now',
              availablePlayers,
              AppTheme.success,
              Icons.check_circle_rounded,
            ),
          if (busyPlayers.isNotEmpty) ...[
            if (availablePlayers.isNotEmpty) const SizedBox(height: AppTheme.spaceSM),
            _buildAvailabilitySection(
              'Currently Busy',
              busyPlayers,
              AppTheme.error,
              Icons.do_not_disturb_rounded,
            ),
          ],
          if (unknownPlayers.isNotEmpty) ...[
            if (availablePlayers.isNotEmpty || busyPlayers.isNotEmpty) 
              const SizedBox(height: AppTheme.spaceSM),
            _buildAvailabilitySection(
              'Status Unknown',
              unknownPlayers,
              AppTheme.textSecondary,
              Icons.help_outline_rounded,
            ),
          ],
          if (availablePlayers.isEmpty && busyPlayers.isEmpty && unknownPlayers.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: AppTheme.backgroundSecondary,
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(color: AppTheme.glassBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Text(
                      'No availability information available',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvailabilitySection(String title, List<String> players, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 18,
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Text(
              '$title (${players.length})',
              style: AppTheme.bodyMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceXS),
        Wrap(
          spacing: AppTheme.spaceXS,
          runSpacing: AppTheme.spaceXS,
          children: players.map((player) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceSM,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                player,
                style: AppTheme.labelSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final gameStatus = widget.game['status'] as String;
    final isInvited = gameStatus == 'invited';
    final isUnfinished = gameStatus == 'unfinished';

    return Column(
      children: [
        if (isInvited) ...[
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.success, Color(0xFF059669)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    boxShadow: AppTheme.shadowMedium,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      onTap: () {
                        _acceptInvitation();
                      },
                      child: Center(
                        child: Text(
                          'Accept Invitation',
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
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.error, Color(0xFFDC2626)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    boxShadow: AppTheme.shadowMedium,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      onTap: () {
                        _declineInvitation();
                      },
                      child: Center(
                        child: Text(
                          'Decline',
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
        ] else if (isUnfinished) ...[
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowGlow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () {
                  _resumeGame();
                },
                child: Center(
                  child: Text(
                    'Resume Game',
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.backgroundSecondary,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: AppTheme.shadowSmall,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () {
                  _deleteGame();
                },
                child: Center(
                  child: Text(
                    'Delete Game',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowGlow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () {
                  _startGame();
                },
                child: Center(
                  child: Text(
                    'Start Game',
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
      ],
    );
  }

  void _acceptInvitation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        title: const Icon(
          Icons.check_circle_rounded,
          color: AppTheme.success,
          size: 48,
        ),
        content: Text(
          'Invitation accepted! Game has enough players (2/2). Starting now...',
          style: AppTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close summary screen
              // Navigate to quiz screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EnhancedQuizScreen(
                    quizTitle: widget.game['title'] ?? 'Quiz',
                  ),
                ),
              );
            },
            child: Text(
              'Start Game',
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

  void _declineInvitation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        title: const Icon(
          Icons.cancel_rounded,
          color: AppTheme.error,
          size: 48,
        ),
        content: Text(
          'Are you sure you want to decline this invitation?',
          style: AppTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTheme.labelLarge.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Decline',
              style: AppTheme.labelLarge.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resumeGame() {
    // Navigate to the enhanced quiz screen to resume the game
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnhancedQuizScreen(
          quizTitle: widget.game['title'] ?? 'Quiz',
        ),
      ),
    );
  }

  void _deleteGame() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        ),
        title: const Icon(
          Icons.warning_rounded,
          color: AppTheme.error,
          size: 48,
        ),
        content: Text(
          'Are you sure you want to delete this game? This action cannot be undone.',
          style: AppTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTheme.labelLarge.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, {'action': 'delete'});
            },
            child: Text(
              'Delete',
              style: AppTheme.labelLarge.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    // Navigate to the enhanced quiz screen to start the game
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnhancedQuizScreen(
          quizTitle: widget.game['title'] ?? 'Quiz',
        ),
      ),
    );
  }
}
