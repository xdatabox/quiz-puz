import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'users_screen.dart';
import 'information_screen.dart';
import 'options_screen.dart';
import 'game_types_screen.dart';

class CommonBottomNav extends StatefulWidget {
  final int selectedIndex;
  const CommonBottomNav({super.key, required this.selectedIndex});

  @override
  State<CommonBottomNav> createState() => _CommonBottomNavState();
}

class _CommonBottomNavState extends State<CommonBottomNav> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return; // Don't navigate to the same screen
    
    setState(() {
      _selectedIndex = index;
    });

    Widget screen;
    switch (index) {
      case 0:
        screen = const HomeScreen();
        break;
      case 1:
        screen = const UsersScreen();
        break;
      case 2:
        screen = const InformationScreen();
        break;
      case 3:
        screen = const OptionsScreen();
        break;
      default:
        return;
    }

    // Replace current screen with new one
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // Allow FAB to overflow
      children: [
        // Main bottom nav bar with curve cutout
        Container(
          height: 70, // Increased height to fix overflow
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, -5),
                spreadRadius: 0,
              ),
            ],
          ),
          child: ClipPath(
            clipper: BottomNavClipper(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF7C4DFF),
                    Color(0xFF536DFE),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 12, left: 20, right: 20, bottom: 8), // Adjusted padding
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavItem(0, Icons.home_rounded, 'Home'),
                    _buildNavItem(1, Icons.people_rounded, 'Users'),
                    const SizedBox(width: 50), // Reduced space for FAB
                    _buildNavItem(2, Icons.info_rounded, "Info's"),
                    _buildNavItem(3, Icons.menu_rounded, 'Option'),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Floating Action Button positioned in the center
        Positioned(
          left: MediaQuery.of(context).size.width / 2 - 25, // Adjusted for smaller FAB
          top: -15, // Moved FAB up
          child: _buildFloatingActionButton(),
        ),
      ],
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6), // Reduced vertical padding
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7),
              size: 22, // Slightly smaller icon
            ),
            // const SizedBox(height: 2), // Reduced spacing - Removed
            Text(
              label,
              style: TextStyle(
                fontSize: 10, // Reduced font size
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Container(
      width: 50, // Reduced size
      height: 50, // Reduced size
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D2D2D),
            Color(0xFF1A1A1A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 1,
            offset: const Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25), // Reduced radius
          onTap: () {
            // Navigate to game types screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const GameTypesScreen(),
              ),
            );
          },
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 24, // Reduced icon size
          ),
        ),
      ),
    );
  }
}

class BottomNavClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final width = size.width;
    final height = size.height;
    
    // Start from top-left
    path.moveTo(0, 20);
    
    // Create smooth curve from left
    path.quadraticBezierTo(0, 0, 20, 0);
    
    // Line to start of FAB cutout
    path.lineTo(width * 0.35, 0);
    
    // Create deep curved notch for FAB
    path.quadraticBezierTo(width * 0.38, 0, width * 0.42, 12); // Deeper curve
    path.quadraticBezierTo(width * 0.46, 30, width * 0.50, 30); // Deeper curve
    path.quadraticBezierTo(width * 0.54, 30, width * 0.58, 12); // Deeper curve
    path.quadraticBezierTo(width * 0.62, 0, width * 0.65, 0);
    
    // Line to right side
    path.lineTo(width - 20, 0);
    
    // Create smooth curve on right
    path.quadraticBezierTo(width, 0, width, 20);
    
    // Complete the shape
    path.lineTo(width, height);
    path.lineTo(0, height);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}