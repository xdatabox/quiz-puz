// Core Flutter framework and Material Design components
import 'package:flutter/material.dart';
// Google Fonts for custom typography
import 'package:google_fonts/google_fonts.dart';
// Custom navigation components
import 'common_bottom_nav.dart';
import 'side_navigation_drawer.dart';
// App-wide design system and theming
import 'design_system.dart';
// Screen imports for navigation
import 'notifications_screen.dart';
import 'all_games_screen.dart';
import 'game_summary_screen.dart';
// UI effects and async operations
import 'dart:ui';
import 'dart:async';

/// Home screen widget that serves as the main landing page of the app
/// Displays user statistics, game carousels, and navigation options
/// Features animated UI elements and auto-sliding promotional carousels
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Private state class for HomeScreen with animation capabilities
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Animation controllers for smooth UI transitions
  late AnimationController _animationController;        // Main screen entrance animation
  late AnimationController _cardAnimationController;    // Card-specific animations
  late Animation<double> _fadeAnimation;                // Fade-in effect for content
  
  // Scaffold key for drawer control
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Carousel-related controllers and state
  final PageController _carouselController = PageController();  // Controls page scrolling
  Timer? _carouselTimer;                                        // Timer for auto-scrolling
  int _currentCarouselIndex = 0;                               // Current carousel page index
  
  // Static data for promotional carousel slides
  // Each item contains styling and content information for different quiz themes
  final List<Map<String, dynamic>> _carouselItems = [
    {
      'title': 'Quiz Champions',
      'subtitle': 'Test your knowledge',
      'color': const LinearGradient(
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'pattern': 'quiz_pattern_1',
    },
    {
      'title': 'Brain Teasers',
      'subtitle': 'Challenge your mind',
      'color': const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF21CBF3)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'pattern': 'quiz_pattern_2',
    },
    {
      'title': 'Trivia Master',
      'subtitle': 'Become the champion',
      'color': const LinearGradient(
        colors: [Color(0xFFFF6B6B), Color(0xFFFFE66D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'pattern': 'quiz_pattern_3',
    },
    {
      'title': 'Smart Quiz',
      'subtitle': 'Learn while playing',
      'color': const LinearGradient(
        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'pattern': 'quiz_pattern_4',
    },
  ];

  /// Initialize screen state, animations, and auto-carousel functionality
  @override
  void initState() {
    super.initState();
    // Initialize main animation controller for screen entrance
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Initialize secondary animation controller for card animations
    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Setup fade-in animation from transparent to fully visible
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Begin entrance animations
    _animationController.forward();
    // Start the auto-sliding carousel
    _startCarouselAutoSlide();
  }

  /// Starts the automatic carousel sliding functionality
  /// Cycles through carousel items every 4 seconds with smooth animation
  void _startCarouselAutoSlide() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      // Increment index or loop back to start
      if (_currentCarouselIndex < _carouselItems.length - 1) {
        _currentCarouselIndex++;
      } else {
        _currentCarouselIndex = 0; // Loop back to first slide
      }
      
      // Only animate if PageController is attached to a widget
      if (_carouselController.hasClients) {
        _carouselController.animateToPage(
          _currentCarouselIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  /// Cleanup method to prevent memory leaks and dispose of resources
  @override
  void dispose() {
    // Dispose animation controllers to free up resources
    _animationController.dispose();
    _cardAnimationController.dispose();
    
    // Cancel auto-scroll timer to prevent callbacks after disposal
    _carouselTimer?.cancel();
    
    // Dispose carousel controller
    _carouselController.dispose();
    
    super.dispose();
  }

  /// Builds the main UI structure of the home screen
  /// Creates a scaffold with gradient background, header, carousel, and content sections
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent, // To prevent any unwanted background color
      drawer: const SideNavigationDrawer(),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: SafeArea(
            bottom: false, // We have a custom bottom space
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ResponsiveBuilder(
                builder: (context, isMobile, isTablet, isDesktop) {
                  if (isTablet && ResponsiveLayout.isLandscape(context)) {
                    return _buildTabletLandscapeLayout();
                  } else {
                    return _buildMobileLayout();
                  }
                },
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CommonBottomNav(selectedIndex: 0),
    );
  }

  /// Builds the mobile/portrait layout (original design)
  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildAutoSlidingCarousel(),
                const SizedBox(height: 16),
                _buildHomeStatsRow(),
                const SizedBox(height: 24),
                _buildGameSection('Unfinished Games', _getUnfinishedGames()),
                const SizedBox(height: 24),
                _buildGameSection('Game Invitations', _getInvitedGames()),
                const SizedBox(height: 120), // Space for bottom nav
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds optimized layout for tablet landscape mode
  Widget _buildTabletLandscapeLayout() {
    return AdaptiveContainer(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: ResponsiveLayout.getVerticalSpacing(context)),
                  // Two-column layout: Carousel + Stats
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left column: Carousel (60% width)
                      Expanded(
                        flex: 3,
                        child: _buildTabletCarousel(),
                      ),
                      SizedBox(width: ResponsiveLayout.getGridSpacing(context)),
                      // Right column: Stats (40% width)  
                      Expanded(
                        flex: 2,
                        child: _buildTabletStatsColumn(),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveLayout.getVerticalSpacing(context) * 1.5),
                  // Game sections in grid format
                  _buildTabletGameSections(),
                  const SizedBox(height: 120), // Space for bottom nav
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds optimized carousel for tablet with larger dimensions
  Widget _buildTabletCarousel() {
    return SizedBox(
      height: 240, // Taller for tablets
      child: PageView.builder(
        controller: _carouselController,
        onPageChanged: (index) {
          setState(() {
            _currentCarouselIndex = index;
          });
        },
        itemCount: _carouselItems.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: _carouselItems[index]['color'],
              borderRadius: BorderRadius.circular(AppTheme.radius2XL),
              boxShadow: AppTheme.shadowLarge,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radius2XL),
              child: Stack(
                children: [
                  Positioned.fill(child: _buildQuizPattern()),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(AppTheme.spaceXL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _carouselItems[index]['title'],
                            style: GoogleFonts.poppins(
                              fontSize: 32, // Larger font for tablets
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMD),
                          Text(
                            _carouselItems[index]['subtitle'],
                            style: GoogleFonts.poppins(
                              fontSize: 16, // Larger subtitle
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceLG),
                          // Add action button for tablets
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: _carouselItems[index]['color'].colors[0],
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceLG,
                                vertical: AppTheme.spaceMD,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                              ),
                            ),
                            child: Text(
                              'Start Quiz',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds vertical stats column optimized for tablet
  Widget _buildTabletStatsColumn() {
    return Column(
      children: [
        _buildTabletStatCard(
          icon: Icons.emoji_events_rounded,
          iconBg: const Color(0xFFFF9800),
          title: '1,247',
          subtitle: 'Points Earned',
        ),
        SizedBox(height: ResponsiveLayout.getGridSpacing(context)),
        _buildTabletStatCard(
          icon: Icons.assignment_turned_in_rounded,
          iconBg: const Color(0xFF6C63FF),
          title: '84',
          subtitle: 'Quizzes Taken',
        ),
        SizedBox(height: ResponsiveLayout.getGridSpacing(context)),
        _buildTabletStatCard(
          icon: Icons.insights_rounded,
          iconBg: const Color(0xFF00E676),
          title: '92%',
          subtitle: 'Success Rate',
        ),
      ],
    );
  }

  /// Builds enhanced stat card for tablet layout
  Widget _buildTabletStatCard({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radius2XL),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 140, // Taller for tablets
          decoration: BoxDecoration(
            color: AppTheme.glassWhite,
            borderRadius: BorderRadius.circular(AppTheme.radius2XL),
            border: Border.all(color: AppTheme.glassBorder),
            boxShadow: AppTheme.shadowMedium,
          ),
          padding: const EdgeInsets.all(AppTheme.spaceLG),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  boxShadow: [
                    BoxShadow(
                      color: iconBg.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 24, // Larger for tablets
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds game sections in grid format for tablets
  Widget _buildTabletGameSections() {
    final unfinishedGames = _getUnfinishedGames();
    final invitedGames = _getInvitedGames();
    
    return Column(
      children: [
        _buildTabletGameSection('Unfinished Games', unfinishedGames),
        SizedBox(height: ResponsiveLayout.getVerticalSpacing(context)),
        _buildTabletGameSection('Game Invitations', invitedGames),
      ],
    );
  }

  /// Builds individual game section with grid layout for tablets
  Widget _buildTabletGameSection(String title, List<Map<String, dynamic>> games) {
    return Column(
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 22, // Larger for tablets
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => _navigateToAllGames(title),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceLG,
                  vertical: AppTheme.spaceSM,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveLayout.getVerticalSpacing(context)),
        // Grid layout for game cards
        ResponsiveGrid(
          spacing: ResponsiveLayout.getGridSpacing(context),
          forceColumns: 3, // Force 3 columns for tablets
          children: games.map((game) => _buildTabletGameCard(game)).toList(),
        ),
      ],
    );
  }

  /// Builds enhanced game card for tablet layout
  Widget _buildTabletGameCard(Map<String, dynamic> game) {
    return GestureDetector(
      onTap: () {
        // Navigate to game summary screen for unfinished and invited games
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameSummaryScreen(
              game: _createGameSummaryData(game),
            ),
          ),
        );
      },
      child: Container(
        height: 220, // Taller for tablets
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: game['gradient'],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radius2XL),
          boxShadow: [
            BoxShadow(
              color: game['gradient'][0].withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radius2XL),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.2),
                    Colors.white.withValues(alpha: 0.1),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(AppTheme.spaceLG),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          game['title'],
                          style: GoogleFonts.poppins(
                            fontSize: 18, // Larger for tablets
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceSM),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          boxShadow: AppTheme.shadowSmall,
                        ),
                        child: Icon(
                          game['icon'],
                          color: game['gradient'][0],
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveLayout.getVerticalSpacing(context)),
                  ...game['details'].map<Widget>((detail) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceSM),
                        Flexible(
                          child: Text(
                            detail,
                            style: GoogleFonts.poppins(
                              fontSize: 14, // Larger for tablets
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceMD,
                          vertical: AppTheme.spaceXS,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        ),
                        child: Text(
                          '${game['players']} players',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceLG,
                          vertical: AppTheme.spaceSM,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          game['time'],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the header section with menu button, title, and notification bell
  /// Contains navigation controls and screen identification
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Text(
            'Home',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.notifications_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the auto-sliding promotional carousel
  /// Features different quiz themes with custom gradients and patterns
  Widget _buildAutoSlidingCarousel() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: PageView.builder(
        controller: _carouselController,
        onPageChanged: (index) {
          setState(() {
            _currentCarouselIndex = index;
          });
        },
        itemCount: _carouselItems.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              gradient: _carouselItems[index]['color'],
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  // Pattern overlay
                  Positioned.fill(
                    child: _buildQuizPattern(),
                  ),
                  // Content
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _carouselItems[index]['title'],
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _carouselItems[index]['subtitle'],
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds decorative background pattern for carousel cards
  /// Creates subtle visual elements like question marks and symbols
  Widget _buildQuizPattern() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: CustomPaint(
        painter: QuizPatternPainter(),
        child: Container(),
      ),
    );
  }

  /// Builds the statistics row showing user achievements
  /// Displays points earned, quizzes taken, and success rate in cards
  Widget _buildHomeStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.emoji_events_rounded,
              iconBg: const Color(0xFFFF9800),
              title: '1,247',
              subtitle: 'Points Earned',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.assignment_turned_in_rounded,
              iconBg: const Color(0xFF6C63FF),
              title: '84',
              subtitle: 'Quizzes Taken',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.insights_rounded,
              iconBg: const Color(0xFF00E676),
              title: '92%',
              subtitle: 'Success Rate',
            ),
          ),
        ],
      ),
    );
  }

  /// Builds individual statistic cards with glassmorphism effect
  /// @param icon - The icon to display in the card
  /// @param iconBg - Background color for the icon container
  /// @param title - Main statistic value (e.g., "1,247")
  /// @param subtitle - Description of the statistic (e.g., "Points Earned")
  Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 120, // Fixed height
          decoration: BoxDecoration(
            color: AppTheme.glassWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.glassBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Icon section
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: iconBg.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              // Text section with intrinsic dimensions
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a game section with horizontal scrolling list
  /// @param title - Section title (e.g., "Unfinished Games", "Game Invitations")
  /// @param games - List of game data to display in cards
  Widget _buildGameSection(String title, List<Map<String, dynamic>> games) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => _navigateToAllGames(title),
                child: Row(
                  children: [
                    Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: games.length,
            itemBuilder: (context, index) {
              return _buildGameCard(games[index]);
            },
          ),
        ),
      ],
    );
  }

  /// Builds individual game cards with gradient backgrounds and game information
  /// @param game - Map containing game data (title, details, time, gradient, etc.)
  Widget _buildGameCard(Map<String, dynamic> game) {
    return GestureDetector(
      onTap: () {
        // Navigate to game summary screen for unfinished and invited games
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameSummaryScreen(
              game: _createGameSummaryData(game),
            ),
          ),
        );
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: game['gradient'],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: game['gradient'][0].withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.2),
                  Colors.white.withValues(alpha: 0.1),
                ],
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      game['title'],
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        game['icon'],
                        color: game['gradient'][0],
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...game['details'].map<Widget>((detail) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          detail,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                )).toList(),
                const Spacer(),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${game['players']}p',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: Colors.white.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (game.containsKey('gameStatus'))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                        decoration: BoxDecoration(
                          color: _getStatusColorForBadge(game['gameStatus']),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          game['gameStatus'],
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        game['time'],
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  /// Returns mock data for unfinished games section
  /// In a real app, this would fetch data from an API or database
  List<Map<String, dynamic>> _getUnfinishedGames() {
    return [
      {
        'title': 'Quiz Master',
        'details': ['Alltag/Haushalt', 'Scherz'],
        'time': '08:10',
        'gradient': [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
        'icon': Icons.quiz_rounded,
        'players': '2',
        'status': 'unfinished',
        'gameStatus': 'Open', // Open/Finished/Timed Out
      },
      {
        'title': 'Brain Storm',
        'details': ['History', 'Science'],
        'time': '12:30',
        'gradient': [const Color(0xFFEC4899), const Color(0xFFF97316)],
        'icon': Icons.psychology_rounded,
        'players': '2',
        'status': 'unfinished',
        'gameStatus': 'Finished',
      },
      {
        'title': 'Quick Fire',
        'details': ['Sports', 'Movies'],
        'time': '15:45',
        'gradient': [const Color(0xFF10B981), const Color(0xFF059669)],
        'icon': Icons.flash_on_rounded,
        'players': '2',
        'status': 'unfinished',
        'gameStatus': 'Timed Out',
      },
    ];
  }

  /// Returns the appropriate color for a status badge
  Color _getStatusColorForBadge(String status) {
    switch (status.toLowerCase()) {
      // Game invitation statuses
      case 'waiting':
        return const Color(0xFFF59E0B); // Orange/amber
      case 'accepted':
        return const Color(0xFF10B981); // Green
      case 'refused':
        return const Color(0xFFEF4444); // Red
      // Unfinished game statuses
      case 'open':
        return const Color(0xFF3B82F6); // Blue
      case 'finished':
        return const Color(0xFF10B981); // Green
      case 'timed out':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  /// Returns mock data for game invitations section
  /// In a real app, this would fetch data from an API or database
  List<Map<String, dynamic>> _getInvitedGames() {
    return [
      {
        'title': 'Challenge',
        'details': ['Alltag/Haushalt', 'Scherz'],
        'time': '09:10',
        'gradient': [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
        'icon': Icons.emoji_events_rounded,
        'players': '2',
        'status': 'invited',
        'gameStatus': 'Waiting', // Waiting/Accepted/Refused
      },
      {
        'title': 'Trivia Fun',
        'details': ['Geography', 'Culture'],
        'time': '14:20',
        'gradient': [const Color(0xFFF59E0B), const Color(0xFFD97706)],
        'icon': Icons.explore_rounded,
        'players': '2',
        'status': 'invited',
        'gameStatus': 'Accepted',
      },
      {
        'title': 'Smart Quiz',
        'details': ['Technology', 'Innovation'],
        'time': '16:00',
        'gradient': [const Color(0xFF8B5A3C), const Color(0xFF92400E)],
        'icon': Icons.lightbulb_rounded,
        'players': '2',
        'status': 'invited',
        'gameStatus': 'Refused',
      },
    ];
  }

  /// Creates detailed game data for the GameSummaryScreen
  /// Transforms basic game card data into comprehensive summary data
  Map<String, dynamic> _createGameSummaryData(Map<String, dynamic> game) {
    final isUnfinished = game['status'] == 'unfinished';
    
    return {
      'title': game['title'],
      'status': game['status'],
      'gameStatus': game.containsKey('gameStatus') ? game['gameStatus'] : null,
      'type': isUnfinished ? 'Multiplayer Resume' : 'Multiplayer',
      'questionCount': 20,
      'difficulty': 'Medium',
      'category': game['details']?.isNotEmpty == true ? game['details'][0] : 'General',
      'timeLimit': 30,
      'players': isUnfinished 
        ? ['You', 'Sarah Wilson']
        : ['You', 'Emma Davis'],
      'maxPlayers': 2,
      'playersDetail': isUnfinished 
        ? [
            {
              'name': 'You',
              'invitationConfirmed': true,
              'confirmationTime': DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
              'isOnline': true,
              'isReady': true,
            },
            {
              'name': 'Sarah Wilson',
              'invitationConfirmed': true,
              'confirmationTime': DateTime.now().subtract(const Duration(days: 2, hours: 1)).millisecondsSinceEpoch,
              'isOnline': true,
              'isReady': false,
            },
          ]
        : [
            {
              'name': 'You',
              'invitationConfirmed': true,
              'confirmationTime': DateTime.now().subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
              'isOnline': true,
              'isReady': true,
            },
            {
              'name': 'Emma Davis',
              'invitationConfirmed': false,
              'confirmationTime': null,
              'isOnline': true,
              'isReady': false,
            },
          ],
    };
  }

  /// Navigates to the all games screen based on the section title
  void _navigateToAllGames(String sectionTitle) {
    List<Map<String, dynamic>> games;
    String screenTitle;
    
    if (sectionTitle == 'Unfinished Games') {
      games = _getUnfinishedGames();
      screenTitle = 'All Unfinished Games';
    } else if (sectionTitle == 'Game Invitations') {
      games = _getInvitedGames();
      screenTitle = 'All Invitations';
    } else {
      games = [];
      screenTitle = 'All Games';
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AllGamesScreen(
          title: screenTitle,
          games: games,
          sectionType: sectionTitle,
        ),
      ),
    );
  }
}

/// Custom painter class for creating decorative quiz-themed background patterns
/// Draws question marks, plus signs, and circles scattered across the canvas
class QuizPatternPainter extends CustomPainter {
  /// Paint method that creates the decorative pattern on the canvas
  /// Draws scattered quiz-themed symbols across the given size area
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Pseudo-random positions for consistent pattern placement
    final random = [0.2, 0.5, 0.8, 0.3, 0.7, 0.1, 0.9, 0.4, 0.6];
    
    // Loop through positions and draw different shapes
    for (int i = 0; i < random.length; i++) {
      final x = size.width * random[i];
      final y = size.height * random[(i * 2) % random.length];
      
      if (i % 3 == 0) {
        // Draw question marks for quiz theme
        _drawQuestionMark(canvas, paint, Offset(x, y));
      } else if (i % 3 == 1) {
        // Draw plus signs for mathematical elements
        _drawPlus(canvas, paint, Offset(x, y));
      } else {
        // Draw simple circles for variety
        canvas.drawCircle(Offset(x, y), 8, paint);
      }
    }
  }

  /// Draws a question mark symbol at the specified center position
  void _drawQuestionMark(Canvas canvas, Paint paint, Offset center) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: paint.color,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
  }

  /// Draws a plus sign symbol at the specified center position
  void _drawPlus(Canvas canvas, Paint paint, Offset center) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: '+',
        style: TextStyle(
          color: paint.color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
  }

  /// Returns false since the pattern is static and doesn't need repainting
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}