import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_system.dart';

class InvitePlayersScreen extends StatefulWidget {
  const InvitePlayersScreen({super.key});

  @override
  State<InvitePlayersScreen> createState() => _InvitePlayersScreenState();
}

class _InvitePlayersScreenState extends State<InvitePlayersScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _searchController = TextEditingController();
  final List<String> _newlyInvitedPlayers = []; // Track newly invited players
  
  // Missing variables needed for the filter implementation
  String selectedListFilter = 'All'; // All | Invited | Played With
  bool filterOnline = false;
  bool filterOpenToPlay = true;
  double maxDistance = 10.0;
  String sortBy = 'default';
  bool showFilters = false;
  List<Map<String, dynamic>> filtered = [];

  // Enhanced player directory with comprehensive data
  final List<Map<String, dynamic>> allPlayers = [
    {
      'name': 'Alex Johnson',
      'avatar': 'AJ',
      'online': true,
      'openToPlay': true,
      'playedWith': true,
      'invited': false,
      'distance': 0.5, // km
      'location': 'Downtown',
      'lastSeen': 'Now',
      'gamesPlayed': 15,
      'invitationStatus': 'none', // none, pending, accepted, declined
    },
    {
      'name': 'Sophie Turner',
      'avatar': 'ST',
      'online': false,
      'openToPlay': true,
      'playedWith': false,
      'invited': true,
      'distance': 2.3,
      'location': 'Uptown',
      'lastSeen': '2 min ago',
      'gamesPlayed': 8,
      'invitationStatus': 'pending',
    },
    {
      'name': 'Mike Chen',
      'avatar': 'MC',
      'online': true,
      'openToPlay': false,
      'playedWith': true,
      'invited': false,
      'distance': 1.8,
      'location': 'City Center',
      'lastSeen': 'Now',
      'gamesPlayed': 23,
      'invitationStatus': 'declined',
    },
    {
      'name': 'Emma Davis',
      'avatar': 'ED',
      'online': true,
      'openToPlay': true,
      'playedWith': false,
      'invited': false,
      'distance': 5.2,
      'location': 'Suburb',
      'lastSeen': 'Now',
      'gamesPlayed': 3,
      'invitationStatus': 'accepted',
    },
    {
      'name': 'David Wilson',
      'avatar': 'DW',
      'online': false,
      'openToPlay': true,
      'playedWith': false,
      'invited': false,
      'distance': 0.8,
      'location': 'Downtown',
      'lastSeen': '5 min ago',
      'gamesPlayed': 12,
      'invitationStatus': 'none',
    },
    {
      'name': 'Lisa Park',
      'avatar': 'LP',
      'online': true,
      'openToPlay': true,
      'playedWith': true,
      'invited': false,
      'distance': 3.1,
      'location': 'Midtown',
      'lastSeen': 'Now',
      'gamesPlayed': 19,
      'invitationStatus': 'none',
    },
    {
      'name': 'James Brown',
      'avatar': 'JB',
      'online': false,
      'openToPlay': false,
      'playedWith': false,
      'invited': false,
      'distance': 7.5,
      'location': 'Westside',
      'lastSeen': '1 hour ago',
      'gamesPlayed': 5,
      'invitationStatus': 'pending',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    _applyFilters();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      filtered = allPlayers.where((p) {
        final q = _searchController.text.trim().toLowerCase();
        final matchesSearch = q.isEmpty || p['name'].toString().toLowerCase().contains(q);
        final matchesList = selectedListFilter == 'All'
            ? true
            : selectedListFilter == 'Invited'
                ? (p['invited'] == true)
                : (p['playedWith'] == true);
        final matchesOnline = !filterOnline || p['online'] == true;
        final matchesOpen = !filterOpenToPlay || p['openToPlay'] == true;
        final matchesDistance = p['distance'] <= maxDistance;
        return matchesSearch && matchesList && matchesOnline && matchesOpen && matchesDistance;
      }).toList();
      
      // Apply sorting
      _applySorting();
    });
  }

  void _applySorting() {
    switch (sortBy) {
      case 'alphabetical':
        filtered.sort((a, b) => a['name'].toString().compareTo(b['name'].toString()));
        break;
      case 'distance':
        filtered.sort((a, b) => a['distance'].compareTo(b['distance']));
        break;
      case 'default':
      default:
        // Default sort: otp -> online -> other
        filtered.sort((a, b) {
          // First priority: Open to play
          if (a['openToPlay'] != b['openToPlay']) {
            return b['openToPlay'] ? 1 : -1;
          }
          // Second priority: Online
          if (a['online'] != b['online']) {
            return b['online'] ? 1 : -1;
          }
          // Third priority: alphabetical
          return a['name'].toString().compareTo(b['name'].toString());
        });
        break;
    }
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
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                  children: [
                    _buildHeader(),
                    _buildSearchBar(),
                    // Compact top row: single 'Bar' chip and a filters icon
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD, vertical: AppTheme.spaceSM),
                      child: Row(
                        children: [
                          // Inline chips list in the requested order: All | Invited | Played With | Bar
                          SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: 4,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final chips = ['All', 'Invited', 'Played With', 'Bar'];
                                final label = chips[i];
                                final selected = selectedListFilter == label;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() => selectedListFilter = label);
                                    _applyFilters();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected ? AppTheme.primary : Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: AppTheme.glassBorder),
                                      boxShadow: AppTheme.shadowSmall,
                                    ),
                                    child: Center(
                                      child: Text(
                                        label,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: selected ? Colors.white : AppTheme.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const Spacer(),
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.tune_rounded, size: 20, color: Colors.white),
                              onPressed: () {
                                setState(() {
                                  showFilters = !showFilters;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildFilters(),
                    Expanded(child: _buildList()),
                  ],
                ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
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
                onTap: () => Navigator.pop(context, _newlyInvitedPlayers),
                child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Invite Players',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    )),
                Text('Find friends who are online or open to play',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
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
          const Icon(Icons.search_rounded, color: AppTheme.textSecondary, size: 20),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search players…',
                hintStyle: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
              ),
              style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textPrimary),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
              },
              child: const Icon(Icons.clear_rounded, color: AppTheme.textSecondary, size: 20),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD, vertical: AppTheme.spaceSM),
      child: Column(
        children: [
          const SizedBox(height: 8),
          
          const SizedBox(height: AppTheme.spaceSM),
          
          // Filter toggle button
          Row(
            children: [
              Text(
                'Filters',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    showFilters = !showFilters;
                  });
                },
                icon: Icon(
                  showFilters ? Icons.expand_less : Icons.expand_more,
                  color: AppTheme.primary,
                ),
                label: Text(
                  showFilters ? 'Hide' : 'Show',
                  style: GoogleFonts.poppins(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          // Collapsible filter panel
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: showFilters ? null : 0,
            child: showFilters
                ? Container(
                    margin: const EdgeInsets.only(top: AppTheme.spaceSM),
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
                        // Sort by dropdown
                        Row(
                          children: [
                            Text(
                              'Sort by:',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.backgroundPrimary,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.glassBorder),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: sortBy,
                                    isExpanded: true,
                                    onChanged: (String? newValue) {
                                      if (newValue != null) {
                                        setState(() {
                                          sortBy = newValue;
                                        });
                                        _applyFilters();
                                      }
                                    },
                                    items: [
                                      DropdownMenuItem(
                                        value: 'default',
                                        child: Text(
                                          'Default (OTP → Online → Other)',
                                          style: GoogleFonts.poppins(fontSize: 13),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'alphabetical',
                                        child: Text(
                                          'Alphabetical',
                                          style: GoogleFonts.poppins(fontSize: 13),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'distance',
                                        child: Text(
                                          'Distance',
                                          style: GoogleFonts.poppins(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: AppTheme.spaceMD),
                        
                        // Distance filter
                        Text(
                          'Maximum distance: ${maxDistance.toStringAsFixed(1)} km',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppTheme.primary,
                            inactiveTrackColor: AppTheme.primary.withValues(alpha: 0.3),
                            thumbColor: AppTheme.primary,
                            overlayColor: AppTheme.primary.withValues(alpha: 0.2),
                          ),
                          child: Slider(
                            value: maxDistance,
                            min: 0.5,
                            max: 10.0,
                            divisions: 19,
                            onChanged: (value) {
                              setState(() {
                                maxDistance = value;
                              });
                            },
                            onChangeEnd: (value) {
                              _applyFilters();
                            },
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spaceMD),
                        
                        // Status filters
                        Row(
                          children: [
                            Expanded(
                              child: _buildFilterChip(
                                'Open to Play',
                                filterOpenToPlay,
                                () {
                                  setState(() {
                                    filterOpenToPlay = !filterOpenToPlay;
                                  });
                                  _applyFilters();
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFilterChip(
                                'Online',
                                filterOnline,
                                () {
                                  setState(() {
                                    filterOnline = !filterOnline;
                                  });
                                  _applyFilters();
                                },
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: AppTheme.spaceSM),
                        
                        // Location filter button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              //   Implement location filter
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Location filter coming soon',
                                    style: GoogleFonts.poppins(),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.location_on, color: AppTheme.primary),
                            label: Text(
                              'Filter by Location',
                              style: GoogleFonts.poppins(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.primary),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.backgroundPrimary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.glassBorder,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }



  Widget _buildList() {
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.group_off_rounded, size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 8),
            Text('No players match your filters',
                style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      itemCount: filtered.length,
      itemBuilder: (_, i) => _buildPlayerRow(filtered[i]),
    );
  }

  Widget _buildPlayerRow(Map<String, dynamic> p) {
    final invited = p['invited'] == true;
    final online = p['online'] == true;
    final open = p['openToPlay'] == true;
    final playedWith = p['playedWith'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        gradient: AppTheme.card3DGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowMedium,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
            child: Text(p['avatar'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                )),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(p['name'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          )),
                    ),
                    if (playedWith)
                      _badge('Played', const Color(0xFF10B981)),
                    if (invited) ...[
                      const SizedBox(width: 6),
                      _badge('Invited', const Color(0xFF6366F1)),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // Online/Offline status
                    Icon(online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                        size: 12, color: online ? AppTheme.success : AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(online ? 'Online' : 'Offline',
                          style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textSecondary),
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    // Open to play status
                    Icon(Icons.sports_esports_rounded,
                        size: 12, color: open ? AppTheme.primary : AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(open ? 'Open' : 'Busy',
                          style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textSecondary),
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    // Distance
                    const Icon(Icons.location_on,
                        size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 2),
                    Text('${p['distance'].toStringAsFixed(1)}km',
                        style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          SizedBox(
            height: 36,
            child: ElevatedButton.icon(
              onPressed: invited
                  ? null
                  : () {
                      setState(() {
                        p['invited'] = true;
                        if (!_newlyInvitedPlayers.contains(p['name'])) {
                          _newlyInvitedPlayers.add(p['name']);
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Invitation sent to ${p['name']}', style: GoogleFonts.poppins()),
                          backgroundColor: AppTheme.primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: invited ? AppTheme.textSecondary : AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSM)),
              ),
              icon: Icon(invited ? Icons.check_rounded : Icons.mail_rounded, size: 16),
              label: Text(invited ? 'Invited' : 'Invite', style: GoogleFonts.poppins(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusXS),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

