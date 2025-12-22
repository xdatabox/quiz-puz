import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

/// Modern Design System for Quiz App
/// Ultra-Modern Light Theme with Advanced Glassmorphism and Magic UI Elements
class AppTheme {
  // Theme Configuration - Easy switching
  static bool _isDarkMode = false;
  static void toggleTheme() => _isDarkMode = !_isDarkMode;
  static bool get isDarkMode => _isDarkMode;
  
  // Enhanced Color System - Modern Light Theme
  static const Color primary = Color(0xFF667EEA);
  static const Color primaryLight = Color(0xFF764BA2);
  static const Color primarySoft = Color(0xFF8B5CF6);
  static const Color primaryAccent = Color(0xFF60A5FA);
  
  // Vibrant Glassy Background System with Colorful Smoky Accents
  static const Color backgroundPrimary = Color(0xFFF8FAFC);
  static const Color backgroundSecondary = Color(0xFFF1F5F9);
  static const Color backgroundTertiary = Color(0xFFE2E8F0);
  static const Color smokyAccent = Color(0xFFDDD6FE);
  static const Color glassyOverlay = Color(0xFFC7D2FE);
  
  // Light Glassmorphism with Sleek Smoky Effects
  static const Color glassWhite = Color.fromRGBO(255, 255, 255, 0.45);
  static const Color glassWhiteHover = Color.fromRGBO(255, 255, 255, 0.65);
  static const Color glassWhiteStrong = Color.fromRGBO(255, 255, 255, 0.75);
  static const Color glassBorder = Color.fromRGBO(102, 126, 234, 0.2);
  static const Color glassOverlay = Color.fromRGBO(220, 228, 240, 0.3);
  static const Color glassSmoky = Color.fromRGBO(232, 237, 245, 0.6);
  
