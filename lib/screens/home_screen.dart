import 'package:flutter/material.dart';
import 'package:legal_dost/screens/bottom_nav_bar.dart';
import 'package:legal_dost/screens/profile_screen.dart';
import 'package:legal_dost/screens/quiz_screen.dart';
import 'package:legal_dost/screens/file_case_screen.dart';
import 'package:legal_dost/screens/legal_aid_screen.dart';
import 'package:legal_dost/screens/hire_lawyer_screen.dart';
import 'package:legal_dost/screens/legal_suggestion_screen.dart';
import 'package:legal_dost/services/auth_service.dart';
import '../generated/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../theme/page_transitions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final Function(String) onLanguageChange;
  final String role;

  const HomeScreen({super.key, required this.onLanguageChange, this.role = 'user'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showWelcomeMessage = true;

  @override
  void initState() {
    super.initState();
    _checkWelcomeMessageStatus();
  }

  Future<void> _checkWelcomeMessageStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownWelcomeMessage = prefs.getBool('hasShownWelcomeMessage') ?? false;
    
    if (hasShownWelcomeMessage) {
      setState(() {
        _showWelcomeMessage = false;
      });
    } else {
      await prefs.setBool('hasShownWelcomeMessage', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(
        title: localizations.appName,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 4,
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  SlidePageRoute(
                    page: ProfileScreen(
                      role: widget.role,
                      onLanguageChange: widget.onLanguageChange,
                    ),
                  ),
                );
              } else if (value == 'language') {
                // Language selection screen is not available yet
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.featureComingSoon ?? 'Feature coming soon')),
                );
              } else if (value == 'logout') {
                _showLogoutConfirmation(context);
              } else if (value == 'contact') {
                // Contact screen is not available yet
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.featureComingSoon ?? 'Feature coming soon')),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 12),
                    Text(localizations.profile),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'language',
                child: Row(
                  children: [
                    Icon(Icons.language, color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 12),
                    Text(localizations.language),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'contact',
                child: Row(
                  children: [
                    Icon(Icons.contact_support, color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 12),
                    Text(localizations.contact),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.redAccent, size: 20),
                    const SizedBox(width: 12),
                    Text(localizations.logout, style: const TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              AppTheme.primaryColor.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_showWelcomeMessage) ...[  // Only show welcome message if flag is true
                  Text(
                    localizations.welcomeMessage,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.homeSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildFeatureCard(
                        context,
                        icon: Icons.quiz,
                        title: localizations.quiz,
                        onTap: () => _navigateTo(context, const QuizScreen()),
                        color: Colors.blue,
                      ),
                      _buildFeatureCard(
                        context,
                        icon: Icons.description,
                        title: localizations.fileCase,
                        onTap: () => _navigateTo(context, const FileCaseScreen()),
                        color: Colors.orange,
                      ),
                      _buildFeatureCard(
                        context,
                        icon: Icons.volunteer_activism,
                        title: localizations.legalAid,
                        onTap: () => _navigateTo(context, const LegalAidScreen()),
                        color: Colors.green,
                      ),
                      _buildFeatureCard(
                        context,
                        icon: Icons.people,
                        title: localizations.hireLawyer,
                        onTap: () => _navigateTo(context, const HireLawyerScreen()),
                        color: Colors.purple,
                      ),
                      _buildFeatureCard(
                        context,
                        icon: Icons.lightbulb,
                        title: localizations.legalSuggestion,
                        onTap: () => _navigateTo(context, const LegalSuggestionScreen()),
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {},
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      SlidePageRoute(page: screen),
    );
  }

  Widget _buildFeatureCard(BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color color,
  }) {
    return CustomCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(localizations.logout),
        content: Text(localizations.logoutConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              localizations.cancel,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
          CustomButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService().signOut();
              
              // Clear the welcome message flag when logging out
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setBool('hasShownWelcomeMessage', false);
              
              // Navigate to AuthScreen after logout
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
              }
            },
            text: localizations.logout,
            buttonType: ButtonType.secondary,
          ),
        ],
      ),
    );
  }
}