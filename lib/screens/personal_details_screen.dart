import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/database_service.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import '../widgets/custom_widgets.dart';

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
  final _experienceController = TextEditingController();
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

  // Example state/district map (should be replaced with full list)
  final Map<String, List<String>> _stateDistrictMap = {
    'Delhi': ['Central Delhi', 'East Delhi', 'New Delhi', 'North Delhi'],
    'Maharashtra': ['Mumbai', 'Pune', 'Nagpur'],
    'Uttar Pradesh': ['Lucknow', 'Kanpur', 'Varanasi'],
  };

  List<String> get _states => _stateDistrictMap.keys.toList();
  List<String> get _districts => _selectedState != null ? _stateDistrictMap[_selectedState!] ?? [] : [];

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (user.displayName != null) _nameController.text = user.displayName!;
      if (user.email != null) _collegeEmailController.text = user.email!;
    }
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
    _experienceController.dispose();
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
            builder: (context) => HomeScreen(role: 'user', onLanguageChange: widget.onLanguageChange),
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
            'expertise': _expertiseController.text.trim(),
          });
        } else if (_selectedLawyerType == 'student') {
          userData.addAll({
            'lawyerType': 'student',
            'year': _yearController.text.trim(),
            'experience': _experienceController.text.trim(),
            'collegeName': _collegeNameController.text.trim(),
            'expertise': _expertiseController.text.trim(),
            'state': _selectedState,
            'district': _selectedDistrict,
            'collegeEmail': _collegeEmailController.text.trim(),
          });
        }
        await _databaseService.saveUserRole(uid, 'lawyer', name: name);
        await _databaseService.saveLawyerDetails(uid, userData);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('hasCompletedRoleSelection', true);
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (context) => HomeScreen(role: 'lawyer', onLanguageChange: widget.onLanguageChange),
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
                  CustomTextField(
                    label: 'Expertise',
                    controller: _expertiseController,
                    validator: (v) => v == null || v.isEmpty ? 'Expertise required' : null,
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
                    label: 'Experience',
                    controller: _experienceController,
                    validator: (v) => v == null || v.isEmpty ? 'Experience required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'College Name',
                    controller: _collegeNameController,
                    validator: (v) => v == null || v.isEmpty ? 'College name required' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Expertise',
                    controller: _expertiseController,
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