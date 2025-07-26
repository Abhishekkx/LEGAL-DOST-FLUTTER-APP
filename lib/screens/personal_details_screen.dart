import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/database_service.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart';
import '../widgets/custom_widgets.dart';
import '../utils/location_data.dart';

class PersonalDetailsScreen extends StatefulWidget {
  final Function(String) onLanguageChange;
  const PersonalDetailsScreen({super.key, required this.onLanguageChange});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _professionController = TextEditingController();
  final _barCouncilIdController = TextEditingController();
  final _currentPlaceController = TextEditingController();
  final _courtController = TextEditingController();
  final _expertiseController = TextEditingController();
  final _collegeNameController = TextEditingController();
  final _collegeEmailController = TextEditingController();
  final _bioController = TextEditingController();
  final _yearController = TextEditingController();

  String? _selectedGender;
  String? _selectedRole;
  String? _selectedLawyerType; // 'working' or 'student'
  String? _selectedState;
  String? _selectedDistrict;
  bool _isLoading = false;
  String? _errorMessage;

  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _roles = ['user', 'lawyer'];
  final List<String> _lawyerTypes = ['working', 'student'];
  final List<String> _years = ['1', '2', '3', '4', '5'];
  final List<String> _lawyerExpertiseOptions = [
    'Family Law',
    'Criminal Law',
    'Corporate Law',
    'Property Law',
    'Labour Law',
    'Civil Law',
    'Tax Law',
    'Intellectual Property Law',
    'Consumer Law',
    'Cyber Law',
    'Banking & Finance Law',
    'Environmental Law',
    'Immigration Law',
    'Insurance Law',
    'Media & Entertainment Law',
    'Other',
  ];
  String? _selectedExpertise;



  List<String> get _states => LocationData.states;
  List<String> get _districts => LocationData.getDistricts(_selectedState);

  @override
  void initState() {
    super.initState();
    _loadExistingUserData();
  }