  // Text Color Hierarchy for Light Glass Theme
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  static const Color textOnGlass = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Enhanced 3D Shadow System
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.12),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color.fromRGBO(102, 126, 234, 0.1),
      blurRadius: 12,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> shadowLarge = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.15),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color.fromRGBO(102, 126, 234, 0.12),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];
  
  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.2),
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: Color.fromRGBO(102, 126, 234, 0.15),
      blurRadius: 32,
      offset: Offset(0, 6),
    ),
  ];
  
  // Icon Colors for Light Glass Theme
  static const Color iconPrimary = Color(0xFF0F172A);
  static const Color iconSecondary = Color(0xFF475569);
  static const Color iconAccent = primary;
  static const Color iconSuccess = success;
  static const Color iconWarning = warning;
  static const Color iconError = error;
  static const Color iconInfo = info;
  
  // Status Backgrounds
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color infoBg = Color(0xFFE0E7FF);
  
  // Enhanced Spacing System (8px grid + golden ratio)
  static const double space2XS = 2.0;
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double space2XL = 48.0;
  static const double space3XL = 64.0;
  static const double space4XL = 96.0;
  
  // Enhanced Border Radius System
  static const double radius2XS = 2.0;
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radius2XL = 24.0;
  static const double radius3XL = 32.0;
  static const double radiusFull = 9999.0;
  
  // Advanced Shadow System
  static List<BoxShadow> get shadowSoft => [
    BoxShadow(
      color: primary.withValues(alpha:0.08),
      offset: const Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];
  
  // Additional Shadow Effects
  static const List<BoxShadow> shadowGlow = [
    BoxShadow(
      color: Color.fromRGBO(102, 126, 234, 0.25),
      offset: Offset(0, 0),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];
  
  static const List<BoxShadow> shadowFloating = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.05),
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  // Enhanced Gradient System
  static LinearGradient get primaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight, primarySoft],
  );
  
  static LinearGradient get backgroundGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8F0FE),
      Color(0xFFF3E8FF),
      Color(0xFFE8F5E8),
      Color(0xFFFFF8E1),
    ],
    stops: [0.0, 0.33, 0.66, 1.0],
  );
  
  static LinearGradient get dynamicSmokyGradient => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color.fromRGBO(102, 126, 234, 0.12),
      Color.fromRGBO(139, 92, 246, 0.10),
      Color.fromRGBO(118, 75, 162, 0.08),
      Color.fromRGBO(96, 165, 250, 0.06),
    ],
    stops: [0.0, 0.35, 0.65, 1.0],
  );
  
  static LinearGradient get glassyAccentGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromRGBO(102, 126, 234, 0.15),
      Color.fromRGBO(139, 92, 246, 0.12),
      Color.fromRGBO(118, 75, 162, 0.10),
    ],
    stops: [0.0, 0.5, 1.0],
  );
  
  static LinearGradient get glassGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromRGBO(255, 255, 255, 0.4),
      Color.fromRGBO(255, 255, 255, 0.2),
      Color.fromRGBO(232, 237, 245, 0.1),
    ],
    stops: [0.0, 0.6, 1.0],
  );
  
  static LinearGradient get shimmerGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.transparent,
      Colors.white.withValues(alpha:0.4),
      Colors.transparent,
    ],
    stops: const [0.0, 0.5, 1.0],
  );
  
  // Status Gradients
  static LinearGradient get successGradient => const LinearGradient(
    colors: [success, Color(0xFF059669)],
  );
  
  static LinearGradient get warningGradient => const LinearGradient(
    colors: [warning, Color(0xFFEC4899)],
  );
  
  static LinearGradient get errorGradient => const LinearGradient(
    colors: [error, Color(0xFFDC2626)],
  );

  // Elegant 3D Card Gradient
  static LinearGradient get card3DGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromRGBO(255, 255, 255, 0.9),
      Color.fromRGBO(248, 250, 252, 0.8),
      Color.fromRGBO(241, 245, 249, 0.7),
    ],
    stops: [0.0, 0.5, 1.0],
  );
  
  // Enhanced Typography System using Google Fonts
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    height: 1.1,
    letterSpacing: -1.5,
  );
  
  static TextStyle get displayMedium => GoogleFonts.inter(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
    letterSpacing: -1.0,
  );
  
  static TextStyle get displaySmall => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
    letterSpacing: -0.8,
  );
  
  static TextStyle get headlineLarge => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.3,
    letterSpacing: -0.5,
  );
  
  static TextStyle get headlineMedium => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.3,
    letterSpacing: -0.3,
  );
  
  static TextStyle get headlineSmall => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
    letterSpacing: -0.2,
  );
  
  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
    letterSpacing: 0,
  );
  
  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle get titleSmall => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
    letterSpacing: 0,
  );
  
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
    letterSpacing: 0.1,
  );
  
  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textTertiary,
    height: 1.4,
    letterSpacing: 0.2,
  );
  
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle get labelMedium => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.3,
    letterSpacing: 0.5,
  );
  
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: textTertiary,
    height: 1.3,
    letterSpacing: 0.8,
  );
}

/// Enhanced Glassmorphism Card with Magic UI Effects
class MagicCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool enableHover;
  final bool enableGlow;
  final Color? glowColor;
  final double borderRadius;
  final List<BoxShadow>? customShadows;
  
  const MagicCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.onTap,
    this.enableHover = true,
    this.enableGlow = false,
    this.glowColor,
    this.borderRadius = AppTheme.radiusLG,
    this.customShadows,
  });
  
  @override
  State<MagicCard> createState() => _MagicCardState();
}

