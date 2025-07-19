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

  // Example state/district map (should be replaced with full list)
  final Map<String, List<String>> _stateDistrictMap = {
    "Andhra Pradesh": ["Anantapur", "Chittoor", "East Godavari", "Guntur", "Kadapa", "Krishna", "Kurnool", "Nellore", "Prakasam", "Srikakulam", "Visakhapatnam", "Vizianagaram", "West Godavari"],
    "Arunachal Pradesh": ["Anjaw", "Changlang", "Dibang Valley", "East Kameng", "East Siang", "Kamle", "Kra Daadi", "Kurung Kumey", "Lepa Rada", "Lohit", "Longding", "Lower Dibang Valley", "Lower Siang", "Lower Subansiri", "Namsai", "Pakke Kessang", "Papum Pare", "Shi Yomi", "Siang", "Tawang", "Tirap", "Upper Siang", "Upper Subansiri", "West Kameng", "West Siang"],
    "Assam": ["Baksa", "Barpeta", "Biswanath", "Bongaigaon", "Cachar", "Charaideo", "Chirang", "Darrang", "Dhemaji", "Dhubri", "Dibrugarh", "Dima Hasao", "Goalpara", "Golaghat", "Hailakandi", "Hojai", "Jorhat", "Kamrup", "Kamrup Metropolitan", "Karbi Anglong", "Karimganj", "Kokrajhar", "Lakhimpur", "Majuli", "Morigaon", "Nagaon", "Nalbari", "Sivasagar", "Sonitpur", "South Salmara-Mankachar", "Tinsukia", "Udalguri", "West Karbi Anglong"],
    "Bihar": ["Araria", "Arwal", "Aurangabad", "Banka", "Begusarai", "Bhagalpur", "Bhojpur", "Buxar", "Darbhanga", "East Champaran", "Gaya", "Gopalganj", "Jamui", "Jehanabad", "Kaimur", "Katihar", "Khagaria", "Kishanganj", "Lakhisarai", "Madhepura", "Madhubani", "Munger", "Muzaffarpur", "Nalanda", "Nawada", "Patna", "Purnia", "Rohtas", "Saharsa", "Samastipur", "Saran", "Sheikhpura", "Sheohar", "Sitamarhi", "Siwan", "Supaul", "Vaishali", "West Champaran"],
    "Chhattisgarh": ["Balod", "Baloda Bazar", "Balrampur", "Bastar", "Bemetara", "Bijapur", "Bilaspur", "Dantewada", "Dhamtari", "Durg", "Gariaband", "Gaurela-Pendra-Marwahi", "Janjgir-Champa", "Jashpur", "Kabirdham", "Kanker", "Kondagaon", "Korba", "Koriya", "Mahasamund", "Mungeli", "Narayanpur", "Raigarh", "Raipur", "Rajnandgaon", "Sukma", "Surajpur", "Surguja"],
    "Goa": ["North Goa", "South Goa"],
    "Gujarat": ["Ahmedabad", "Amreli", "Anand", "Aravalli", "Banaskantha", "Bharuch", "Bhavnagar", "Botad", "Chhota Udaipur", "Dahod", "Dang", "Devbhoomi Dwarka", "Gandhinagar", "Gir Somnath", "Jamnagar", "Junagadh", "Kheda", "Kutch", "Mahisagar", "Mehsana", "Morbi", "Narmada", "Navsari", "Panchmahal", "Patan", "Porbandar", "Rajkot", "Sabarkantha", "Surat", "Surendranagar", "Tapi", "Vadodara", "Valsad"],
    "Haryana": ["Ambala", "Bhiwani", "Charkhi Dadri", "Faridabad", "Fatehabad", "Gurugram", "Hisar", "Jhajjar", "Jind", "Kaithal", "Karnal", "Kurukshetra", "Mahendragarh", "Nuh", "Palwal", "Panchkula", "Panipat", "Rewari", "Rohtak", "Sirsa", "Sonipat", "Yamunanagar"],
    "Himachal Pradesh": ["Bilaspur", "Chamba", "Hamirpur", "Kangra", "Kinnaur", "Kullu", "Lahaul and Spiti", "Mandi", "Shimla", "Sirmaur", "Solan", "Una"],
    "Jharkhand": ["Bokaro", "Chatra", "Deoghar", "Dhanbad", "Dumka", "East Singhbhum", "Garhwa", "Giridih", "Godda", "Gumla", "Hazaribagh", "Jamtara", "Khunti", "Koderma", "Latehar", "Lohardaga", "Pakur", "Palamu", "Ramgarh", "Ranchi", "Sahebganj", "Seraikela-Kharsawan", "Simdega", "West Singhbhum"],
    "Karnataka": ["Bagalkot", "Ballari", "Belagavi", "Bengaluru Rural", "Bengaluru Urban", "Bidar", "Chamarajanagar", "Chikballapur", "Chikkamagaluru", "Chitradurga", "Dakshina Kannada", "Davanagere", "Dharwad", "Gadag", "Hassan", "Haveri", "Kalaburagi", "Kodagu", "Kolar", "Koppal", "Mandya", "Mysuru", "Raichur", "Ramanagara", "Shivamogga", "Tumakuru", "Udupi", "Uttara Kannada", "Vijayapura", "Yadgir"],
    "Kerala": ["Alappuzha", "Ernakulam", "Idukki", "Kannur", "Kasaragod", "Kollam", "Kottayam", "Kozhikode", "Malappuram", "Palakkad", "Pathanamthitta", "Thiruvananthapuram", "Thrissur", "Wayanad"],
    "Madhya Pradesh": ["Agar Malwa", "Alirajpur", "Anuppur", "Ashoknagar", "Balaghat", "Barwani", "Betul", "Bhind", "Bhopal", "Burhanpur", "Chhatarpur", "Chhindwara", "Damoh", "Datia", "Dewas", "Dhar", "Dindori", "Guna", "Gwalior", "Harda", "Hoshangabad", "Indore", "Jabalpur", "Jhabua", "Katni", "Khandwa", "Khargone", "Mandla", "Mandsaur", "Morena", "Narsinghpur", "Neemuch", "Niwari", "Panna", "Raisen", "Rajgarh", "Ratlam", "Rewa", "Sagar", "Satna", "Sehore", "Seoni", "Shahdol", "Shajapur", "Sheopur", "Shivpuri", "Sidhi", "Singrauli", "Tikamgarh", "Ujjain", "Umaria", "Vidisha"],
    "Maharashtra": ["Ahmednagar", "Akola", "Amravati", "Aurangabad", "Beed", "Bhandara", "Buldhana", "Chandrapur", "Dhule", "Gadchiroli", "Gondia", "Hingoli", "Jalgaon", "Jalna", "Kolhapur", "Latur", "Mumbai City", "Mumbai Suburban", "Nagpur", "Nanded", "Nandurbar", "Nashik", "Osmanabad", "Palghar", "Parbhani", "Pune", "Raigad", "Ratnagiri", "Sangli", "Satara", "Sindhudurg", "Solapur", "Thane", "Wardha", "Washim", "Yavatmal"],
    "Manipur": ["Bishnupur", "Chandel", "Churachandpur", "Imphal East", "Imphal West", "Jiribam", "Kakching", "Kamjong", "Kangpokpi", "Noney", "Pherzawl", "Senapati", "Tamenglong", "Tengnoupal", "Thoubal", "Ukhrul"],
    "Meghalaya": ["East Garo Hills", "East Jaintia Hills", "East Khasi Hills", "North Garo Hills", "Ri Bhoi", "South Garo Hills", "South West Garo Hills", "South West Khasi Hills", "West Garo Hills", "West Jaintia Hills", "West Khasi Hills"],
    "Mizoram": ["Aizawl", "Champhai", "Hnahthial", "Khawzawl", "Kolasib", "Lawngtlai", "Lunglei", "Mamit", "Saiha", "Saitual", "Serchhip"],
    "Nagaland": ["Chümoukedima", "Dimapur", "Kiphire", "Kohima", "Longleng", "Mokokchung", "Mon", "Niuland", "Peren", "Phek", "Shamator", "Tseminyu", "Tuensang", "Wokha", "Zünheboto"],
    "Odisha": ["Angul", "Balangir", "Balasore", "Bargarh", "Bhadrak", "Boudh", "Cuttack", "Deogarh", "Dhenkanal", "Gajapati", "Ganjam", "Jagatsinghpur", "Jajpur", "Jharsuguda", "Kalahandi", "Kandhamal", "Kendrapara", "Kendujhar", "Khordha", "Koraput", "Malkangiri", "Mayurbhanj", "Nabarangpur", "Nayagarh", "Nuapada", "Puri", "Rayagada", "Sambalpur", "Sonepur", "Sundargarh"],
    "Punjab": ["Amritsar", "Barnala", "Bathinda", "Faridkot", "Fatehgarh Sahib", "Fazilka", "Ferozepur", "Gurdaspur", "Hoshiarpur", "Jalandhar", "Kapurthala", "Ludhiana", "Malerkotla", "Mansa", "Moga", "Mohali", "Muktsar", "Pathankot", "Patiala", "Rupnagar", "Sangrur", "SAS Nagar", "SBS Nagar", "Sri Muktsar Sahib", "Tarn Taran"],
    "Rajasthan": ["Ajmer", "Alwar", "Banswara", "Baran", "Barmer", "Bharatpur", "Bhilwara", "Bikaner", "Bundi", "Chittorgarh", "Churu", "Dausa", "Dholpur", "Dungarpur", "Ganganagar", "Hanumangarh", "Jaipur", "Jaisalmer", "Jalore", "Jhalawar", "Jhunjhunu", "Jodhpur", "Karauli", "Kota", "Nagaur", "Pali", "Pratapgarh", "Rajsamand", "Sawai Madhopur", "Sikar", "Sirohi", "Tonk", "Udaipur"],
    "Sikkim": ["East Sikkim", "North Sikkim", "South Sikkim", "West Sikkim", "Pakyong", "Soreng"],
    "Tamil Nadu": ["Ariyalur", "Chengalpattu", "Chennai", "Coimbatore", "Cuddalore", "Dharmapuri", "Dindigul", "Erode", "Kallakurichi", "Kanchipuram", "Kanyakumari", "Karur", "Krishnagiri", "Madurai", "Mayiladuthurai", "Nagapattinam", "Namakkal", "Nilgiris", "Perambalur", "Pudukkottai", "Ramanathapuram", "Ranipet", "Salem", "Sivaganga", "Tenkasi", "Thanjavur", "Theni", "Thoothukudi", "Tiruchirappalli", "Tirunelveli", "Tirupathur", "Tiruppur", "Tiruvallur", "Tiruvannamalai", "Tiruvarur", "Vellore", "Viluppuram", "Virudhunagar"],
    "Telangana": ["Adilabad", "Bhadradri Kothagudem", "Hyderabad", "Jagtial", "Jangaon", "Jayashankar Bhupalpally", "Jogulamba Gadwal", "Kamareddy", "Karimnagar", "Khammam", "Komaram Bheem", "Mahabubabad", "Mahabubnagar", "Mancherial", "Medak", "Medchal–Malkajgiri", "Mulugu", "Nagarkurnool", "Nalgonda", "Narayanpet", "Nirmal", "Nizamabad", "Peddapalli", "Rajanna Sircilla", "Ranga Reddy", "Sangareddy", "Siddipet", "Suryapet", "Vikarabad", "Wanaparthy", "Warangal Rural", "Warangal Urban", "Yadadri Bhuvanagiri"],
    "Tripura": ["Dhalai", "Gomati", "Khowai", "North Tripura", "Sepahijala", "South Tripura", "Unakoti", "West Tripura"],
    "Uttar Pradesh": ["Agra", "Aligarh", "Ambedkar Nagar", "Amethi", "Amroha", "Auraiya", "Ayodhya", "Azamgarh", "Baghpat", "Bahraich", "Ballia", "Balrampur", "Banda", "Barabanki", "Bareilly", "Basti", "Bhadohi", "Bijnor", "Budaun", "Bulandshahr", "Chandauli", "Chitrakoot", "Deoria", "Etah", "Etawah", "Farrukhabad", "Fatehpur", "Firozabad", "Gautam Buddha Nagar", "Ghaziabad", "Ghazipur", "Gonda", "Gorakhpur", "Hamirpur", "Hapur", "Hardoi", "Hathras", "Jalaun", "Jaunpur", "Jhansi", "Kannauj", "Kanpur Dehat", "Kanpur Nagar", "Kasganj", "Kaushambi", "Kheri", "Kushinagar", "Lalitpur", "Lucknow", "Maharajganj", "Mahoba", "Mainpuri", "Mathura", "Mau", "Meerut", "Mirzapur", "Moradabad", "Muzaffarnagar", "Pilibhit", "Pratapgarh", "Prayagraj", "Raebareli", "Rampur", "Saharanpur", "Sambhal", "Sant Kabir Nagar", "Shahjahanpur", "Shamli", "Shravasti", "Siddharthnagar", "Sitapur", "Sonbhadra", "Sultanpur", "Unnao", "Varanasi"],
    "Uttarakhand": ["Almora", "Bageshwar", "Chamoli", "Champawat", "Dehradun", "Haridwar", "Nainital", "Pauri Garhwal", "Pithoragarh", "Rudraprayag", "Tehri Garhwal", "Udham Singh Nagar", "Uttarkashi"],
    "West Bengal": ["Alipurduar", "Bankura", "Birbhum", "Cooch Behar", "Dakshin Dinajpur", "Darjeeling", "Hooghly", "Howrah", "Jalpaiguri", "Jhargram", "Kalimpong", "Kolkata", "Malda", "Murshidabad", "Nadia", "North 24 Parganas", "Paschim Bardhaman", "Paschim Medinipur", "Purba Bardhaman", "Purba Medinipur", "Purulia", "South 24 Parganas", "Uttar Dinajpur"],
    "Andaman and Nicobar Islands": ["Nicobar", "North and Middle Andaman", "South Andaman"],
    "Chandigarh": ["Chandigarh"],
    "Dadra and Nagar Haveli and Daman and Diu": ["Dadra and Nagar Haveli", "Daman", "Diu"],
    "Delhi": ["Central Delhi", "East Delhi", "New Delhi", "North Delhi", "North East Delhi", "North West Delhi", "Shahdara", "South Delhi", "South East Delhi", "South West Delhi", "West Delhi"],
    "Jammu and Kashmir": ["Anantnag", "Bandipora", "Baramulla", "Budgam", "Doda", "Ganderbal", "Jammu", "Kathua", "Kishtwar", "Kulgam", "Kupwara", "Poonch", "Pulwama", "Rajouri", "Ramban", "Reasi", "Samba", "Shopian", "Srinagar", "Udhampur"],
    "Ladakh": ["Kargil", "Leh"],
    "Lakshadweep": ["Agatti", "Amini", "Andrott", "Bitra", "Chetlat", "Kadmat", "Kalpeni", "Kavaratti", "Kiltan", "Minicoy"],
    "Puducherry": ["Karaikal", "Mahe", "Puducherry", "Yanam"]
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
            'expertise': _selectedExpertise,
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
                  DropdownButtonFormField<String>(
                    value: _selectedExpertise,
                    items: _lawyerExpertiseOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _selectedExpertise = v),
                    decoration: const InputDecoration(labelText: 'Expertise'),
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