  Future<void> _loadExistingUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Load existing user data if available
      try {
        final userDetails = await _databaseService.getUserDetails(user.uid);
        if (userDetails != null) {
          // Check if user already has a complete profile
          bool hasCompleteProfile = _hasCompleteProfile(userDetails);
          
          if (hasCompleteProfile) {
            // User already has complete profile, navigate to home screen
            String role = userDetails['role'] ?? 'user';
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MainHomeScreen(
                    role: role,
                    onLanguageChange: widget.onLanguageChange,
                  ),
                ),
              );
            }
            return;
          }
          
          // Load existing data into form fields
          setState(() {
            _nameController.text = userDetails['name'] ?? user.displayName ?? '';
            _ageController.text = userDetails['age']?.toString() ?? '';
            _professionController.text = userDetails['profession'] ?? '';
            _selectedGender = userDetails['gender'];
            _selectedRole = userDetails['role'];
            _selectedLawyerType = userDetails['lawyerType'];
            _selectedState = userDetails['state'];
            _selectedDistrict = userDetails['district'];
            _barCouncilIdController.text = userDetails['barCouncilId'] ?? '';
            _currentPlaceController.text = userDetails['currentPlace'] ?? '';
            _courtController.text = userDetails['court'] ?? '';
            _expertiseController.text = userDetails['expertise'] ?? '';
            _selectedExpertise = userDetails['expertise'];
            _collegeNameController.text = userDetails['collegeName'] ?? '';
            _bioController.text = userDetails['bio'] ?? '';
            _yearController.text = userDetails['year'] ?? '';
            _collegeEmailController.text = userDetails['collegeEmail'] ?? user.email ?? '';
          });
        } else {
          // Set default values from Firebase Auth
          if (user.displayName != null) _nameController.text = user.displayName!;
          if (user.email != null) _collegeEmailController.text = user.email!;
        }
      } catch (e) {
        print('Error loading existing user data: $e');
        // Fallback to Firebase Auth data
        if (user.displayName != null) _nameController.text = user.displayName!;
        if (user.email != null) _collegeEmailController.text = user.email!;
      }
    }
  }

  bool _hasCompleteProfile(Map<String, dynamic> userDetails) {
    // Check basic required fields
    if (userDetails['name'] == null || userDetails['name'].toString().isEmpty) return false;
    if (userDetails['role'] == null) return false;
    if (userDetails['age'] == null || userDetails['age'].toString().isEmpty) return false;
    if (userDetails['gender'] == null) return false;
    if (userDetails['profession'] == null || userDetails['profession'].toString().isEmpty) return false;
    
    // If user role, basic profile is complete
    if (userDetails['role'] == 'user') return true;
    
    // If lawyer, check lawyer-specific fields
    if (userDetails['role'] == 'lawyer') {
      if (userDetails['lawyerType'] == null) return false;
      if (userDetails['state'] == null) return false;
      if (userDetails['district'] == null) return false;
      if (userDetails['expertise'] == null || userDetails['expertise'].toString().isEmpty) return false;
      
      if (userDetails['lawyerType'] == 'working') {
        if (userDetails['barCouncilId'] == null || userDetails['barCouncilId'].toString().isEmpty) return false;
        if (userDetails['currentPlace'] == null || userDetails['currentPlace'].toString().isEmpty) return false;
        if (userDetails['court'] == null || userDetails['court'].toString().isEmpty) return false;
        if (userDetails['bio'] == null || userDetails['bio'].toString().isEmpty) return false;
      } else if (userDetails['lawyerType'] == 'student') {
        if (userDetails['year'] == null || userDetails['year'].toString().isEmpty) return false;
        if (userDetails['bio'] == null || userDetails['bio'].toString().isEmpty) return false;
        if (userDetails['collegeName'] == null || userDetails['collegeName'].toString().isEmpty) return false;
        if (userDetails['collegeEmail'] == null || userDetails['collegeEmail'].toString().isEmpty) return false;
      }
      
      return true;
    }
    
    return false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _professionController.dispose();
    _barCouncilIdController.dispose();
    _currentPlaceController.dispose();
    _courtController.dispose();
    _expertiseController.dispose();
    _collegeNameController.dispose();
    _collegeEmailController.dispose();
    _bioController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');
      final uid = user.uid;
      final email = user.email;
      final name = _nameController.text.trim();
      final age = _ageController.text.trim();
      final gender = _selectedGender;
      final profession = _professionController.text.trim();
      final role = _selectedRole;
      final Map<String, dynamic> userData = {
        'name': name,
        'email': email,
        'age': age,
        'gender': gender,
        'profession': profession,
        'role': role,
        'createdAt': DateTime.now(),
      };
      if (role == 'user') {
        await _databaseService.saveUserRole(uid, 'user', name: name);
        await _databaseService.saveUserDetails(uid, userData);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('hasCompletedRoleSelection', true);
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (context) => MainHomeScreen(role: 'user', onLanguageChange: widget.onLanguageChange),
          ));
        }
      } else if (role == 'lawyer') {
        if (_selectedLawyerType == 'working') {
          userData.addAll({
            'lawyerType': 'working',
            'barCouncilId': _barCouncilIdController.text.trim(),
            'currentPlace': _currentPlaceController.text.trim(),
            'state': _selectedState,
            'district': _selectedDistrict,
            'court': _courtController.text.trim(),
            'expertise': _selectedExpertise,
            'bio': _bioController.text.trim(),
          });
        } else if (_selectedLawyerType == 'student') {
          userData.addAll({
            'lawyerType': 'student',
            'year': _yearController.text.trim(),
            'bio': _bioController.text.trim(),
            'collegeName': _collegeNameController.text.trim(),
            'expertise': _selectedExpertise,
            'state': _selectedState,
            'district': _selectedDistrict,
            'collegeEmail': _collegeEmailController.text.trim(),
          });
        }
        await _databaseService.saveUserRole(uid, 'lawyer', name: name);
        await _databaseService.saveLawyerDetails(uid, userData);
        await _databaseService.saveLawyerRegistrationStatus(uid, true); // Mark lawyer as registered
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('hasCompletedRoleSelection', true);
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (context) => MainHomeScreen(role: 'lawyer', onLanguageChange: widget.onLanguageChange),
          ));
        }
      }
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CustomAppBar(title: 'Personal Details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Name',
                controller: _nameController,
                validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Email',
                controller: TextEditingController(text: FirebaseAuth.instance.currentUser?.email ?? ''),
                enabled: false,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Age',
                controller: _ageController,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Age required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => _selectedGender = v),
                decoration: const InputDecoration(labelText: 'Gender'),
                validator: (v) => v == null ? 'Gender required' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Profession',
                controller: _professionController,
                validator: (v) => v == null || v.isEmpty ? 'Profession required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r == 'user' ? 'User' : 'Lawyer/Law Student'))).toList(),
                onChanged: (v) => setState(() { _selectedRole = v; _selectedLawyerType = null; }),
                decoration: const InputDecoration(labelText: 'Role'),
                validator: (v) => v == null ? 'Role required' : null,
              ),
              if (_selectedRole == 'lawyer') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedLawyerType,
                  items: _lawyerTypes.map((t) => DropdownMenuItem(value: t, child: Text(t == 'working' ? 'Working Lawyer' : 'Law Student'))).toList(),
                  onChanged: (v) => setState(() => _selectedLawyerType = v),
                  decoration: const InputDecoration(labelText: 'Lawyer Type'),
                  validator: (v) => v == null ? 'Please select type' : null,
                ),
                if (_selectedLawyerType == 'working') ...[
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Bar Council ID',
                    controller: _barCouncilIdController,
                    validator: (v) => v == null || v.isEmpty ? 'Bar Council ID required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Current Place',
                    controller: _currentPlaceController,
                    validator: (v) => v == null || v.isEmpty ? 'Current place required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedState,
                    items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() { _selectedState = v; _selectedDistrict = null; }),
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) => v == null ? 'State required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedDistrict,
                    items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) => setState(() => _selectedDistrict = v),
                    decoration: const InputDecoration(labelText: 'District'),
                    validator: (v) => v == null ? 'District required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Court',
                    controller: _courtController,
                    validator: (v) => v == null || v.isEmpty ? 'Court required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedExpertise,
                    items: _lawyerExpertiseOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _selectedExpertise = v),
                    decoration: const InputDecoration(labelText: 'Expertise'),
                    validator: (v) => v == null || v.isEmpty ? 'Expertise required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 3,
                    validator: (v) => v == null || v.isEmpty ? 'Bio required' : null,
                    hint: 'Tell us about your legal experience, achievements, and specializations...',
                  ),
                ],
                if (_selectedLawyerType == 'student') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _yearController.text.isNotEmpty ? _yearController.text : null,
                    items: _years.map((y) => DropdownMenuItem(value: y, child: Text('Year $y'))).toList(),
                    onChanged: (v) => setState(() => _yearController.text = v ?? ''),
                    decoration: const InputDecoration(labelText: 'Year'),
                    validator: (v) => v == null ? 'Year required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 3,
                    validator: (v) => v == null || v.isEmpty ? 'Bio required' : null,
                    hint: 'Tell us about your academic achievements, internships, and legal interests...',
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'College Name',
                    controller: _collegeNameController,
                    validator: (v) => v == null || v.isEmpty ? 'College name required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedExpertise,
                    items: _lawyerExpertiseOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _selectedExpertise = v),
                    decoration: const InputDecoration(labelText: 'Expertise'),
                    validator: (v) => v == null || v.isEmpty ? 'Expertise required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedState,
                    items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() { _selectedState = v; _selectedDistrict = null; }),
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) => v == null ? 'State required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedDistrict,
                    items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) => setState(() => _selectedDistrict = v),
                    decoration: const InputDecoration(labelText: 'District'),
                    validator: (v) => v == null ? 'District required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'College Email ID',
                    controller: _collegeEmailController,
                    validator: (v) => v == null || v.isEmpty ? 'College email required' : null,
                  ),
                ],
              ],
              const SizedBox(height: 24),
              if (_errorMessage != null)
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Continue',
                  onPressed: _isLoading ? null : () => _submit(),
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 