import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback onGetStarted;

  const SplashScreen({super.key, required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.scaffoldBackgroundColor,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.primaryLightColor.withOpacity(0.1),
                    AppTheme.scaffoldBackgroundColor,
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top section with background image, title, and subtitle
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Background image with shadow and rounded corners
                          Container(
                            width: double.infinity,
                            height: screenHeight * 0.4, // 40% of screen height
                            margin: EdgeInsets.symmetric(
                              horizontal: constraints.maxWidth > 480 ? 16.0 : 8.0,
                              vertical: 16.0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16.0),
                              child: Image.asset(
                                'assets/images/splash_bg.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          
                          // App logo or icon (optional)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Image.asset(
                              'assets/app_icon/app_icon.png',
                              height: 80,
                              width: 80,
                            ),
                          ),
                          
                          // Title with custom styling
                          Padding(
                            padding: const EdgeInsets.only(top: 24.0, bottom: 12.0),
                            child: Text(
                              localizations.welcomeMessage,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                                fontFamily: 'NotoSans',
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          
                          // Subtitle with custom styling
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                            child: Text(
                              localizations.appSubtitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: AppTheme.textSecondaryColor,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          
                          // Features section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                            child: Column(
                              children: [
                                _buildFeatureItem(Icons.gavel, 'Legal Assistance'),
                                _buildFeatureItem(Icons.people, 'Connect with Lawyers'),
                                _buildFeatureItem(Icons.quiz, 'Legal Knowledge'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Bottom section with "Get Started" button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                    child: CustomButton(
                      text: localizations.getStarted,
                      onPressed: onGetStarted,
                      isFullWidth: true,
                      height: 56,
                      icon: Icons.arrow_forward,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}