class _MagicCardState extends State<MagicCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: widget.enableHover ? (_) => _onHover(true) : null,
      onExit: widget.enableHover ? (_) => _onHover(false) : null,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: widget.width,
                height: widget.height,
                padding: widget.padding ?? const EdgeInsets.all(AppTheme.spaceLG),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: widget.enableGlow && _isHovered
                      ? [
                          BoxShadow(
                            color: (widget.glowColor ?? AppTheme.primary)
                                .withValues(alpha:0.3 * _glowAnimation.value),
                            blurRadius: 20 * _glowAnimation.value,
                            spreadRadius: 2 * _glowAnimation.value,
                          ),
                          ...AppTheme.shadowMedium,
                        ]
                      : widget.customShadows ?? AppTheme.shadowSoft,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: _isHovered
                            ? AppTheme.glassGradient
                            : LinearGradient(
                                colors: [
                                  AppTheme.glassWhite,
                                  AppTheme.glassWhite.withValues(alpha:0.8),
                                ],
                              ),
                        borderRadius: BorderRadius.circular(widget.borderRadius),
                        border: Border.all(
                          color: _isHovered
                              ? AppTheme.glassBorder.withValues(alpha:0.6)
                              : AppTheme.glassBorder,
                          width: 1.5,
                        ),
                      ),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _onHover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }
}

/// Ultra-Modern Magic Button with Animations
class MagicButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;
  final IconData? trailingIcon;
  final LinearGradient? gradient;
  final Color? backgroundColor;
  final Color? textColor;
  final bool enableGlow;
  final bool enableShimmer;
  final BorderRadius? borderRadius;
  
  const MagicButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 56,
    this.icon,
    this.trailingIcon,
    this.gradient,
    this.backgroundColor,
    this.textColor,
    this.enableGlow = true,
    this.enableShimmer = false,
    this.borderRadius,
  });
  
  @override
  State<MagicButton> createState() => _MagicButtonState();
}

