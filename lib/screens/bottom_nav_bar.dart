import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/main.dart';
import 'profile_screen.dart';
import 'community_screen.dart';
import 'chat_list_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_animation_widgets.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String role;
  final Function(String) onLanguageChange;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.role,
    required this.onLanguageChange,
  });

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return; // Avoid re-navigating to the same page

    // Call the onTap callback to update the parent's state
    onTap(index);
    
    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const FullScreenLoader(
          message: 'Loading resources...',
        );
      },
    );
    
    // Use a more efficient navigation approach that preserves state
    Widget targetScreen;
    
    switch (index) {
      case 0: // Community
        targetScreen = CommunityScreen(
          role: role,
          onLanguageChange: onLanguageChange,
        );
        break;
      case 1: // Home
        targetScreen = MainHomeScreen(
          role: role,
          onLanguageChange: onLanguageChange,
        );
        break;
      case 2: // Chat
        targetScreen = ChatListScreen(
          role: role,
          onLanguageChange: onLanguageChange,
        );
        break;
      case 3: // Profile
        targetScreen = ProfileScreen(
          role: role,
          onLanguageChange: onLanguageChange,
        );
        break;
      default:
        return;
    }
    
    // Add a small delay to show the loading animation
    Future.delayed(const Duration(milliseconds: 800), () {
      // Dismiss the loading dialog if the context is still valid
      if (context.mounted) {
        Navigator.of(context).pop(); // Dismiss the loading dialog
        
        // Use pushAndRemoveUntil to clear the navigation stack
        // This prevents building up multiple instances of screens
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = 0.0;
              const end = 1.0;
              const curve = Curves.easeInOut;
              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              var fadeAnimation = animation.drive(tween);
              return FadeTransition(opacity: fadeAnimation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
          (route) => false, // Remove all previous routes
        );
      }
    });
  }
  
  Widget _buildNavItem(BuildContext context, int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppTheme.primaryColor : AppTheme.textSecondaryColor;
    
    return GestureDetector(
      onTap: () {
        onTap(index);
        _navigate(context, index);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: isSelected ? BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
            spreadRadius: 1,
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 0, Icons.people_outlined, localizations.community),
            _buildNavItem(context, 1, Icons.home_outlined, localizations.home),
            _buildNavItem(context, 2, Icons.chat_outlined, localizations.chat),
            _buildNavItem(context, 3, Icons.person_outlined, localizations.profile),
          ],
        ),
      ),
    );
  }
}