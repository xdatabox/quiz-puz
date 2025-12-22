// Core Flutter framework and Material Design components
import 'package:flutter/material.dart';
// App-wide design system and theming
import 'design_system.dart';
// UI effects and blur functionality
import 'dart:ui';

/// User profile screen for viewing and editing personal information
/// Features animated entrance effects and form field management
/// Provides interface for updating user details like name, age, phone, etc.
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

/// Private state class managing profile form and animations
class _UserProfileScreenState extends State<UserProfileScreen> with TickerProviderStateMixin {
  // Text controllers for form fields - pre-populated with mock data
  final _firstNameController = TextEditingController(text: 'Ashley');
  final _lastNameController = TextEditingController(text: 'Walters');
  final _ageController = TextEditingController(text: '26');
  final _phoneController = TextEditingController(text: '(319) 555-0115');
  final _cityController = TextEditingController(text: 'Fairfield');

  // Animation controllers for smooth entrance effects
  late AnimationController _animationController;  // Controls overall screen animation
  late Animation<double> _fadeAnimation;          // Fade-in effect for content

  /// Initialize screen state and setup entrance animation
  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller for screen entrance
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    // Setup fade-in animation from transparent to visible
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Start the entrance animation
    _animationController.forward();
  }

  /// Cleanup method to prevent memory leaks
  /// Disposes of animation controller and text controllers
  @override
  void dispose() {
    // Dispose animation controller
    _animationController.dispose();
    
    // Dispose all text controllers to free up resources
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    
    super.dispose();
  }

  /// Builds the user profile interface with form fields and save functionality
  /// Creates animated UI with glassmorphism effects and input validation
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
          child: Container(
            decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
            child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildModernHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      child: AdaptiveContainer(
                        child: Builder(
                          builder: (context) {
                            final isTwoPane = ResponsiveLayout.isTabletLandscape(context);
                            if (isTwoPane) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      children: [
                                        _buildModernProfileSection(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spaceMD),
                                  Expanded(
                                    flex: 7,
                                    child: Column(
                                      children: [
                                        _buildModernFormSection(),
                                        const SizedBox(height: AppTheme.spaceXS),
                                        _buildModernSaveButton(),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }
                            // Mobile / portrait layout
                            return Column(
                              children: [
                                _buildModernProfileSection(),
                                const SizedBox(height: AppTheme.spaceXS),
                                _buildModernFormSection(),
                                const SizedBox(height: AppTheme.spaceXS),
                                _buildModernSaveButton(),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
      decoration: BoxDecoration(
        color: AppTheme.glassWhite.withValues(alpha:0.8),
        border: const Border(
          bottom: BorderSide(
            color: AppTheme.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spaceXS),
              decoration: BoxDecoration(
                color: AppTheme.glassWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                border: Border.all(
                  color: AppTheme.glassBorder,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Profile Settings',
            style: AppTheme.headlineLarge.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 32), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildModernProfileSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha:0.8),
                ],
              ),
            ),
            child: Column(
              children: [
                // Profile Picture with Edit Icon
                Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha:0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.primary.withValues(alpha:0.15),
                                AppTheme.primaryLight.withValues(alpha:0.15),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              (_firstNameController.text.isNotEmpty ? _firstNameController.text[0] : 'A') +
                                  (_lastNameController.text.isNotEmpty ? _lastNameController.text[0] : 'W'),
                              style: AppTheme.headlineMedium.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha:0.4),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.spaceXS),
                
                Text(
                  '${_firstNameController.text} ${_lastNameController.text}',
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: 2),
                
                Text(
                  'Quiz Enthusiast',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: AppTheme.spaceSM),

                // Quick stats
                Row(
                  children: [
                    Expanded(child: _buildStatTile('Games', '42', Icons.videogame_asset_rounded)),
                    const SizedBox(width: AppTheme.spaceXS),
                    Expanded(child: _buildStatTile('Correct', '76%', Icons.check_circle_rounded)),
                    const SizedBox(width: AppTheme.spaceXS),
                    Expanded(child: _buildStatTile('Streak', '4', Icons.local_fire_department_rounded)),
                  ],
                ),

                const SizedBox(height: AppTheme.spaceSM),

                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.glassBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          ),
                          foregroundColor: AppTheme.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.glassBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          ),
                          foregroundColor: AppTheme.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Share'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceSM,
        vertical: AppTheme.spaceSM,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 16),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernFormSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
        boxShadow: AppTheme.shadowLarge,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.glassWhite,
                  AppTheme.glassWhite.withValues(alpha:0.8),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personal Information',
                  style: AppTheme.headlineMedium.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                
                const SizedBox(height: AppTheme.spaceXS),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildModernTextField(
                        label: 'First Name',
                        controller: _firstNameController,
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: _buildModernTextField(
                        label: 'Last Name',
                        controller: _lastNameController,
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.spaceXS),
                
                Row(
                  children: [
                    // Age field takes less space (1/3)
                    Expanded(
                      flex: 1,
                      child: _buildModernTextField(
                        label: 'Age',
                        controller: _ageController,
                        icon: Icons.cake_outlined,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    // City field takes more space (2/3) to handle long names
                    Expanded(
                      flex: 2,
                      child: _buildModernTextField(
                        label: 'City',
                        controller: _cityController,
                        icon: Icons.location_city_outlined,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.spaceXS),
                
                _buildModernTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  icon: Icons.phone_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.glassWhite.withValues(alpha:0.6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: AppTheme.glassBorder,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        style: AppTheme.bodyMedium.copyWith(
          color: AppTheme.textPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: label,
          // Reduce spacing around the prefix icon 
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXS),
            child: Icon(
              icon,
              color: AppTheme.primary,
              size: 18,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          labelStyle: AppTheme.bodySmall.copyWith(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
          border: InputBorder.none,
          // Reduce padding for more compact fields
          contentPadding: const EdgeInsets.symmetric(
            vertical: AppTheme.spaceSM,
            horizontal: AppTheme.spaceSM,
          ),
        ),
      ),
    );
  }

  Widget _buildModernSaveButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary,
            AppTheme.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha:0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLG),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
        ),
        onPressed: () {
          // Dismiss keyboard when tapping outside of text fields
          FocusScope.of(context).requestFocus(FocusNode());
          // Save profile logic
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profile updated successfully!',
                style: AppTheme.bodyLarge.copyWith(color: Colors.white),
              ),
              backgroundColor: AppTheme.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.save_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: AppTheme.spaceXS),
            Text(
              'Save Changes',
              style: AppTheme.headlineMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