class _MagicButtonState extends State<MagicButton>
    with TickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;
  late AnimationController _animationController;
  late AnimationController _shimmerController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _shimmerAnimation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.enableShimmer) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null && !widget.isLoading;
    final borderRadius = widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusLG);
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) {
          setState(() => _isPressed = true);
          _animationController.forward();
        },
        onTapUp: isDisabled ? null : (_) {
          setState(() => _isPressed = false);
          _animationController.reverse();
          widget.onPressed?.call();
        },
        onTapCancel: isDisabled ? null : () {
          setState(() => _isPressed = false);
          _animationController.reverse();
        },
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  boxShadow: isDisabled
                      ? []
                      : widget.enableGlow && (_isHovered || _isPressed)
                          ? AppTheme.shadowGlow
                          : AppTheme.shadowMedium,
                ),
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: Stack(
                    children: [
                      // Main button container
                      Container(
                        decoration: BoxDecoration(
                          gradient: isDisabled
                              ? null
                              : widget.gradient ?? AppTheme.primaryGradient,
                          color: isDisabled
                              ? AppTheme.textTertiary
                              : widget.backgroundColor,
                          borderRadius: borderRadius,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceLG,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.icon != null && !widget.isLoading) ...[
                                  Icon(
                                    widget.icon,
                                    size: 20,
                                    color: widget.textColor ?? Colors.white,
                                  ),
                                  const SizedBox(width: AppTheme.spaceSM),
                                ],
                                if (widget.isLoading)
                                  Container(
                                    width: 20,
                                    height: 20,
                                    margin: const EdgeInsets.only(right: AppTheme.spaceSM),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        widget.textColor ?? Colors.white,
                                      ),
                                    ),
                                  ),
                                Text(
                                  widget.text,
                                  style: AppTheme.titleLarge.copyWith(
                                    color: isDisabled
                                        ? AppTheme.textLight
                                        : widget.textColor ?? Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (widget.trailingIcon != null) ...[
                                  const SizedBox(width: AppTheme.spaceSM),
                                  Icon(
                                    widget.trailingIcon,
                                    size: 20,
                                    color: widget.textColor ?? Colors.white,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Shimmer overlay
                      if (widget.enableShimmer && !isDisabled)
                        AnimatedBuilder(
                          animation: _shimmerAnimation,
                          builder: (context, child) {
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: borderRadius,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.transparent,
                                    Colors.white.withValues(alpha:0.3),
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
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Enhanced Magic Text Field with Focus Effects
class MagicTextField extends StatefulWidget {
  final String hint;
  final String? label;
  final TextEditingController controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool obscureText;
  final String? Function(String?)? validator;
  final bool enableFloatingLabel;
  
  const MagicTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.label,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.keyboardType,
    this.maxLines = 1,
    this.obscureText = false,
    this.validator,
    this.enableFloatingLabel = true,
  });
  
  @override
  State<MagicTextField> createState() => _MagicTextFieldState();
}

class _MagicTextFieldState extends State<MagicTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Color?> _borderColorAnimation;
  late Animation<double> _labelAnimation;
  
  bool _isFocused = false;
  bool _hasText = false;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _borderColorAnimation = ColorTween(
      begin: AppTheme.glassBorder,
      end: AppTheme.primary,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _labelAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    widget.controller.addListener(_onTextChanged);
    _checkInitialText();
  }
  
  void _checkInitialText() {
    setState(() => _hasText = widget.controller.text.isNotEmpty);
    if (_hasText) _animationController.forward();
  }
  
  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
      if (hasText || _isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }
  
  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Container(
                  margin: EdgeInsets.only(
                    top: widget.enableFloatingLabel && widget.label != null 
                        ? AppTheme.spaceSM 
                        : 0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    boxShadow: _isFocused 
                        ? AppTheme.shadowMedium 
                        : AppTheme.shadowSoft,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.glassWhite,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(
                            color: _borderColorAnimation.value ?? AppTheme.glassBorder,
                            width: _isFocused ? 2 : 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: widget.controller,
                          keyboardType: widget.keyboardType,
                          maxLines: widget.maxLines,
                          obscureText: widget.obscureText,
                          style: AppTheme.bodyLarge,
                          onTap: () => _setFocus(true),
                          onEditingComplete: () => _setFocus(false),
                          onSubmitted: (_) => _setFocus(false),
                          decoration: InputDecoration(
                            hintText: widget.enableFloatingLabel && widget.label != null
                                ? null
                                : widget.hint,
                            hintStyle: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textTertiary,
                            ),
                            prefixIcon: widget.prefixIcon != null
                                ? Icon(
                                    widget.prefixIcon,
                                    color: _isFocused 
                                        ? AppTheme.primary 
                                        : AppTheme.textSecondary,
                                    size: 20,
                                  )
                                : null,
                            suffixIcon: widget.suffixIcon != null
                                ? GestureDetector(
                                    onTap: widget.onSuffixIconTap,
                                    child: Icon(
                                      widget.suffixIcon,
                                      color: AppTheme.textSecondary,
                                      size: 20,
                                    ),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceLG,
                              vertical: AppTheme.spaceMD,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Floating Label
            if (widget.enableFloatingLabel && widget.label != null)
              AnimatedBuilder(
                animation: _labelAnimation,
                builder: (context, child) {
                  return Positioned(
                    left: AppTheme.spaceLG,
                    top: _labelAnimation.value * 0 + (1 - _labelAnimation.value) * 20,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXS),
                      decoration: BoxDecoration(
                        color: (_isFocused || _hasText) 
                            ? AppTheme.backgroundPrimary 
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.label!,
                        style: (_isFocused || _hasText)
                            ? AppTheme.labelSmall.copyWith(
                                color: _isFocused 
                                    ? AppTheme.primary 
                                    : AppTheme.textSecondary,
                              )
                            : AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textTertiary,
                              ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
  
  void _setFocus(bool focused) {
    if (_isFocused != focused) {
      setState(() => _isFocused = focused);
      if (focused || _hasText) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }
}

/// Ultra-Modern Action Card with Advanced Effects
class MagicActionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback? onTap;
  final bool enableParticles;
  final double? width;
  final double? height;
  
  const MagicActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.onTap,
    this.enableParticles = false,
    this.width,
    this.height,
  });
  
  @override
  State<MagicActionCard> createState() => _MagicActionCardState();
}

class _MagicActionCardState extends State<MagicActionCard>
    with TickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _hoverController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOut,
    ));
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.enableParticles) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: Listenable.merge([_hoverController, _pulseController]),
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: widget.width,
                height: widget.height ?? 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radius2XL),
                  boxShadow: _isHovered 
                      ? AppTheme.shadowFloating 
                      : AppTheme.shadowLarge,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radius2XL),
                  child: Stack(
                    children: [
                      // Background gradient
                      Container(
                        decoration: BoxDecoration(
                          gradient: widget.gradient,
                          borderRadius: BorderRadius.circular(AppTheme.radius2XL),
                        ),
                      ),
                      // Glass overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.glassGradient,
                          borderRadius: BorderRadius.circular(AppTheme.radius2XL),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(AppTheme.spaceLG),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: widget.enableParticles 
                                          ? _pulseAnimation.value 
                                          : 1.0,
                                      child: Container(
                                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha:0.2),
                                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha:0.3),
                                          ),
                                        ),
                                        child: Icon(
                                          widget.icon,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Colors.white.withValues(alpha:0.8),
                                  size: 16,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: AppTheme.titleLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppTheme.spaceXS),
                                Text(
                                  widget.subtitle,
                                  style: AppTheme.bodySmall.copyWith(
                                    color: Colors.white.withValues(alpha:0.8),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Modern Status Badge Component
class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;
  final bool isLive;
  
  const StatusBadge({
    super.key,
    required this.text,
    required this.color,
    this.backgroundColor,
    this.icon,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceSM,
        vertical: AppTheme.spaceXS,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(
          color: color.withValues(alpha:0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLive)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            )
          else if (icon != null)
            Icon(
              icon,
              color: color,
              size: 12,
            ),
          if (icon != null || isLive) const SizedBox(width: 4),
          Text(
            text,
            style: AppTheme.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Enhanced Section Header with Icon and Badge Support
class MagicSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;
  final Widget? badge;
  final bool enableGlow;
  
  const MagicSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.actionText,
    this.onAction,
    this.badge,
    this.enableGlow = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceXS),
            decoration: BoxDecoration(
              gradient: enableGlow
                  ? AppTheme.primaryGradient
                  : LinearGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha:0.1),
                        AppTheme.primaryLight.withValues(alpha:0.1),
                      ],
                    ),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              boxShadow: enableGlow ? AppTheme.shadowGlow : null,
            ),
            child: Icon(
              icon,
              color: enableGlow ? Colors.white : AppTheme.primary,
              size: 16,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: AppTheme.headlineMedium,
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: AppTheme.spaceSM),
                    badge!,
                  ],
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppTheme.space2XS),
                Text(
                  subtitle!,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMD,
                vertical: AppTheme.spaceXS,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha:0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionText!,
                    style: AppTheme.labelLarge.copyWith(
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceXS),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Responsive Design System for Tablet/Desktop Support
class ResponsiveLayout {
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;
  
  // Device type detection
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }
  
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < desktopBreakpoint;
  }
  
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }
  
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }
  
  static bool isTabletLandscape(BuildContext context) {
    return isTablet(context) && isLandscape(context);
  }
  
  // Layout utilities
  static int getColumnsForWidth(double width) {
    if (width < mobileBreakpoint) return 1;
    if (width < tabletBreakpoint) return 2;
    if (width < desktopBreakpoint) return 3;
    return 4;
  }
  
  static double getContentMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > desktopBreakpoint) return desktopBreakpoint * 0.8;
    return width;
  }
  
  // Spacing adjustments
  static double getHorizontalPadding(BuildContext context) {
    if (isMobile(context)) return AppTheme.spaceMD;
    if (isTablet(context)) return AppTheme.spaceXL;
    return AppTheme.space2XL;
  }
  
  static double getVerticalSpacing(BuildContext context) {
    if (isMobile(context)) return AppTheme.spaceMD;
    if (isTablet(context)) return AppTheme.spaceLG;
    return AppTheme.spaceXL;
  }
  
  // Grid layout helpers
  static double getGridSpacing(BuildContext context) {
    if (isMobile(context)) return AppTheme.spaceSM;
    if (isTablet(context)) return AppTheme.spaceMD;
    return AppTheme.spaceLG;
  }
  
  static double getCardMaxWidth(BuildContext context) {
    if (isMobile(context)) return double.infinity;
    if (isTablet(context)) return 400;
    return 350;
  }

  /// Returns an adaptive grid delegate that scales the number of columns
  /// by constraining each item's max width per device class. This avoids
  /// stretched cards on large landscape tablets and desktops.
  static SliverGridDelegateWithMaxCrossAxisExtent adaptiveGridDelegate(
    BuildContext context, {
    double mobileMaxExtent = 360,
    double tabletMaxExtent = 420,
    double desktopMaxExtent = 520,
    double mainAxisSpacing = AppTheme.spaceMD,
    double crossAxisSpacing = AppTheme.spaceMD,
    double childAspectRatio = 1.0,
  }) {
    final isTab = ResponsiveLayout.isTablet(context);
    final isDesk = ResponsiveLayout.isDesktop(context);
    final maxExtent = isDesk
        ? desktopMaxExtent
        : (isTab ? tabletMaxExtent : mobileMaxExtent);

    return SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: maxExtent,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
    );
  }
}

