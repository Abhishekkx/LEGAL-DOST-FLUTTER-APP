import 'package:flutter/material.dart';
import 'package:legal_dost/screens/bottom_nav_bar.dart';
import 'package:legal_dost/screens/profile_screen.dart';
import 'package:legal_dost/screens/quiz_screen.dart';
import 'package:legal_dost/screens/file_case_screen.dart';
import 'package:legal_dost/screens/legal_aid_screen.dart';
import 'package:legal_dost/screens/hire_lawyer_screen.dart';
import 'package:legal_dost/screens/legal_suggestion_screen.dart';
import 'package:legal_dost/screens/legal_info_screen.dart';
import 'package:legal_dost/services/auth_service.dart';
import '../generated/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/custom_animation_widgets.dart';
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
  bool _showWelcome = true;
  bool showWelcomeMessage = true; // Added missing variable
  final AuthService _authService = AuthService();
  int _currentIndex = 1; // Home is the 1st index
  String? _userName;

  @override
  void initState() {
    super.initState();
    // Handle the initial welcome animation
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showWelcome = false;
        });
      }
    });
    
    // Check if welcome message should be shown (only on first app launch)
    _checkWelcomeMessageStatus();
  }

  // Check welcome message status from persistent storage
  Future<void> _checkWelcomeMessageStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownWelcome = prefs.getBool('hasShownWelcomeMessage') ?? false;
    
    if (mounted) {
      setState(() {
        // Only show welcome message if it has never been shown before
        showWelcomeMessage = !hasShownWelcome;
        
        // If showing for the first time, save this state permanently
        if (showWelcomeMessage) {
          _saveWelcomeMessageStatus();
        }
      });
    }
  }

  // Save that welcome message has been shown
  Future<void> _saveWelcomeMessageStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasShownWelcomeMessage', true);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Show welcome animation with hammer loader
    if (_showWelcome) {
      return Scaffold(
        body: HammerLoader(
          message: 'Building resources for you...',
          backgroundColor: AppTheme.scaffoldBackgroundColor,
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.appTitle,
          style: const TextStyle(
            fontFamily: 'SF Pro Display',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primaryDarkColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {
              // Show notifications
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(localizations.featureComingSoon)),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 3,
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
                _showLanguageDialog(context);
              } else if (value == 'logout') {
                _showLogoutConfirmation(context);
              } else if (value == 'contact') {
                // Navigate to contact screen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.featureComingSoon)),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Text(localizations.profile),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'language',
                child: Row(
                  children: [
                    const Icon(Icons.language, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Text(localizations.language),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'contact',
                child: Row(
                  children: [
                    const Icon(Icons.contact_support, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Text(localizations.contactUs),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Text(localizations.logout),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.scaffoldBackgroundColor,
                Colors.white,
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting section
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  child: FutureBuilder<String?>(
                    future: _getUserName(),
                    builder: (context, snapshot) {
                      String greeting = _getGreeting();
                      if (snapshot.hasData && snapshot.data != null && snapshot.data!.isNotEmpty) {
                        greeting += ', ${snapshot.data}';
                      }
                      return Text(
                        greeting,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                          fontFamily: 'SF Pro Display',
                        ),
                      );
                    },
                  ),
                ),
                
                // Search bar
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Ask me anything legal...',
                      hintStyle: TextStyle(
                        color: AppTheme.textSecondaryColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppTheme.primaryColor,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          Icons.mic,
                          color: AppTheme.primaryColor,
                        ),
                        onPressed: () {
                          // Voice search functionality
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(localizations.featureComingSoon)),
                          );
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onTap: () {
                      // Navigate to search screen or show search suggestions
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizations.featureComingSoon)),
                      );
                    },
                    readOnly: true, // Make it act like a button
                  ),
                ),
                
                // Quick Actions Ribbon
                _buildSectionTitle('Quick Actions'),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildQuickActionCard(
                        icon: Icons.chat_bubble_outline,
                        title: 'Ask AI Legal Assistant',
                        color: AppTheme.accentColor,
                        isPrimary: true,
                        onTap: () => _navigateTo(context, 'legal_suggestion'),
                      ),
                      _buildQuickActionCard(
                        icon: Icons.emergency_outlined,
                        title: 'Emergency Legal Help',
                        color: AppTheme.errorColor,
                        onTap: () => _navigateTo(context, 'legal_aid'),
                      ),
                      _buildQuickActionCard(
                        icon: Icons.folder_outlined,
                        title: 'Recent Cases',
                        color: AppTheme.primaryColor,
                        onTap: () => _navigateTo(context, 'file_case'),
                      ),
                      _buildQuickActionCard(
                        icon: Icons.article_outlined,
                        title: 'Legal Updates Today',
                        color: AppTheme.secondaryColor,
                        onTap: () => _navigateTo(context, 'legal_info'),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                // Welcome message
                if (showWelcomeMessage)
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1), width: 1),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.waving_hand,
                                    color: AppTheme.accentColor,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    localizations.welcome,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryDarkColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                                onPressed: () {
                                  setState(() {
                                    showWelcomeMessage = false;
                                  });
                                  _saveWelcomeMessageStatus();
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          localizations.welcomeMessage,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF555555),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Section title
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryDarkColor,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        localizations.featuredServices,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDarkColor,
                          letterSpacing: 0.5,
                          fontFamily: 'SF Pro Display',
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main Content Grid - 2x3 Layout
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  children: [
                    // 1. Legal Consultation (Largest card, top-left)
                    _buildGridCard(
                      icon: Icons.balance_outlined,
                      title: 'Connect with Verified Lawyers',
                      subtitle: '4.8★ average rating • 500+ lawyers',
                      color: AppTheme.primaryColor,
                      isLarge: true,
                      onTap: () => _navigateTo(context, 'hire_lawyer'),
                    ),
                    
                    // 2. AI Legal Assistant (Top-right)
                    _buildGridCard(
                      icon: Icons.chat_bubble_outline,
                      title: 'Get Instant Legal Guidance',
                      subtitle: 'Powered by AI • Free to start',
                      color: AppTheme.accentColor,
                      onTap: () => _navigateTo(context, 'legal_suggestion'),
                    ),
                    
                    // 3. Case Management (Mid-left)
                    _buildGridCard(
                      icon: Icons.folder_outlined,
                      title: 'Manage Your Cases',
                      subtitle: '2 active cases',
                      color: const Color(0xFF6B8FF2),
                      onTap: () => _navigateTo(context, 'file_case'),
                    ),
                    
                    // 4. Legal Information Hub (Mid-right)
                    _buildGridCard(
                      icon: Icons.menu_book_outlined,
                      title: 'Browse Legal Resources',
                      subtitle: 'Updated daily • Verified content',
                      color: const Color(0xFF2A4CB3),
                      onTap: () => _navigateTo(context, 'legal_info'),
                    ),
                    
                    // 5. e-FIR & Legal Forms (Bottom-left)
                    _buildGridCard(
                      icon: Icons.description_outlined,
                      title: 'File Reports & Forms',
                      subtitle: 'Quick • Secure • Official',
                      color: const Color(0xFFFF7D54),
                      onTap: () => _navigateTo(context, 'file_case'),
                    ),
                    
                    // 6. Legal Education (Bottom-right)
                    _buildGridCard(
                      icon: Icons.school_outlined,
                      title: 'Learn & Practice',
                      subtitle: 'Quizzes • Courses • Certifications',
                      color: const Color(0xFF4A6FE3),
                      onTap: () => _navigateTo(context, 'quiz'),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Legal Tip of the Day
                _buildLargeFeatureCard(
                  icon: Icons.lightbulb_outline,
                  title: 'Legal Tip of the Day',
                  subtitle: 'Did you know?',
                  description: 'You can file a consumer complaint online through the National Consumer Helpline portal for faster resolution.',
                  color: AppTheme.accentColor,
                  onTap: () => _navigateTo(context, 'legal_info'),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateTo(context, 'file_case'),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
      ),
    );
  }

  // Get appropriate greeting based on time of day
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
  
  // Get user name from SharedPreferences
  Future<String?> _getUserName() async {
    if (_userName != null) return _userName;
    
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      _userName = prefs.getString('userName');
      return _userName;
    } catch (e) {
      print('Error fetching user name: $e');
      return null;
    }
  }

  // Build section title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryDarkColor,
          fontFamily: 'SF Pro Display',
        ),
      ),
    );
  }

  // Build quick action card
  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required Color color,
    bool isPrimary = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Material(
        color: isPrimary ? color : Colors.white,
        borderRadius: BorderRadius.circular(8),
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isPrimary ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isPrimary ? Colors.white : color,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isPrimary ? Colors.white : AppTheme.textPrimaryColor,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, String route) {
    Widget? screen;
    
    switch (route) {
      case 'quiz':
        screen = const QuizScreen();
        break;
      case 'file_case':
        screen = const FileCaseScreen();
        break;
      case 'legal_aid':
        screen = const LegalAidScreen();
        break;
      case 'hire_lawyer':
        screen = const HireLawyerScreen();
        break;
      case 'legal_suggestion':
        screen = const LegalSuggestionScreen();
        break;
      case 'legal_info':
        screen = const LegalInfoScreen();
        break;
      default:
        // Show a snackbar for features that are not yet implemented
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.featureComingSoon)),
        );
        return;
    }
    
    Navigator.push(
      context,
      SlidePageRoute(page: screen),
    );
  }

  // Helper method to build a grid card
  Widget _buildGridCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    bool isLarge = false,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: isLarge ? 32 : 28),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: isLarge ? 16 : 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                  fontFamily: 'SF Pro Display',
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isLarge ? AppTheme.accentColor : AppTheme.textSecondaryColor,
                  fontWeight: isLarge ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.2,
                  fontFamily: 'SF Pro Text',
                  height: 1.3,
                ),
              ),
              if (isLarge) ...[  
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_outlined, color: color, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 11,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build a feature card
  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    String? subtitle,
    bool isLarge = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                    letterSpacing: 0.2,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
                if (subtitle != null) ...[  
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to build a large feature card
  Widget _buildLargeFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                          letterSpacing: 0.2,
                          fontFamily: 'SF Pro Display',
                        ),
                      ),
                      if (subtitle != null) ...[  
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.accentColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF666666),
                          height: 1.3,
                          fontFamily: 'SF Pro Text',
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 20, color: AppTheme.primaryDarkColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    String currentLanguage = Localizations.localeOf(context).languageCode;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  widget.onLanguageChange(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('हिंदी (Hindi)'),
              value: 'hi',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  widget.onLanguageChange(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.cancel),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          localizations.logout,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppTheme.primaryDarkColor,
          ),
        ),
        content: Text(
          localizations.logoutConfirmation,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF555555),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey[700],
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Text(
              localizations.cancel,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService().signOut();
              
              // Reset the welcome message flag when logging out so it shows on next login
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setBool('hasShownWelcomeMessage', false);
              
              // Navigate to AuthScreen after logout
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDarkColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: Text(
              localizations.logout,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}