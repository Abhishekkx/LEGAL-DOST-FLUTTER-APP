import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:legal_dost/services/database_service.dart';
import 'bottom_nav_bar.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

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
  Map<String, dynamic>? _lawyerProfile;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentIndex = 2;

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

      if (widget.role == 'lawyer') {
        final profile = await _databaseService.getLawyerProfile(uid);
        setState(() {
          _lawyerProfile = profile;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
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
      return const Center(child: LoadingIndicator());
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
            AppTheme.primaryColor.withOpacity(0.05),
          ],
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
            _buildLawyerSection(localizations),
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
              name: user?.displayName ?? 'User',
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            _buildDisplayName(user),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _buildEmailText(user),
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

  String _buildDisplayName(User? user) {
    if (widget.role == 'lawyer' && _lawyerProfile != null) {
      return _lawyerProfile!['name'] ?? 'Unknown';
    }
    return user?.displayName ?? 'User';
  }

  String _buildEmailText(User? user) {
    return user?.email ?? 'No email';
  }

  Widget _buildLawyerSection(AppLocalizations localizations) {
    if (widget.role != 'lawyer' || _lawyerProfile == null) {
      return CustomCard(
        child: _buildInfoItem(
          localizations.accountType,
          localizations.user,
          Icons.person,
          AppTheme.primaryColor,
        ),
      );
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoItem(
            localizations.experience,
            _buildExperienceText(),
            Icons.work,
            Colors.orange,
          ),
          const CustomDivider(),
          _buildInfoItem(
            localizations.expertise,
            _lawyerProfile!['expertise'] ?? 'N/A',
            Icons.gavel,
            Colors.blue,
          ),
          const CustomDivider(),
          _buildInfoItem(
            localizations.location,
            _buildLocationText(),
            Icons.location_on,
            Colors.green,
          ),
          const CustomDivider(),
          _buildInfoItem(
            localizations.bio,
            _lawyerProfile!['bio'] ?? localizations.noBioAvailable,
            Icons.info,
            Colors.purple,
          ),
        ],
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

  String _buildExperienceText() {
    if (_lawyerProfile != null) {
      final experience = _lawyerProfile!['experience'];
      if (experience != null) {
        return experience.toString();
      }
    }
    return 'N/A';
  }

  String _buildLocationText() {
    if (_lawyerProfile != null) {
      final state = _lawyerProfile!['state'] ?? 'N/A';
      final district = _lawyerProfile!['district'] ?? 'N/A';
      return '$state, $district';
    }
    return 'N/A, N/A';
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