/// Responsive Widget Builder
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, bool isMobile, bool isTablet, bool isDesktop) builder;
  
  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });
  
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    
    return builder(context, isMobile, isTablet, isDesktop);
  }
}

/// Responsive Grid Widget
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final int? forceColumns;
  final double? maxChildWidth;
  
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.forceColumns,
    this.maxChildWidth,
  });
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = ResponsiveLayout.getHorizontalPadding(context);
    final availableWidth = screenWidth - (horizontalPadding * 2);
    
    int columns;
    if (forceColumns != null) {
      columns = forceColumns!;
    } else {
      columns = ResponsiveLayout.getColumnsForWidth(availableWidth);
    }
    
    // Calculate item width
    double itemWidth;
    if (maxChildWidth != null) {
      itemWidth = maxChildWidth!;
    } else {
      itemWidth = (availableWidth - (spacing * (columns - 1))) / columns;
    }
    
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: children.map((child) => SizedBox(
        width: itemWidth,
        child: child,
      )).toList(),
    );
  }
}

/// Adaptive Container for different screen sizes
class AdaptiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? mobilePadding;
  final EdgeInsetsGeometry? tabletPadding;
  final EdgeInsetsGeometry? desktopPadding;
  final bool centerContent;
  
  const AdaptiveContainer({
    super.key,
    required this.child,
    this.mobilePadding,
    this.tabletPadding,
    this.desktopPadding,
    this.centerContent = true,
  });
  
  @override
  Widget build(BuildContext context) {
    EdgeInsetsGeometry padding;
    
    if (ResponsiveLayout.isMobile(context)) {
      padding = mobilePadding ?? const EdgeInsets.all(AppTheme.spaceMD);
    } else if (ResponsiveLayout.isTablet(context)) {
      padding = tabletPadding ?? const EdgeInsets.all(AppTheme.spaceXL);
    } else {
      padding = desktopPadding ?? const EdgeInsets.all(AppTheme.space2XL);
    }
    
    Widget content = Container(
      padding: padding,
      child: child,
    );
    
    if (centerContent && !ResponsiveLayout.isMobile(context)) {
      content = Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: ResponsiveLayout.getContentMaxWidth(context),
          ),
          child: content,
        ),
      );
    }
    
    return content;
  }
}

/// Utility Classes for Theming
class ThemeProvider {
  static void setLightTheme() {
    // Implementation for switching to light theme
  }
  
  static void setDarkTheme() {
    // Implementation for switching to dark theme
  }
  
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppTheme.primary,
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.interTextTheme(),
    scaffoldBackgroundColor: AppTheme.backgroundPrimary,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
  );
  
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppTheme.primary,
      brightness: Brightness.dark,
    ),
    textTheme: GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    ),
  );
}
