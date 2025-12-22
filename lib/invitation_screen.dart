import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_system.dart';
import 'game_summary_screen.dart';
import 'user_profile_screen.dart';

class InvitationScreen extends StatefulWidget {
  const InvitationScreen({super.key});

  @override
  State<InvitationScreen> createState() => _InvitationScreenState();
}

class _InvitationScreenState extends State<InvitationScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredInvitations = [];
  // Show only pending invitations by design for this screen
  String selectedFilter = 'Pending';
  // Online-only; toggle removed per UX: only online games are relevant remotely
  final bool onlineOnly = true;
  
  // Filters simplified to Pending-only; history belongs on a separate screen
  final List<String> filterOptions = const ['Pending'];

  // Mock invitation data
  final List<Map<String, dynamic>> allInvitations = [
    {
      'id': '1',
      'hostName': 'Alex Johnson',
      'hostAvatar': 'AJ',
      'gameTitle': 'Quiz Championship',
      'gameType': 'Multi-player Quiz',
      'category': 'Science & Technology',
      'difficulty': 'Hard',
      'questionCount': 15,
      'timeLimit': 30,
      'maxPlayers': 4,
      'currentPlayers': 2,
      'status': 'pending',
      'invitedAt': '2 hours ago',
      'scheduledFor': 'Tomorrow 3:00 PM',
      'isOnline': true,
      'playerList': ['Alex Johnson', 'Sarah Wilson'],
      'gameIcon': Icons.quiz_rounded,
      'statusColor': AppTheme.warning,
    },
    {
      'id': '2',
      'hostName': 'Mike Chen',
      'hostAvatar': 'MC',
      'gameTitle': 'Brain Teasers',
      'gameType': 'Story Game',
      'category': 'Logic & Puzzles',
      'difficulty': 'Medium',
      'questionCount': 12,
      'timeLimit': 25,
      'maxPlayers': 6,
      'currentPlayers': 4,
      'status': 'accepted',
      'invitedAt': '1 day ago',
      'scheduledFor': 'Today 7:00 PM',
      'isOnline': true,
      'playerList': ['Mike Chen', 'Lisa Park', 'Tom Brown', 'Emma Davis'],
      'gameIcon': Icons.psychology_rounded,
      'statusColor': AppTheme.success,
    },
    {
      'id': '3',
      'hostName': 'Jessica White',
      'hostAvatar': 'JW',
      'gameTitle': 'Trivia Night',
      'gameType': 'Team Quiz',
      'category': 'Entertainment',
      'difficulty': 'Easy',
      'questionCount': 20,
      'timeLimit': 45,
      'maxPlayers': 8,
      'currentPlayers': 6,
      'status': 'declined',
      'invitedAt': '3 days ago',
      'scheduledFor': 'Yesterday 6:00 PM',
      'isOnline': false,
      'playerList': ['Jessica White', 'David Kim', 'Anna Lee', 'Chris Taylor', 'Maria Garcia', 'John Smith'],
      'gameIcon': Icons.emoji_events_rounded,
      'statusColor': AppTheme.error,
    },
    {
      'id': '4',
      'hostName': 'Robert Martinez',
      'hostAvatar': 'RM',
      'gameTitle': 'Speed Quiz',
      'gameType': 'Single Player',
      'category': 'General Knowledge',
      'difficulty': 'Medium',
      'questionCount': 8,
      'timeLimit': 15,
      'maxPlayers': 1,
      'currentPlayers': 1,
      'status': 'pending',
      'invitedAt': '5 hours ago',
      'scheduledFor': 'Today 4:00 PM',
      'isOnline': true,
      'playerList': ['Robert Martinez'],
      'gameIcon': Icons.flash_on_rounded,
      'statusColor': AppTheme.warning,
    },
    {
      'id': '5',
      'hostName': 'Sophie Turner',
      'hostAvatar': 'ST',
      'gameTitle': 'History Challenge',
      'gameType': 'Multi-player Quiz',
      'category': 'History',
      'difficulty': 'Hard',
      'questionCount': 18,
      'timeLimit': 40,
      'maxPlayers': 3,
      'currentPlayers': 2,
      'status': 'accepted',
      'invitedAt': '6 hours ago',
      'scheduledFor': 'Tomorrow 2:00 PM',
      'isOnline': false,
      'playerList': ['Sophie Turner', 'James Wilson'],
      'gameIcon': Icons.history_edu_rounded,
      'statusColor': AppTheme.success,
    },
  ];

  @override
  void initState() {
    super.initState();
    filteredInvitations = List.from(allInvitations);
    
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
    _searchController.addListener(_filterInvitations);
    // Apply default filtering: pending + online
    _filterInvitations();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterInvitations() {
    setState(() {
      filteredInvitations = allInvitations.where((invitation) {
        final matchesSearch = invitation['gameTitle']
                .toString()
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()) ||
            invitation['hostName']
                .toString()
                .toLowerCase()
                .contains(_searchController.text.toLowerCase());

        final matchesPending = invitation['status'].toString().toLowerCase() == 'pending';
        final matchesOnlineFilter = !onlineOnly || invitation['isOnline'] == true;

        return matchesSearch && matchesPending && matchesOnlineFilter;
      }).toList();
    });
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
                  _buildFilterSection(),
                  Expanded(
                    child: _buildInvitationsList(),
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
                  'Game Invitations',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  '${filteredInvitations.length} ${filteredInvitations.length == 1 ? 'invitation' : 'invitations'}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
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
                onTap: () {
                  //   Open notifications or settings
                },
                child: const Icon(
                  Icons.notifications_rounded,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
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
                hintText: 'Search invitations or hosts...',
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

  Widget _buildFilterSection() {
    // Streamlined: show only an info banner — this screen lists pending, online invites
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppTheme.spaceMD, AppTheme.spaceMD, AppTheme.spaceMD, AppTheme.spaceSM,
      ),
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt_rounded, color: AppTheme.primary, size: 18),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Text(
              'Showing pending online invitations',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Online toggle removed per UX. All invites shown here are online by default.

  Widget _buildInvitationsList() {
    if (filteredInvitations.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      itemCount: filteredInvitations.length,
      itemBuilder: (context, index) {
        final invitation = filteredInvitations[index];
        return _buildInvitationCard(invitation, index);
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
              Icons.mail_outline_rounded,
              size: 64,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            'No invitations found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Try adjusting your search keywords',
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

  Widget _buildInvitationCard(Map<String, dynamic> invitation, int index) {
    final status = invitation['status'] as String;
    final statusColor = invitation['statusColor'] as Color;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          onTap: () => _navigateToInvitationDetails(invitation),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: AppTheme.card3DGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: AppTheme.shadowMedium,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Host avatar with hotspot to view host profile
                    InkWell(
                      borderRadius: BorderRadius.circular(48),
                      onTap: () => _showHostProfile(invitation),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                            child: Text(
                              invitation['hostAvatar'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppTheme.success,
                                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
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
                                  invitation['gameTitle'] as String,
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
                                  status.toUpperCase(),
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
                          InkWell(
                            onTap: () => _showHostProfile(invitation),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Hosted by ${invitation['hostName']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.info_outline_rounded, size: 14, color: AppTheme.textSecondary),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMD),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundSecondary.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            invitation['gameIcon'] as IconData,
                            color: AppTheme.primary,
                            size: 16,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Expanded(
                            child: Text(
                              invitation['gameType'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '${invitation['currentPlayers']}/${invitation['maxPlayers']} players',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
                      Row(
                        children: [
                          const Icon(
                            Icons.category_rounded,
                            color: AppTheme.textSecondary,
                            size: 14,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Expanded(
                            child: Text(
                              invitation['category'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                            ),
                            child: Text(
                              invitation['difficulty'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXS),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: AppTheme.textSecondary,
                            size: 14,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Text(
                            invitation['scheduledFor'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Invited ${invitation['invitedAt']}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (status == 'pending') ...[
                  const SizedBox(height: AppTheme.spaceMD),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.success, Color(0xFF059669)]),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                            boxShadow: AppTheme.shadowSmall,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                              onTap: () => _acceptInvitation(invitation['id'] as String),
                              child: Center(
                                child: Text(
                                  'Accept',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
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
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundSecondary,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                            border: Border.all(color: AppTheme.glassBorder),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                              onTap: () => _declineInvitation(invitation['id'] as String),
                              child: Center(
                                child: Text(
                                  'Decline',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.error,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showHostProfile(Map<String, dynamic> invitation) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLG),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      invitation['hostAvatar'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invitation['hostName'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Game Host',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Row(
                children: [
                  const Icon(Icons.mail_outline_rounded, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Wants you to join: ${invitation['gameTitle']}',
                      style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMD),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Optional: navigate to full profile screen if desired
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UserProfileScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
                  ),
                  icon: const Icon(Icons.person_search_rounded),
                  label: const Text('View Profile'),
                ),
              ),
              const SizedBox(height: AppTheme.spaceXS),
            ],
          ),
        );
      },
    );
  }

  void _navigateToInvitationDetails(Map<String, dynamic> invitation) {
    final gameData = {
      'title': invitation['gameTitle'],
      'status': 'invited',
      'type': invitation['gameType'],
      'questionCount': invitation['questionCount'],
      'difficulty': invitation['difficulty'],
      'category': invitation['category'],
      'players': invitation['playerList'],
      'maxPlayers': invitation['maxPlayers'],
      'availability': {
        'available': (invitation['playerList'] as List<String>).take(2).toList(),
        'busy': <String>[],
        'unknown': (invitation['playerList'] as List<String>).skip(2).toList(),
      },
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameSummaryScreen(game: gameData),
      ),
    );
  }

  void _acceptInvitation(String invitationId) {
    setState(() {
      final index = allInvitations.indexWhere((inv) => inv['id'] == invitationId);
      if (index >= 0) {
        allInvitations[index]['status'] = 'accepted';
        allInvitations[index]['statusColor'] = AppTheme.success;
      }
    });
    _filterInvitations();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invitation accepted!',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        ),
      ),
    );
  }

  void _declineInvitation(String invitationId) {
    setState(() {
      final index = allInvitations.indexWhere((inv) => inv['id'] == invitationId);
      if (index >= 0) {
        allInvitations[index]['status'] = 'declined';
        allInvitations[index]['statusColor'] = AppTheme.error;
      }
    });
    _filterInvitations();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invitation declined',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        ),
      ),
    );
  }
}
