import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/l10n/app_localizations.dart';
import 'screens/legal_info_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/legal_aid_screen.dart';
import 'screens/file_case_screen.dart';
import 'screens/legal_suggestion_screen.dart';
import 'screens/hire_lawyer_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/LawyerProfileScreen.dart';
import 'screens/auth_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/bottom_nav_bar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:legal_dost/services/database_service.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'theme/page_transitions.dart';
import 'screens/personal_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const LegalDostApp());
}

class LegalDostApp extends StatefulWidget {
  const LegalDostApp({super.key});

  @override
  State<LegalDostApp> createState() => _LegalDostAppState();
}

class _LegalDostAppState extends State<LegalDostApp> {
  late Locale _locale = const Locale('en');

  void _changeLanguage(String languageCode) {
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Legal Dost',
      theme: AppTheme.getTheme(),
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
      ],
      // Add named routes
      routes: {
        '/auth': (context) => const AuthScreen(),
      },
      home: FutureBuilder<bool>(
        future: _checkFirstLaunch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData && snapshot.data == true) {
            return SplashScreen(
              onGetStarted: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('hasSeenSplashScreen', true);
                setState(() {});
              },
            );
          }
          return StreamBuilder(
            stream: AuthService().authStateChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasData) {
                return RoleBasedNavigation(uid: snapshot.data!.uid);
              }
              return const AuthScreen();
            },
          );
        },
      ),
    );
  }

  Future<bool> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('hasSeenSplashScreen') ?? false);
  }
}

class RoleBasedNavigation extends StatelessWidget {
  final String uid;

  const RoleBasedNavigation({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    DatabaseService databaseService = DatabaseService();

    return FutureBuilder(
      future: Future.wait([
        databaseService.getUserRole(uid),
        databaseService.getUserDetails(uid),
        databaseService.getLawyerRegistrationStatus(uid) ?? Future.value(false),
      ]),
      builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        String? role = snapshot.data![0] as String?;
        Map<String, dynamic>? userDetails = snapshot.data![1] as Map<String, dynamic>?;
        bool isLawyerRegistered = snapshot.data![2] as bool? ?? false;

        final onLanguageChange = (String languageCode) {
          _LegalDostAppState? state = context.findAncestorStateOfType<_LegalDostAppState>();
          state?._changeLanguage(languageCode);
        };

        // Check if user has completed profile setup
        bool hasCompletedProfile = userDetails != null && 
                                 userDetails['name'] != null && 
                                 userDetails['name'].toString().isNotEmpty &&
                                 userDetails['role'] != null;

        if (role != null && hasCompletedProfile) {
          if (role == 'user') {
            return MainHomeScreen(
              role: 'user',
              onLanguageChange: onLanguageChange,
            );
          } else if (role == 'lawyer') {
            // For lawyers, also check if they have completed their specific profile
            bool hasLawyerProfile = userDetails['lawyerType'] != null;
            if (hasLawyerProfile) {
              return MainHomeScreen(
                role: 'lawyer',
                onLanguageChange: onLanguageChange,
              );
            } else {
              // Lawyer role exists but profile is incomplete
              return PersonalDetailsScreen(
                onLanguageChange: onLanguageChange,
              );
            }
          }
        }
        
        // If no role or incomplete profile, show profile setup
        return PersonalDetailsScreen(
          onLanguageChange: onLanguageChange,
        );
      },
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final String role;
  final Function(String) onLanguageChange;

  const MainHomeScreen({
    super.key,
    required this.role,
    required this.onLanguageChange,
  });

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  bool _showWelcome = true;
  bool showWelcomeMessage = true; // Added missing variable
  final AuthService _authService = AuthService();
  int _currentIndex = 1; // Home is now the 1st index (index 1)

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showWelcome = false;
        });
      }
    });
    _checkWelcomeMessageStatus(); // Check if welcome message should be shown
  }

  void _checkWelcomeMessageStatus() async {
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

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          role: widget.role,
          onLanguageChange: widget.onLanguageChange,
        ),
      ),
    );
  }

  void _logout() async {
    await _authService.signOut();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.loggedOutSuccessfully)),
    );
  }

  void _contactDeveloper() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.contactDeveloper),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: Abhishek'),
            SizedBox(height: 8),
            Text('Email: aabhishekk920@gmail.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final List<Widget> tiles = [
      FeatureTile(
        title: localizations.legalInformation,
        icon: Icons.book,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LegalInfoScreen()),
          );
        },
      ),
      FeatureTile(
        title: localizations.quizzes,
        icon: Icons.quiz,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QuizScreen()),
          );
        },
      ),
      FeatureTile(
        title: localizations.legalAidUpdates,
        icon: Icons.update,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LegalAidScreen()),
          );
        },
      ),
      FeatureTile(
        title: localizations.fileYourCase,
        icon: Icons.edit_document,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FileCaseScreen()),
          );
        },
      ),
      FeatureTile(
        title: localizations.getLegalSuggestions,
        icon: Icons.lightbulb,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LegalSuggestionScreen()),
          );
        },
      ),
      FeatureTile(
        title: localizations.hireLawyer,
        icon: Icons.person,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HireLawyerScreen()),
          );
        },
      ),
    ];

    // View Profile card for lawyers removed as requested

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.appTitle),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  _navigateToProfile();
                  break;
                case 'language':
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
                            title: const Text('हिन्दी'),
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
                  break;
                case 'logout':
                  _logout();
                  break;
                case 'contact':
                  _contactDeveloper();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.account_circle, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(localizations.profile),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'language',
                child: Row(
                  children: [
                    const Icon(Icons.language, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(localizations.language),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(localizations.logout),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'contact',
                child: Row(
                  children: [
                    const Icon(Icons.email, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(localizations.contactDeveloper),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert, color: Colors.white),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: _showWelcome ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 500),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: tiles,
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: _showWelcome ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 500),
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.teal, width: 3),
                ),
                padding: const EdgeInsets.all(20),
                child: Text(
                  localizations.welcomeMessage,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const FeatureTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.teal),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}