import 'package:flutter/material.dart';

import 'dart:ui';
import '../design_system.dart';

/// Modern App Bar with Glassmorphism
class MagicAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool centerTitle;
  final Color? backgroundColor;
  final double elevation;
  
  const MagicAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.centerTitle = true,
    this.backgroundColor,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: SafeArea(
        child: Container(
          height: preferredSize.height,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
          child: Row(
            children: [
              if (showBackButton || leading != null)
                leading ?? _buildBackButton(context),
              if (title != null) ...[
                Expanded(
                  child: Text(
                    title!,
                    style: AppTheme.headlineMedium,
                    textAlign: centerTitle ? TextAlign.center : TextAlign.left,
                  ),
                ),
              ] else 
                const Spacer(),
              if (actions != null) ...actions!,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return MagicCard(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(AppTheme.spaceXS),
      onTap: onBackPressed ?? () => Navigator.maybePop(context),
      child: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppTheme.iconPrimary,
        size: 18,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}

/// Modern Bottom Navigation with Magic Effects
class MagicBottomNav extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final List<MagicBottomNavItem> items;
  final bool enableBlur;
  final Color? backgroundColor;
  
  const MagicBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.items,
    this.enableBlur = true,
    this.backgroundColor,
  });

  @override
  State<MagicBottomNav> createState() => _MagicBottomNavState();
}

class _MagicBottomNavState extends State<MagicBottomNav>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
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
    return Container(
      height: 95,
      decoration: const BoxDecoration(
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radius3XL),
          topRight: Radius.circular(AppTheme.radius3XL),
        ),
        child: BackdropFilter(
          filter: widget.enableBlur 
              ? ImageFilter.blur(sigmaX: 8, sigmaY: 8)
              : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  widget.backgroundColor?.withValues(alpha:0.9) ??
                      AppTheme.glassWhiteStrong,
                  widget.backgroundColor?.withValues(alpha:0.95) ??
                      AppTheme.glassWhite,
                ],
              ),
              border: const Border(
                top: BorderSide(
                  color: AppTheme.glassBorder,
                  width: 1.5,
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD,
                  vertical: AppTheme.spaceXS,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    widget.items.length,
                    (index) => _buildNavItem(index),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = widget.items[index];
    final isSelected = widget.selectedIndex == index;
    
    return GestureDetector(
      onTap: () {
        widget.onTap(index);
        _animationController.reset();
        _animationController.forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          boxShadow: isSelected ? AppTheme.shadowMedium : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: isSelected ? _scaleAnimation.value : 1.0,
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: isSelected 
                        ? Colors.white 
                        : AppTheme.iconSecondary,
                    size: 22,
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                item.label,
                style: AppTheme.labelSmall.copyWith(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MagicBottomNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  
  const MagicBottomNavItem({
    required this.label,
    required this.icon,
    IconData? activeIcon,
  }) : activeIcon = activeIcon ?? icon;
}

/// Modern Stats Card with Animations
class MagicStatsCard extends StatefulWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final String? trend;
  final bool showTrend;
  final VoidCallback? onTap;
  
  const MagicStatsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    this.trend,
    this.showTrend = false,
    this.onTap,
  });

  @override
  State<MagicStatsCard> createState() => _MagicStatsCardState();
}

class _MagicStatsCardState extends State<MagicStatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _countAnimation;
  late Animation<double> _iconAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _countAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));
    
    _iconAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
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
    return MagicCard(
      onTap: widget.onTap,
      enableGlow: true,
      glowColor: widget.color,
      customShadows: [
        BoxShadow(
          color: widget.color.withValues(alpha:0.15),
          offset: const Offset(0, 8),
          blurRadius: 12,
          spreadRadius: 0,
        ),
        ...AppTheme.shadowSoft,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _iconAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _iconAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSM),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            widget.color,
                            widget.color.withValues(alpha:0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                        boxShadow: [
                          BoxShadow(
                            color: widget.color.withValues(alpha:0.3),
                            offset: const Offset(0, 4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
              if (widget.showTrend && widget.trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceXS,
                    vertical: AppTheme.space2XS,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: AppTheme.iconSuccess,
                        size: 10,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        widget.trend!,
                        style: AppTheme.labelSmall.copyWith(
                          color: AppTheme.success,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          AnimatedBuilder(
            animation: _countAnimation,
            builder: (context, child) {
              // Simple number animation - can be enhanced for actual counting
              return Opacity(
                opacity: _countAnimation.value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - _countAnimation.value)),
                  child: Text(
                    widget.value,
                    style: AppTheme.displaySmall.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Flexible(
            child: Text(
              widget.title,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: AppTheme.space2XS),
            Flexible(
              child: Text(
                widget.subtitle!,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textTertiary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Modern Achievement Card
class AchievementCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final String? progress;
  final VoidCallback? onTap;
  
  const AchievementCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    this.progress,
    this.onTap,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.isUnlocked) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MagicCard(
      onTap: widget.onTap,
      enableGlow: widget.isUnlocked,
      glowColor: widget.isUnlocked ? AppTheme.warning : null,
      child: Stack(
        children: [
          // Shimmer effect for unlocked achievements
          if (widget.isUnlocked)
            AnimatedBuilder(
              animation: _shimmerAnimation,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.transparent,
                        AppTheme.warning.withValues(alpha:0.1),
                        Colors.transparent,
                      ],
                      stops: [
                        (_shimmerAnimation.value - 0.3).clamp(0.0, 1.0),
                        _shimmerAnimation.value.clamp(0.0, 1.0),
                        (_shimmerAnimation.value + 0.3).clamp(0.0, 1.0),
                      ],
                    ),
                  ),
                );
              },
            ),
          // Content
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: widget.isUnlocked
                      ? AppTheme.warningGradient
                      : LinearGradient(
                          colors: [
                            AppTheme.textTertiary,
                            AppTheme.textTertiary.withValues(alpha:0.8),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  boxShadow: widget.isUnlocked
                      ? [
                          BoxShadow(
                            color: AppTheme.warning.withValues(alpha:0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  widget.icon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: AppTheme.titleMedium.copyWith(
                        color: widget.isUnlocked
                            ? AppTheme.textPrimary
                            : AppTheme.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space2XS),
                    Text(
                      widget.description,
                      style: AppTheme.bodySmall.copyWith(
                        color: widget.isUnlocked
                            ? AppTheme.textSecondary
                            : AppTheme.textTertiary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.progress != null) ...[
                      const SizedBox(height: AppTheme.spaceXS),
                      Text(
                        widget.progress!,
                        style: AppTheme.labelSmall.copyWith(
                          color: widget.isUnlocked
                              ? AppTheme.warning
                              : AppTheme.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.isUnlocked)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppTheme.iconWarning,
                    size: 16,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}