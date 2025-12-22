import 'package:flutter/material.dart';
import 'design_system.dart';
import 'story_start_screen.dart';

class StoryLeaderInstructionScreen extends StatefulWidget {
  final Map<String, dynamic> story;
  final List<String> players;
  final String category;

  const StoryLeaderInstructionScreen({
    super.key,
    required this.story,
    required this.players,
    required this.category,
  });

  @override
  State<StoryLeaderInstructionScreen> createState() => _StoryLeaderInstructionScreenState();
}

class _StoryLeaderInstructionScreenState extends State<StoryLeaderInstructionScreen> with TickerProviderStateMixin {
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

  Widget _buildFormattedInstructions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection('Setup', _getSetupText()),
        const SizedBox(height: AppTheme.spaceMD),
        _buildSection('Story', _getStoryText()),
        const SizedBox(height: AppTheme.spaceMD),
        _buildSection('Your Role as Leader', _getRoleSteps()),
        const SizedBox(height: AppTheme.spaceMD),
        _buildSection('Tips', _getTips()),
      ],
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXS),
        content,
      ],
    );
  }

  Widget _getSetupText() {
    return Text(
      'You are the game leader for "${widget.story['title']}."',
      style: AppTheme.bodyMedium.copyWith(
        color: AppTheme.textPrimary,
        height: 1.4,
      ),
    );
  }

  Widget _getStoryText() {
    String storyText = '';
    switch (widget.story['title']) {
      case 'The Mysterious Café':
        storyText = 'Sarah entered the local coffee shop at exactly 2:47 PM, ordered her usual latte, and sat at her favorite corner table. When she got up to leave 20 minutes later, something unusual happened that caught everyone\'s attention.';
        break;
      case 'The Missing Keys':
        storyText = 'Tom locked himself out of his apartment and couldn\'t find his keys anywhere. After searching for 30 minutes, he discovered something that made him laugh out loud.';
        break;
      case 'The Elevator Encounter':
        storyText = 'Emma stepped into an elevator at the office building, and a stranger got on at the next floor. By the time they reached the ground floor, something unexpected had occurred.';
        break;
      default:
        storyText = widget.story['description'];
    }
    
    return Text(
      storyText,
      style: AppTheme.bodyMedium.copyWith(
        color: AppTheme.textPrimary,
        height: 1.4,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _getRoleSteps() {
    List<String> steps = [];
    String solution = '';
    
    switch (widget.story['title']) {
      case 'The Mysterious Café':
        solution = 'Sarah accidentally left with someone else\'s identical laptop bag, causing a brief but amusing mix-up when the other customer realized their presentations were swapped';
        break;
      case 'The Missing Keys':
        solution = 'Tom\'s keys were in his hand the entire time - he was holding them while checking his empty pockets and bag';
        break;
      case 'The Elevator Encounter':
        solution = 'Emma and the stranger discovered they were both going to the same job interview, and they decided to practice their presentations together';
        break;
      default:
        solution = 'Guide them to discover the unexpected outcome';
    }
    
    steps = [
      'Present the scenario to all players',
      'Ask each player to guess what happened',
      'Listen to their Y/N questions and provide hints',
      'Guide them toward the solution: $solution',
      'Keep track of who guesses closest to the actual events',
    ];

    return Column(
      children: steps.asMap().entries.map((entry) {
        int index = entry.key;
        String step = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Expanded(
                child: Text(
                  step,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _getTips() {
    List<String> tips = [];
    
    switch (widget.story['title']) {
      case 'The Mysterious Café':
        tips = [
          'Encourage creative thinking',
          'Give helpful hints if players get stuck',
          'Make it fun and engaging for everyone',
        ];
        break;
      case 'The Missing Keys':
        tips = [
          'Build suspense gradually',
          'Let players ask yes/no questions',
          'Reveal the twist at the right moment',
        ];
        break;
      case 'The Elevator Encounter':
        tips = [
          'Let the mystery build',
          'Guide players with strategic hints',
          'Make sure everyone participates',
        ];
        break;
      default:
        tips = [
          'Keep the story engaging',
          'Provide hints when needed',
          'Make sure everyone participates',
          'Have fun with the storytelling',
        ];
    }

    return Column(
      children: tips.map((tip) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spaceXS),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: AppTheme.success,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: AppTheme.spaceXS),
              Expanded(
                child: Text(
                  tip,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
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
                          _buildInstructionsCard(),
                          const SizedBox(height: AppTheme.spaceMD),
                          _buildPlayersCard(),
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
                'Game Leader',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Instructions',
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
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
            (widget.story['color'] as Color).withValues(alpha: 0.1),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: widget.story['color'] as Color, width: 2),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: (widget.story['color'] as Color).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowSmall,
            ),
            child: Icon(
              widget.story['icon'] as IconData,
              color: widget.story['color'] as Color,
              size: 28,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.story['title'] as String,
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXS),
                Text(
                  widget.story['description'] as String,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXS),
                Row(
                  children: [
                    _buildBadge(widget.story['difficulty'] as String, AppTheme.primary),
                    const SizedBox(width: AppTheme.spaceXS),
                    _buildBadge(widget.story['duration'] as String, AppTheme.success),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard() {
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
                Icons.assignment_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Text(
                'Leader Instructions',
                style: AppTheme.headlineSmall.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: AppTheme.backgroundSecondary,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: _buildFormattedInstructions(),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersCard() {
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
                'Players (${widget.players.length})',
                style: AppTheme.headlineSmall.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Wrap(
            spacing: AppTheme.spaceXS,
            runSpacing: AppTheme.spaceXS,
            children: widget.players.map((player) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceSM,
                vertical: AppTheme.spaceXS,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: Text(
                player,
                style: AppTheme.labelMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )).toList(),
          ),
        ],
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

  Widget _buildStartButton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        boxShadow: AppTheme.shadowFloating,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            decoration: BoxDecoration(
              color: AppTheme.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.warning,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.spaceXS),
                Expanded(
                  child: Text(
                    'Make sure you understand the story before starting!',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.warning,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.success, Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: AppTheme.shadowGlow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StoryStartScreen(
                        story: widget.story,
                        players: widget.players,
                        category: widget.category,
                      ),
                    ),
                  );
                },
                child: Center(
                  child: Text(
                    'Start Story Game',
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
    );
  }
}