import 'package:flutter/material.dart';

class AppTheme {
  // Primary and accent colors
  static const Color primaryColor = Color(0xFF1B365D); // Deep Navy Blue - Trust and authority
  static const Color primaryLightColor = Color(0xFF2C4A7A); // Lighter navy blue
  static const Color primaryDarkColor = Color(0xFF0F2440); // Darker navy blue
  static const Color accentColor = Color(0xFFF59E0B); // Warm Gold/Amber - Premium and accessible
  
  // Secondary colors
  static const Color secondaryColor = Color(0xFF10B981); // Soft Teal - Modern and calming
  static const Color secondaryLightColor = Color(0xFF34D399); // Light teal
  static const Color secondaryDarkColor = Color(0xFF059669); // Dark teal
  
  // Background colors
  static const Color scaffoldBackgroundColor = Color(0xFFFAFBFC); // Off-white with subtle warm undertones
  static const Color cardColor = Colors.white; // Pure white for cards
  static const Color dividerColor = Color(0xFFE5E7EB); // Light divider
  
  // Text colors
  static const Color textPrimaryColor = Color(0xFF374151); // Charcoal for readability
  static const Color textSecondaryColor = Color(0xFF6B7280); // Medium gray text
  static const Color textLightColor = Color(0xFF9CA3AF); // Light text
  
  // Status colors
  static const Color successColor = Color(0xFF28A745); // Green
  static const Color errorColor = Color(0xFFDC3545); // Red
  static const Color warningColor = Color(0xFFFFC107); // Yellow
  static const Color infoColor = Color(0xFF17A2B8); // Teal
  
  // Button styles
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryDarkColor,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    elevation: 0,
    textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
  );
  
  static ButtonStyle secondaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: secondaryColor,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    elevation: 0,
    textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
  );
  
  static ButtonStyle outlinedButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: primaryDarkColor,
    side: const BorderSide(color: primaryDarkColor, width: 2),
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
  );
  
  // Card styles
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(8),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.08),
        blurRadius: 12,
        offset: const Offset(0, 4),
        spreadRadius: 1,
      ),
    ],
  );
  
  // Input decoration
  static InputDecoration inputDecoration(String label, {String? hint, Widget? prefixIcon, Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: textSecondaryColor, fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(color: textLightColor, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dividerColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryDarkColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
    );
  }
  
  // App bar theme
  static AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: primaryColor,
    elevation: 0,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
      fontFamily: 'SF Pro Display',
    ),
    centerTitle: true,
    iconTheme: const IconThemeData(color: Colors.white),
    actionsIconTheme: const IconThemeData(
      color: Colors.white,
    ),
  );
  
  // Text themes
  static TextTheme textTheme = const TextTheme(
    displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textPrimaryColor, fontFamily: 'SF Pro Display'),
    displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textPrimaryColor, fontFamily: 'SF Pro Display'),
    displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textPrimaryColor, fontFamily: 'SF Pro Display'),
    headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimaryColor, fontFamily: 'SF Pro Display'),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimaryColor, fontFamily: 'SF Pro Display'),
    bodyLarge: TextStyle(fontSize: 16, color: textPrimaryColor, fontFamily: 'SF Pro Text', height: 1.5, letterSpacing: 0.2),
    bodyMedium: TextStyle(fontSize: 14, color: textPrimaryColor, fontFamily: 'SF Pro Text', height: 1.5, letterSpacing: 0.1),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor, fontFamily: 'SF Pro Text', letterSpacing: 0.5),
  );
  
  // Bottom navigation bar theme
  static BottomNavigationBarThemeData bottomNavBarTheme = BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: primaryColor,
    unselectedItemColor: textSecondaryColor,
    selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'SF Pro Text', letterSpacing: 0.2),
    unselectedLabelStyle: const TextStyle(fontSize: 12, fontFamily: 'SF Pro Text'),
    elevation: 8,
    type: BottomNavigationBarType.fixed,
  );
  
  // Page transitions
  static PageTransitionsTheme pageTransitionsTheme = const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  );
  
  // Get the complete theme data
  static ThemeData getTheme() {
    return ThemeData(
      primaryColor: primaryColor,
      primaryColorLight: primaryLightColor,
      primaryColorDark: primaryDarkColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: cardColor,
        background: scaffoldBackgroundColor,
        error: errorColor,
      ),
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      cardColor: cardColor,
      dividerColor: dividerColor,
      appBarTheme: appBarTheme,
      textTheme: textTheme,
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        buttonColor: primaryColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedButtonStyle),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
      ),
      bottomNavigationBarTheme: bottomNavBarTheme,
      pageTransitionsTheme: pageTransitionsTheme,
      fontFamily: 'NotoSans',
      useMaterial3: true,
    );
  }
}