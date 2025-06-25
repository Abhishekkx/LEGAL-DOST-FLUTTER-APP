import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:legal_dost/services/database_service.dart';
import 'bottom_nav_bar.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/custom_animation_widgets.dart';

class ProfileScreen extends StatefulWidget {
  final String role;
  final Function(String) onLanguageChange;

  const ProfileScreen({
    super.key,
    required this.role,
    required this.onLanguageChange,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userProfile;
  Map<String, dynamic>? _lawyerProfile;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentIndex = 3;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      String? uid = _authService.getCurrentUserUid();
      if (uid == null) {
        throw Exception('User not authenticated');
      }
      final userProfile = await _databaseService.getUserDetails(uid);
      Map<String, dynamic>? lawyerProfile;
      if (widget.role == 'lawyer') {
        lawyerProfile = await _databaseService.getLawyerProfile(uid);
      }
      setState(() {
        _userProfile = userProfile;
        _lawyerProfile = lawyerProfile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading profile: $e';
        _isLoading = false;
      });
    }
  }

  void _editProfile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.editProfileComingSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: CustomAppBar(
        title: localizations.profile,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _editProfile(context),
          ),
        ],
      ),
      body: _buildMainBody(context, localizations, user),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
      ),
    );
  }

  Widget _buildMainBody(BuildContext context, AppLocalizations localizations, User? user) {
    if (_isLoading) {
      return const HammerLoader(
        message: 'Building your profile...',
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: EmptyStateWidget(
          icon: Icons.error_outline,
          message: 'Error: ${_errorMessage!}',
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.9),
            AppTheme.primaryColor.withOpacity(0.1),
            AppTheme.primaryColor.withOpacity(0.15),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(user),
            const SizedBox(height: 32),
            Row(
              children: [
                const Expanded(child: CustomDivider()),
                const SizedBox(width: 10),
                const Text('Profile Information', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                const Expanded(child: CustomDivider()),
              ],
            ),
            const SizedBox(height: 24),
            _buildProfileDetailsSection(),
            const SizedBox(height: 32),
            Row(
              children: [
                const Expanded(child: CustomDivider()),
                const SizedBox(width: 10),
                const Text('Account', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                const Expanded(child: CustomDivider()),
              ],
            ),
            const SizedBox(height: 24),
            _buildLogoutButton(localizations),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(User? user) {
    final name = _userProfile?['name'] ?? user?.displayName ?? 'User';
    final email = _userProfile?['email'] ?? user?.email ?? 'No email';
    return Column(
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: CustomAvatar(
              imageUrl: user?.photoURL,
              radius: 60,
              name: name,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            email,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[700],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: widget.role == 'lawyer' 
                  ? Colors.blue.withOpacity(0.1) 
                  : AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.role == 'lawyer' 
                    ? Colors.blue.withOpacity(0.3) 
                    : AppTheme.primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.role == 'lawyer' ? Icons.gavel : Icons.person,
                  size: 18,
                  color: widget.role == 'lawyer' ? Colors.blue : AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.role == 'lawyer' 
                      ? AppLocalizations.of(context)!.lawyer 
                      : AppLocalizations.of(context)!.user,
                  style: TextStyle(
                    color: widget.role == 'lawyer' ? Colors.blue : AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ImageProvider _buildProfileImage() {
    if (widget.role == 'lawyer' && _lawyerProfile != null) {
      final imageUrl = _lawyerProfile!['profileImageUrl'];
      if (imageUrl != null) {
        return NetworkImage(imageUrl);
      }
    }
    return const AssetImage('assets/images/default_profile.png');
  }

  Widget _buildProfileDetailsSection() {
    // Define the fields to show for each role
    final Map<String, Map<String, dynamic>> fieldMap = {
      'user': {
        'Age': {'key': 'age', 'icon': Icons.cake, 'color': Colors.deepPurple},
        'Gender': {'key': 'gender', 'icon': Icons.wc, 'color': Colors.pink},
        'Profession': {'key': 'profession', 'icon': Icons.work, 'color': Colors.teal},
        'State': {'key': 'state', 'icon': Icons.map, 'color': Colors.green},
        'District': {'key': 'district', 'icon': Icons.location_city, 'color': Colors.blueGrey},
        'Role': {'key': 'role', 'icon': Icons.verified_user, 'color': Colors.indigo},
      },
      'lawyer': {
        'Lawyer Type': {'key': 'lawyerType', 'icon': Icons.school, 'color': Colors.blueAccent},
        'Bar Council ID': {'key': 'barCouncilId', 'icon': Icons.badge, 'color': Colors.brown},
        'Current Place': {'key': 'currentPlace', 'icon': Icons.place, 'color': Colors.orange},
        'State': {'key': 'state', 'icon': Icons.map, 'color': Colors.green},
        'District': {'key': 'district', 'icon': Icons.location_city, 'color': Colors.blueGrey},
        'Court': {'key': 'court', 'icon': Icons.account_balance, 'color': Colors.deepOrange},
        'Expertise': {'key': 'expertise', 'icon': Icons.gavel, 'color': Colors.blue},
        'Year': {'key': 'year', 'icon': Icons.calendar_today, 'color': Colors.purple},
        'Experience': {'key': 'experience', 'icon': Icons.timeline, 'color': Colors.teal},
        'College Name': {'key': 'collegeName', 'icon': Icons.school, 'color': Colors.blueAccent},
        'College Email': {'key': 'collegeEmail', 'icon': Icons.email, 'color': Colors.redAccent},
      }
    };

    List<Widget> infoItems = [];

    // Always show user fields
    if (_userProfile != null) {
      fieldMap['user']!.forEach((label, meta) {
        final value = _userProfile![meta['key']]?.toString();
        if (value != null && value.isNotEmpty && value != 'null') {
          infoItems.add(_buildInfoItem(label, value, meta['icon'], meta['color']));
        }
      });
    }

    // If lawyer, show lawyer-specific fields
    if (widget.role == 'lawyer' && _lawyerProfile != null) {
      fieldMap['lawyer']!.forEach((label, meta) {
        final value = _lawyerProfile![meta['key']]?.toString();
        if (value != null && value.isNotEmpty && value != 'null') {
          infoItems.add(_buildInfoItem(label, value, meta['icon'], meta['color']));
        }
      });
    }

    if (infoItems.isEmpty) {
      infoItems.add(_buildInfoItem('No profile data available', '', Icons.info, Colors.grey));
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: infoItems,
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(AppLocalizations localizations) {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            onPressed: () => _showLogoutConfirmation(context),
            text: localizations.logout,
            buttonType: ButtonType.secondary,
            isFullWidth: true,
          ),
        ),
      ],
    );
  }
  
  void _showLogoutConfirmation(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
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
                onPressed: () {
                  Navigator.pop(context);
                  _authService.signOut();
                },
                text: localizations.logout,
                buttonType: ButtonType.secondary,
                isFullWidth: true,
              ),
            ],
          ),
    );
  }
}