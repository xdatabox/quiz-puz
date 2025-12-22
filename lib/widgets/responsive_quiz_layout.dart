import 'package:flutter/material.dart';
import '../design_system.dart';

/// Responsive wrapper for quiz screens that adapts between portrait and landscape
class ResponsiveQuizLayout extends StatelessWidget {
  final Widget header;
  final Widget questionCard;
  final Widget? playerTabs;
  final Widget answersSection;
  final Widget actionArea;

  const ResponsiveQuizLayout({
    super.key,
    required this.header,
    required this.questionCard,
    this.playerTabs,
    required this.answersSection,
    required this.actionArea,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape = ResponsiveLayout.isLandscape(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    if (isLandscape && isTablet) {
      return _buildLandscapeLayout();
    } else {
      return _buildPortraitLayout();
    }
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: AppTheme.spaceMD),
                questionCard,
                const SizedBox(height: AppTheme.spaceMD),
                if (playerTabs != null) ...[
                  playerTabs!,
                  const SizedBox(height: AppTheme.spaceMD),
                ],
                answersSection,
              ],
            ),
          ),
        ),
        actionArea,
      ],
    );
  }

  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        // Left side: Header and question
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: AppTheme.spaceMD),
                questionCard,
              ],
            ),
          ),
        ),
        // Right side: Player tabs, answers, and actions
        Expanded(
          flex: 1,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (playerTabs != null) ...[
                        playerTabs!,
                        const SizedBox(height: AppTheme.spaceMD),
                      ],
                      answersSection,
                    ],
                  ),
                ),
              ),
              actionArea,
            ],
          ),
        ),
      ],
    );
  }
}
