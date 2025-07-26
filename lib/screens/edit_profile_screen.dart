import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:legal_dost/services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/custom_animation_widgets.dart';
import '../utils/location_data.dart';

class EditProfileScreen extends StatefulWidget {
  final String role;
  final Map<String, dynamic>? userProfile;
  final Map<String, dynamic>? lawyerProfile;
  final Function(String) onLanguageChange;

  const EditProfileScreen({
    super.key,
    required this.role,
    this.userProfile,
    this.lawyerProfile,
    required this.onLanguageChange,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();
  
  // Controllers for form fields
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _professionController = TextEditingController();
  final _ageController = TextEditingController();
  final _barCouncilIdController = TextEditingController();
  final _currentPlaceController = TextEditingController();
  final _courtController = TextEditingController();
  final _collegeNameController = TextEditingController();
  final _experienceController = TextEditingController();
  final _yearController = TextEditingController();
  final _collegeEmailController = TextEditingController();
  
  String? _selectedGender;
  String? _selectedExpertise;
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedLawyerType;
  
  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _genders = ['Male', 'Female', 'Other'];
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

  List<String> get _states => LocationData.states;
  List<String> get _districts => LocationData.getDistricts(_selectedState);

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    if (widget.userProfile != null) {
      _nameController.text = widget.userProfile!['name'] ?? '';
      _professionController.text = widget.userProfile!['profession'] ?? '';
      _ageController.text = widget.userProfile!['age']?.toString() ?? '';
      _selectedGender = widget.userProfile!['gender'];
      _selectedState = widget.userProfile!['state'];
      _selectedDistrict = widget.userProfile!['district'];
      _selectedLawyerType = widget.userProfile!['lawyerType'];
      _bioController.text = widget.userProfile!['bio'] ?? '';
      _barCouncilIdController.text = widget.userProfile!['barCouncilId'] ?? '';
      _currentPlaceController.text = widget.userProfile!['currentPlace'] ?? '';
      _courtController.text = widget.userProfile!['court'] ?? '';
      _selectedExpertise = widget.userProfile!['expertise'];
      _collegeNameController.text = widget.userProfile!['collegeName'] ?? '';
      _experienceController.text = widget.userProfile!['experience'] ?? '';
      _yearController.text = widget.userProfile!['year'] ?? '';
      _collegeEmailController.text = widget.userProfile!['collegeEmail'] ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    _ageController.dispose();
    _barCouncilIdController.dispose();
    _currentPlaceController.dispose();
    _courtController.dispose();
    _collegeNameController.dispose();
    _experienceController.dispose();
    _yearController.dispose();
    _collegeEmailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      final uid = user.uid;
      final email = user.email;
      
      // Prepare user data
      final Map<String, dynamic> userData = {
        'name': _nameController.text.trim(),
        'email': email,
        'age': _ageController.text.trim(),
        'gender': _selectedGender,
        'profession': _professionController.text.trim(),
        'role': widget.role,
        'state': _selectedState,
        'district': _selectedDistrict,
        'updatedAt': DateTime.now(),
      };

      // Add bio only for lawyers
      if (widget.role == 'lawyer') {
        userData['bio'] = _bioController.text.trim();
      }

      // Add lawyer-specific fields
      if (widget.role == 'lawyer') {
        if (_selectedLawyerType == 'working') {
          userData.addAll({
            'lawyerType': 'working',
            'barCouncilId': _barCouncilIdController.text.trim(),
            'currentPlace': _currentPlaceController.text.trim(),
            'court': _courtController.text.trim(),
            'expertise': _selectedExpertise,
          });
        } else if (_selectedLawyerType == 'student') {
          userData.addAll({
            'lawyerType': 'student',
            'year': _yearController.text.trim(),
            'experience': _experienceController.text.trim(),
            'collegeName': _collegeNameController.text.trim(),
            'expertise': _selectedExpertise,
            'collegeEmail': _collegeEmailController.text.trim(),
          });
        }
        
        // Save to lawyers collection as well
        await _databaseService.saveLawyerDetails(uid, userData);
      }

      // Save to users collection
      await _databaseService.saveUserDetails(uid, userData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Edit Profile',
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionTitle('Basic Information'),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Name',
                controller: _nameController,
                validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Age',
                controller: _ageController,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Age is required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedGender,
                items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => _selectedGender = v),
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'Gender is required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Profession',
                controller: _professionController,
                validator: (v) => v == null || v.isEmpty ? 'Profession is required' : null,
              ),
              const SizedBox(height: 16),
              
              // Location Section
              _buildSectionTitle('Location'),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedState,
                items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() {
                  _selectedState = v;
                  _selectedDistrict = null;
                }),
                decoration: const InputDecoration(
                  labelText: 'State',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'State is required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (v) => setState(() => _selectedDistrict = v),
                decoration: const InputDecoration(
                  labelText: 'District',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'District is required' : null,
              ),
              const SizedBox(height: 16),
              
              // Bio Section - Only for lawyers
              if (widget.role == 'lawyer') ...[
                _buildSectionTitle('Bio'),
                const SizedBox(height: 16),
                
                CustomTextField(
                  label: 'Bio',
                  controller: _bioController,
                  maxLines: 4,
                  hint: 'Tell us about your legal experience, achievements, and specializations...',
                  validator: (v) => v == null || v.isEmpty ? 'Bio is required' : null,
                ),
                const SizedBox(height: 24),
              ],
              
              // Lawyer-specific fields
              if (widget.role == 'lawyer') ...[
                _buildSectionTitle('Professional Information'),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<String>(
                  value: _selectedLawyerType,
                  items: const [
                    DropdownMenuItem(value: 'working', child: Text('Working Lawyer')),
                    DropdownMenuItem(value: 'student', child: Text('Law Student')),
                  ],
                  onChanged: (v) => setState(() => _selectedLawyerType = v),
                  decoration: const InputDecoration(
                    labelText: 'Lawyer Type',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null ? 'Please select lawyer type' : null,
                ),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<String>(
                  value: _selectedExpertise,
                  items: _lawyerExpertiseOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _selectedExpertise = v),
                  decoration: const InputDecoration(
                    labelText: 'Expertise',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null ? 'Expertise is required' : null,
                ),
                const SizedBox(height: 16),
                
                if (_selectedLawyerType == 'working') ...[
                  CustomTextField(
                    label: 'Bar Council ID',
                    controller: _barCouncilIdController,
                    validator: (v) => v == null || v.isEmpty ? 'Bar Council ID is required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Current Place',
                    controller: _currentPlaceController,
                    validator: (v) => v == null || v.isEmpty ? 'Current place is required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Court',
                    controller: _courtController,
                    validator: (v) => v == null || v.isEmpty ? 'Court is required' : null,
                  ),
                  const SizedBox(height: 16),
                ],
                
                if (_selectedLawyerType == 'student') ...[
                  DropdownButtonFormField<String>(
                    value: _yearController.text.isNotEmpty ? _yearController.text : null,
                    items: _years.map((y) => DropdownMenuItem(value: y, child: Text('Year $y'))).toList(),
                    onChanged: (v) => setState(() => _yearController.text = v ?? ''),
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null ? 'Year is required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'College Name',
                    controller: _collegeNameController,
                    validator: (v) => v == null || v.isEmpty ? 'College name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'College Email',
                    controller: _collegeEmailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => v == null || v.isEmpty ? 'College email is required' : null,
                  ),
                  const SizedBox(height: 16),
                ],
              ],
              
              // Error message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              
              // Save button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Save Changes',
                  onPressed: _isLoading ? null : _saveProfile,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryColor,
      ),
    );
  }
}