import 'package:flutter/material.dart';
import 'design_system.dart';
import 'story_players_ready_screen.dart';

class StorySelectionScreen extends StatefulWidget {
  final List<String> players;
  final String category;
  final bool isUnlimitedDiscussion;
  final int discussionTime;

  const StorySelectionScreen({
    super.key,
    required this.players,
    required this.category,
    this.isUnlimitedDiscussion = true,
    this.discussionTime = 0,
  });

  @override
  State<StorySelectionScreen> createState() => _StorySelectionScreenState();
}

class _StorySelectionScreenState extends State<StorySelectionScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int selectedStoryIndex = -1;
  int questionCount = 10;

  final List<Map<String, dynamic>> stories = [
    {
      'title': 'The Mysterious Café',
      'description': 'A strange incident at the local coffee shop that nobody can explain.',
      'difficulty': 'Easy',
      'duration': '10-15 min',
      'icon': Icons.local_cafe_rounded,
      'color': const Color(0xFF8B5CF6),
      'solution': 'Sarah was at the café when she noticed her laptop bag was taken by mistake. The person who took it was in a hurry and grabbed the wrong black bag from under the table. She found her bag at the lost and found after asking the staff to check their storage.',
    },
    {
      'title': 'The Missing Keys',
      'description': 'Someone locked themselves out, but the keys are nowhere to be found.',
      'difficulty': 'Medium',
      'duration': '15-20 min',
      'icon': Icons.vpn_key_rounded,
      'color': const Color(0xFF06B6D4),
      'solution': 'John lost his keys while jogging in the park. A dog found them and buried them under a tree near the playground. The dog owner discovered this the next day and posted about it on the neighborhood app.',
    },
    {
      'title': 'The Elevator Encounter',
      'description': 'A chance meeting in an elevator leads to unexpected events.',
      'difficulty': 'Hard',
      'duration': '20-25 min',
      'icon': Icons.elevator_rounded,
      'color': const Color(0xFFEF4444),
      'solution': 'Maria met her future business partner in a stuck elevator. They were trapped for 2 hours and discovered they both had complementary skills for the same business idea. Six months later, they launched their startup together.',
    },
    {
      'title': 'The Package Mix-up',
      'description': 'The wrong package was delivered, but what happens next is surprising.',
      'difficulty': 'Easy',
      'duration': '10-15 min',
      'icon': Icons.local_shipping_rounded,
      'color': const Color(0xFF10B981),
      'solution': 'Emma received someone else\'s wedding dress by mistake. When she went to return it, she discovered the bride lived next door and they became best friends. Emma ended up being the maid of honor at the wedding.',
    },
    {
      'title': 'The Power Outage',
      'description': 'When the lights went out, something unusual happened in the darkness.',
      'difficulty': 'Medium',
      'duration': '15-20 min',
      'icon': Icons.flash_off_rounded,
      'color': const Color(0xFFF59E0B),
      'solution': 'During the blackout, Tom discovered his neighbor Mrs. Chen was afraid and alone. He brought her candles and they spent the evening sharing stories. This started a beautiful friendship where they now have dinner together weekly.',
    },
    {
      'title': 'The Phone Call',
      'description': 'A wrong number call leads to an interesting conversation and outcome.',
      'difficulty': 'Hard',
      'duration': '20-25 min',
      'icon': Icons.phone_rounded,
      'color': const Color(0xFF8B5CF6),
      'solution': 'Lisa accidentally called a wrong number while trying to reach a pizza place. The person who answered was a lonely elderly man named Frank. They talked for hours and Lisa now calls him every week, bringing joy to both their lives.',
    },
  ];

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
                      child: AdaptiveContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoCard(),
                           
                            const SizedBox(height: AppTheme.spaceMD),
                            _buildStoriesGrid(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (selectedStoryIndex >= 0) _buildContinueButton(),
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
            'Choose Your Story',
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

  Widget _buildInfoCard() {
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
                // Display players count + 1 to include the owner by default
                'Players: ${widget.players.length + 1}',
                style: AppTheme.headlineSmall.copyWith(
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
                  widget.category,
                  style: AppTheme.labelMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Select a story scenario for your game. The game leader will read the story and guide the other players through the decision-making process.',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoriesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Stories',
          style: AppTheme.headlineMedium.copyWith(
            color: AppTheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: ResponsiveLayout.adaptiveGridDelegate(
            context,
            mobileMaxExtent: 520,
            tabletMaxExtent: 480,
            desktopMaxExtent: 520,
            mainAxisSpacing: AppTheme.spaceMD,
            crossAxisSpacing: AppTheme.spaceMD,
            childAspectRatio: 2.5,
          ),
          itemCount: stories.length,
          itemBuilder: (context, index) => _buildStoryCard(index),
        ),
      ],
    );
  }

  Widget _buildStoryCard(int index) {
    final story = stories[index];
    final isSelected = selectedStoryIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedStoryIndex = index;
        });
      },
      onLongPress: () {
        _showStoryDetailsDialog(story);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(
                  colors: [
                    (story['color'] as Color).withValues(alpha: 0.1),
                    Colors.white,
                  ],
                )
              : AppTheme.card3DGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected 
                ? story['color'] as Color
                : AppTheme.glassBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppTheme.shadowGlow : AppTheme.shadowMedium,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: (story['color'] as Color).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                boxShadow: AppTheme.shadowSmall,
              ),
              child: Icon(
                story['icon'] as IconData,
                color: story['color'] as Color,
                size: 28,
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story['title'] as String,
                    style: AppTheme.titleLarge.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    story['description'] as String,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Row(
                    children: [
                      _buildBadge(story['difficulty'] as String, AppTheme.primary),
                      const SizedBox(width: AppTheme.spaceXS),
                      _buildBadge(story['duration'] as String, AppTheme.success),
                      const SizedBox(width: AppTheme.spaceXS),
                      // Long press hint
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app,
                              size: 10,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Hold',
                              style: AppTheme.labelSmall.copyWith(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: story['color'] as Color,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  boxShadow: AppTheme.shadowSmall,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceXS,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusXS),
      ),
      child: Text(
        text,
        style: AppTheme.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: 10,
        ),
      ),
    );
  }

  void _showStoryDetailsDialog(Map<String, dynamic> story) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            decoration: BoxDecoration(
              gradient: AppTheme.card3DGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: AppTheme.glassBorder),
              boxShadow: AppTheme.shadowLarge,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        (story['color'] as Color).withValues(alpha: 0.2),
                        (story['color'] as Color).withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.radiusXL),
                      topRight: Radius.circular(AppTheme.radiusXL),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              story['color'] as Color,
                              (story['color'] as Color).withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          boxShadow: AppTheme.shadowMedium,
                        ),
                        child: Icon(
                          story['icon'] as IconData,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              story['title'] as String,
                              style: AppTheme.headlineSmall.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXS),
                            Row(
                              children: [
                                _buildBadge(story['difficulty'] as String, AppTheme.primary),
                                const SizedBox(width: AppTheme.spaceXS),
                                _buildBadge(story['duration'] as String, AppTheme.success),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
                
                // Content
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description Section
                      Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            color: story['color'] as Color,
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Text(
                            'Story Situation',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Text(
                          story['description'] as String,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spaceLG),
                      
                      // Solution Section
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: story['color'] as Color,
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Text(
                            'Complete Story',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              (story['color'] as Color).withValues(alpha: 0.1),
                              (story['color'] as Color).withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          border: Border.all(
                            color: (story['color'] as Color).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          story['solution'] as String,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textPrimary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spaceMD),
                      
                      // Info Tip
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceSM),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          border: Border.all(
                            color: AppTheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppTheme.primary,
                              size: 16,
                            ),
                            const SizedBox(width: AppTheme.spaceXS),
                            Expanded(
                              child: Text(
                                'Long press any story card to view its complete details',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.primary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Action Button
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          selectedStoryIndex = stories.indexOf(story);
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: story['color'] as Color,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        'Select This Story',
                        style: AppTheme.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        boxShadow: AppTheme.shadowFloating,
      ),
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
            onTap: () {
              final selectedStory = stories[selectedStoryIndex];
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StoryPlayersReadyScreen(
                    selectedStory: selectedStory['title'],
                    players: widget.players,
                    category: widget.category,
                    storySolution: selectedStory['solution'],
                    questionCount: questionCount,
                    storyData: selectedStory,
                    isUnlimitedDiscussion: widget.isUnlimitedDiscussion,
                    discussionTime: widget.discussionTime,
                  ),
                ),
              );
            },
            child: Center(
              child: Text(
                'Continue with Selected Story',
                style: AppTheme.titleMedium.copyWith(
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
}
