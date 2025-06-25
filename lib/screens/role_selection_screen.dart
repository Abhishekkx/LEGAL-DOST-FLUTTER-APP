import 'package:flutter/material.dart';
import 'personal_details_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  final Function(String) onLanguageChange;
  const RoleSelectionScreen({super.key, required this.onLanguageChange});

  @override
  Widget build(BuildContext context) {
    return PersonalDetailsScreen(onLanguageChange: onLanguageChange);
  }
}