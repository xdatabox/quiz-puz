import 'package:flutter/material.dart';
import 'design_system.dart';

class ResultHistoryScreen extends StatefulWidget {
  const ResultHistoryScreen({super.key});

  @override
  State<ResultHistoryScreen> createState() => _ResultHistoryScreenState();
}

class _ResultHistoryScreenState extends State<ResultHistoryScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Helper widget that draws a single rounded box with shadow (no nested decorated child).
  /// If [onTap] is provided it wraps the box with an InkWell for ripple.
  Widget _singleBox({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    BorderRadius? borderRadius,
    Color? color,
    List<BoxShadow>? boxShadow,
    VoidCallback? onTap,
  }) {
    final BorderRadius br = borderRadius ?? BorderRadius.circular(12);
    final box = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: br,
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.06),
                offset: const Offset(0, 8),
                blurRadius: 20,
              ),
            ],
      ),
      child: child,
    );

    if (onTap == null) return box;

    return ClipRRect(
      borderRadius: br,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: br,
          onTap: onTap,
          child: box,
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
                  _buildModernHeader(),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      itemCount: 8, // Total: 3 date headers + 5 result cards (Today:2, Yesterday:2, 2 days ago:1)
                      itemBuilder: (context, index) => _buildModernResultCard(index),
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

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      child: Row(
        children: [
          // Back button as a single decorated tappable box (no inner pill)
          _singleBox(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(AppTheme.spaceXS),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.06),
                offset: const Offset(0, 6),
                blurRadius: 12,
              ),
            ],
            onTap: () => Navigator.pop(context),
            child: const Center(
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Results History',
            style: AppTheme.headlineLarge.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48, height: 48),
        ],
      ),
    );
  }

  Widget _buildModernResultCard(int index) {
    // Group results by date with clear structure
    final groupedResults = [
      {
        'date': 'Today',
        'results': [
          {
            'title': 'Tech Quiz',
            'points': '24',
            'rank': '16',
            'time': '06:25',
            'icon': Icons.computer_rounded,
            'color': AppTheme.primary
          },
          {
            'title': 'Geography Challenge', 
            'points': '19',
            'rank': '12',
            'time': '08:45',
            'icon': Icons.public_rounded,
            'color': AppTheme.success
          },
        ]
      },
      {
        'date': 'Yesterday',
        'results': [
          {
            'title': 'History Challenge',
            'points': '18',
            'rank': '22',
            'time': '14:30',
            'icon': Icons.history_edu_rounded,
            'color': AppTheme.primaryLight
          },
          {
            'title': 'Science Quiz',
            'points': '31',
            'rank': '8', 
            'time': '10:15',
            'icon': Icons.science_rounded,
            'color': AppTheme.primarySoft
          },
        ]
      },
      {
        'date': '2 days ago',
        'results': [
          {
            'title': 'Math Challenge',
            'points': '27',
            'rank': '5',
            'time': '16:20',
            'icon': Icons.calculate_rounded,
            'color': AppTheme.warning
          },
        ]
      },
    ];

    // Calculate which group and result this index represents
    int currentIndex = 0;
    for (var group in groupedResults) {
      final results = group['results'] as List;
      if (index == currentIndex) {
        // This is a date header
        return _buildDateHeader(group['date'] as String);
      }
      currentIndex++;
      
      if (index < currentIndex + results.length) {
        // This is a result card
        final resultIndex = index - currentIndex;
        return _buildResultCard(results[resultIndex] as Map<String, dynamic>);
      }
      currentIndex += results.length;
    }

    return const SizedBox.shrink();
  }

  Widget _buildDateHeader(String date) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spaceMD, bottom: AppTheme.spaceSM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSM,
              vertical: AppTheme.spaceXS,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary.withValues(alpha: 0.1), AppTheme.primaryLight.withValues(alpha: 0.1)],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusXS),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: AppTheme.spaceXS),
                Text(
                  date,
                  style: AppTheme.labelLarge.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Replaced MagicCard with _singleBox — single rounded box + shadow
          _singleBox(
            padding: const EdgeInsets.all(AppTheme.spaceXS),
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.04),
                offset: const Offset(0, 6),
                blurRadius: 18,
              ),
            ],
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSM),
                  decoration: BoxDecoration(
                    color: (result['color'] as Color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    border: Border.all(
                      color: (result['color'] as Color).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    result['icon'] as IconData,
                    color: result['color'] as Color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result['title'] as String,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '${result['points']} points earned',
                            style: AppTheme.labelMedium.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM),
                          const Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppTheme.textTertiary,
                          ),
                          const SizedBox(width: AppTheme.spaceXS),
                          Text(
                            result['time'] as String,
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.textTertiary,
                            ),
                          ),
                        ],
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
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    'Rank ${result['rank']}',
                    style: AppTheme.labelMedium.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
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
}
