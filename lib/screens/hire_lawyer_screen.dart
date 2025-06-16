import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../theme/page_transitions.dart';
import 'chat_screen.dart';

class HireLawyerScreen extends StatefulWidget {
  const HireLawyerScreen({super.key});

  @override
  State<HireLawyerScreen> createState() => _HireLawyerScreenState();
}

class _HireLawyerScreenState extends State<HireLawyerScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedExpertise;
  String? _selectedState;
  String? _selectedDistrict;
  bool _searchByDistrict = false;

  List<String> _expertiseOptions = [
    'Family Law',
    'Criminal Law',
    'Corporate Law',
    'Property Law',
    'Labour Law',
    'Civil Law',
    'Tax Law',
    'Other',
  ];

  Map<String, List<String>> _stateDistrictMap = {
    'Andhra Pradesh': [
      'Alluri Sitarama Raju', 'Anakapalle', 'Ananthapuramu', 'Annamayya',
      'Bapatla', 'Chittoor', 'East Godavari', 'Eluru',
      'Guntur', 'YSR Kadapa (Cuddapah)', 'Kakinada', 'Krishna',
      'Konaseema', 'Kurnool', 'Parvathipuram Manyam', 'Nandyal',
      'NTR', 'Palnadu', 'Prakasam', 'Nellore',
      'Tirupati', 'Sri Sathya Sai', 'Srikakulam', 'Visakhapatnam',
      'Vizianagaram', 'West Godavari'
    ],
    'Arunachal Pradesh': [
      'Anjaw', 'Changlang', 'Dibang Valley', 'East Kameng', 'East Siangl',
      'Kamle', 'Kra Daadi', 'Kurung Kumey', 'Lepa Rada', 'Lohit',
      'Longdling', 'Lower Dibang Valley', 'Lower Siang', 'Lower Subansiri', 'Namsai',
      'Pakke Kessang', 'Papum Pare', 'Shi Yomi', 'Siang', 'Tawang',
      'Tirap', 'Upper Siang', 'Upper Subansiri', 'West Kameng', 'West Siang',
      'Capital Complex Itanagar'
    ],
    'Assam': [
      'Baksa', 'Barpeta', 'Biswanath', 'Bongaigaon', 'Cachar', 'Charaideo',
      'Chirang', 'Darrang', 'Dhemaji', 'Dhubri', 'Dibrugarh', 'Dima Hasao (North Cachar Hills)',
      'Goalpara', 'Golaghat', 'Hailakandi', 'Hojai', 'Jorhat', 'Kamrup',
      'Kamrup Metropolitan', 'Karbi Anglong', 'Karimaganj', 'Kokrajhar', 'Lakhimpur', 'Majuli',
      'Morigaon', 'Nagaon', 'Nalbari', 'Sivasagar', 'Sonitpur', 'South Salamara Mankachar',
      'Tinsukia', 'Udakguri', 'West Karbi Anglong', 'Bajali', 'Tamulpur'
    ],
    'Bihar': [
      'Araria', 'Arwal', 'Aurangabad', 'Banka', 'Begusarai', 'Bhagalpur',
      'Bhojpur', 'Buxar', 'Darbhanga', 'East Champaran (Motihari', 'Gaya', 'Gopalganj',
      'Jamui', 'Jehanabad', 'Kaimur (Bhabua)', 'Katihar', 'Khagaria', 'Kishanganj',
      'Lakhisarai', 'Madhepura', 'Madhubani', 'Munger (Monghyr)', 'Muzaffarpur', 'Nalanda',
      'Nawada', 'Patna', 'Purnia (Purnea)', 'Rohtas', 'Saharasa', 'Samastipur',
      'Saran', 'Sheikhpura', 'Sheohar', 'Sitamarhi', 'Siwan', 'Supaul',
      'Vaishali', 'West Champaran'
    ],
    'Chhattisgarh': [
      'Balod', 'Baloda Bazar', 'Balrampur', 'Bastar', 'Bemetara', 'Bijapur',
      'Bilaspur', 'Dantewada (South Bastar)', 'Dhamtari', 'Durg', 'Gariyaband', 'Janjigir-Champa',
      'Jashpur', 'Kabirdham (Kawardha)', 'Kanker (North Bastar)', 'Kondagaon', 'Korba', 'Korea (Koriya)',
      'Mahasamund', 'Mungeli', 'Narayanpur', 'Raigarh', 'Raipur', 'Rajnandgaon',
      'Sukma', 'Surajpur', 'Surguja', 'Gaurela-Pendra-Marwahi', 'Khairagarh-Chhuikhadan-Gandai', 'Manendragarh-Chirmiri-Bharatpur',
      'Mohla-Manpur-Chowki', 'Sarangarh-Bilaigarh', 'Shakti'
    ],
    'Goa': [
      'North Goa', 'South Goa'
    ],
    'Gujarat': [
      'Ahmedabad', 'Amreli', 'Anand', 'Arvalli', 'Banaskantha (Palanpur)',
      'Bharuch', 'Bhavnagar', 'Botad', 'Chhota Udepur', 'Dahod',
      'Dangs (Ahwa)', 'Devbhoomi Dwarka', 'Gandhinagar', 'Gir Somnath', 'Jamnagar',
      'Junagadh', 'Kachchh', 'Kheda (Nadiad)', 'Mahisagar', 'Mehsana',
      'Morbi', 'Narmada (Rajpipla)', 'Navsari', 'Panchmahal (Godhra)', 'Patan',
      'Porbandar', 'Rajkot', 'Sabarkantha (Himmatnagar)', 'Surat', 'Surendranagar',
      'Tapi (Vyara)', 'Vadodara', 'Valsad'
    ],
    'Haryana': [
      'Ambala', 'Bhiwani', 'Charkhi Dadri', 'Faridabad', 'Gurgaon',
      'Hisar', 'Jhajjar', 'Jind', 'Kaithal', 'Karnal',
      'Kurukshetra', 'Mahendragarh', 'Nuh', 'Palwal', 'Panchkula',
      'Panjpat', 'Rohtak', 'Sirsa', 'Sonipat', 'Yamunanagar',
      'Fatehabad', 'Rewari'
    ],
    'Himachal Pradesh': [
      'Bilaspur', 'Chamba', 'Hamirpur', 'Kangra',
      'Kinnaur', 'Kullu', 'Lahaul & Spiti', 'Mandi',
      'Shimla', 'Sirmaur', 'Solan', 'Una'
    ],
    'Jharkhand': [
      'Bokaro', 'Chatra', 'Deoghar', 'Dhanbad', 'Dumka', 'East Singhbhum',
      'Garhwa', 'Giridih', 'Godda', 'Gumla', 'Hazaribag', 'Jamtara',
      'Khunti', 'Koderma', 'Latehar', 'Lohardaga', 'Pakur', 'Palamu',
      'Ramgarh', 'Ranchi', 'Sahibganj', 'Seraikela-Kharsawan', 'Simdega', 'West Singhbhum'
    ],
    'Karnataka': [
      'Bagalkot', 'Bellari (Bellary)', 'Belagavi (Begaum)', 'Bengaluru (Bangalore) Rural', 'Bengaluru (Bangalore) Urban', 'Bidar',
      'Chamarajanagar', 'Chikballapur', 'Chikkamagaluru (Chikmagalur)', 'Dakshina Kannada', 'Davangere', 'Dharwad',
      'Gadag', 'Hassan', 'Haveri', 'Kalaburagi (Gulbaraga)', 'Kodagu', 'Kolar',
      'Koppal', 'Mandya', 'Mysuru (Mysore)', 'Raichur', 'Ramanagara', 'Shivamogga (Shimoga)',
      'Tumakuru (Tumkur)', 'Udupi', 'Uttara Kannada (Karwar)', 'Vijayapura (Bijapur)', 'Yadgir', 'Chitradurga',
      'Vijayanagara'
    ],
    'Kerala': [
      'Alappuzha', 'Ernakulam', 'Idukki', 'Kannur',
      'Kasaragod', 'Kollam', 'Kottayam', 'Kozhikode',
      'Malappuram', 'Palakkad', 'Pathanamthitta', 'Thiruvananthapuram',
      'Thrissur', 'Wayanad'
    ],
    'Madhya Pradesh': [
      'Agar Malwa', 'Alirajpur', 'Anuppur', 'Ashoknagar', 'Balaghat', 'Barwani',
      'Betul', 'Bhind', 'Bhopal', 'Burhanpur', 'Chhatarpur', 'Chhindwara',
      'Damoh', 'Datia', 'Dewas', 'Dhar', 'Dindori', 'Guna',
      'Gwalior', 'Harda', 'Hoshangabad', 'Indore', 'Jabalpur', 'Jhabua',
      'Katni', 'Khandwa', 'Khargone', 'Mandla', 'Mandsaur', 'Morena',
      'Narsinghpur', 'Neemuch', 'Panna', 'Raisen', 'Rajgarh', 'Ratlam',
      'Rewa', 'Sagar', 'Satna', 'Sehore', 'Seoni', 'Shahdol',
      'Shajapur', 'Sheopur', 'Shivpuri', 'Sidhi', 'Singrauli', 'Tikamgarh',
      'Ujjain', 'Umaria', 'Vidisha', 'Niwari'
    ],
    'Maharashtra': [
      'Ahmednagar', 'Akola', 'Amravati', 'Beed', 'Bhandara', 'Buldhana',
      'Chandrapur', 'Dhule', 'Gadchiroli', 'Gondia', 'Hingoli', 'Jalgaon',
      'Jalna', 'Kolhapur', 'Latur', 'Mumbai City', 'Mumbai Suburban', 'Nagpur',
      'Nanded', 'Nandurbar', 'Nashik', 'Osmanabad', 'Palghar', 'Parbhani',
      'Pune', 'Raigad', 'Ratnagiri', 'Sangli', 'Satara', 'Sindhudurg',
      'Solapur', 'Thane', 'Wardha', 'Washim', 'Yavatmal', 'Aurangabad'
    ],
    'Manipur': [
      'Bishnupur', 'Chandel', 'Churachandpur', 'Imphal East',
      'Imphal West', 'Jiribam', 'Kakching', 'Kamjong',
      'Kangpokpi', 'Noney', 'Pherzawl', 'Senapati',
      'Tamenglong', 'Tengnoupal', 'Thoubal', 'Ukhrul'
    ],
    'Meghalaya': [
      'East Garo Hills', 'East Jaintia Hills', 'East Khasi Hills', 'North Garo Hills',
      'Ri Bhoi', 'South Garo Hills', 'South West Garo Hills', 'South West Khasi Hills',
      'West Garo Hills', 'West Jaintia Hills', 'West Khasi Hills', 'Eastern West Khasi Hills'
    ],
    'Mizoram': [
      'Aizawl', 'Champhai', 'Kolasib', 'Lawngtlai', 'Hnahthial',
      'Lunglei', 'Mamit', 'Saiha', 'Serchhip', 'Khawzawl', 'Saitual'
    ],
    'Nagaland': [
      'Dimapur', 'Kiphire', 'Kohima', 'Longleng',
      'Mokokchung', 'Mon', 'Peren', 'Phek',
      'Tuensang', 'Wokha', 'Zunheboto', 'Tseminyü',
      'Chümoukedima', 'Niuland', 'Noklak', 'Shamator'
    ],
    'Odisha': [
      'Angul', 'Balangir', 'Balasore', 'Bargarh', 'Bhadrak', 'Boudh',
      'Cuttack', 'Deogarh', 'Dhenkanal', 'Gajapati', 'Ganjam', 'Jagatsinghapur',
      'Jajpur', 'Jharsuguda', 'Kalahandi', 'Kandhamal', 'Kendrapara', 'Kendujhar (Keonjhar)',
      'Khordha', 'Koraput', 'Malkangiri', 'Mayurbhanj', 'Nabarangpur', 'Nayagarh',
      'Nuapada', 'Puri', 'Rayagada', 'Sambalpur', 'Subarnapur', 'Sundargarh'
    ],
    'Punjab': [
      'Amritsar', 'Barnala', 'Bathinda', 'Faridkot', 'Fatehgarh Sahib', 'Fazilka',
      'Ferozepur', 'Gurdaspur', 'Hoshiarpur', 'Jalandhar', 'Kapurthala', 'Ludhiana',
      'Mansa', 'Moga', 'Muktsar', 'Nawanshahr (Shahid Bhagat Singh Nagar)', 'Parhankot', 'Patiala',
      'Rupnagar', 'Sahibzada Ajit Singh Nagar (Mohali)', 'Sangrur', 'Tarn Taran', 'Malerkotla'
    ],
    'Rajasthan': [
      'Ajmer', 'Alwar', 'Banswara', 'Baran', 'Barmer', 'Bharatpur',
      'Bhilwara', 'Bikaner', 'Bundi', 'Chittorgarh', 'Churu', 'Dausa',
      'Dholpur', 'Dungarpur', 'Hanumangarh', 'Jaipur', 'Jaisalmer', 'Jalore',
      'Jhalawar', 'Jhunjhunu', 'Jodhpur', 'Karauli', 'Kota', 'Nagaur',
      'Pali', 'Pratapgarh', 'Rajsamand', 'Sawai Madhopur', 'Sikar', 'Sirohi',
      'Sri Ganganagar', 'Tonk', 'Udaipur'
    ],
    'Sikkim': [
      'Gangtok', 'Gyalshing', 'Pakyong',
      'Namchi', 'Mangan', 'Soreng'
    ],
    'Tamil Nadu': [
      'Ariyalur', 'Chennai', 'Coimbatore', 'Cuddalore',
      'Dharmapuri', 'Dindigul', 'Erode', 'Kanchipuram',
      'Kanyakumari', 'Karur', 'Krishnagiri', 'Madurai',
      'Nagapattinam', 'Namakkal', 'Nilgiris', 'Perambalur',
      'Pudkkottai', 'Ramanathapuram', 'Salem', 'Sivanganga',
      'Thanjavur', 'Theni', 'Thoothukundi (Tuticorin)', 'Tiruchirappalli',
      'Tirunelveli', 'Tiruppur', 'Tiruvallur', 'Tiruvannamalai',
      'Tiruvarur', 'Vellore', 'Viluppuram', 'Virdhunagar',
      'Tenkasi', 'Tirupattur', 'Ranipet', 'Chengalpet',
      'Kallakurichi', 'Mayiladuthurai'
    ],
    'Telangana': [
      'Adilabad', 'Bhadradri Kothagudem', 'Hyderabad', 'Jagital',
      'Jangaon', 'Jayashankar Bhoopalpally', 'Jogulamba Gadwal', 'Kamareddy',
      'Karimnagar', 'Khammam', 'Komaram Bheem Asifabad', 'Mahabubabad',
      'Mahabubnagar', 'Mancherial', 'Medak', 'Medchal-Malkajgiri',
      'Nagarkurnool', 'Nalgonda', 'Nirmal', 'Nizamabad',
      'Peddapalli', 'Rajanna Sircilla', 'Rangareddy', 'Sangareddy',
      'Siddipet', 'Suryapet', 'Vikarabad', 'Wanaparthy',
      'Warangal (Rural)', 'Hanamkonda (erstwhile Warangal (Urban))', 'Yadadri Bhuvanagiri', 'Mulugu',
      'Narayanpet'
    ],
    'Tripura': [
      'Dhalai', 'Gomati', 'Khowai', 'North Tripura',
      'Sepahijala', 'South Tripura', 'Unakoti', 'West Tripura'
    ],
    'Uttarakhand': [
      'Almora', 'Bageshwar', 'Chamoli', 'Champawat', 'Dehradun',
      'Haridwar', 'Nainital', 'Pauri Garhwal', 'Pithoragarh', 'Rudraprayag',
      'Tehri Garhwal', 'Udham Singh Nagar', 'Uttarkashi'
    ],
    'Uttar Pradesh': [
      'Agra', 'Aligarh', 'Allahabad', 'Ambedkar Nagar', 'Amethi (Chatrapati sahuji Mahraj Nagar)', 'Amroha (J.P.Nagar)', 'Auraiya',
      'Azangarh', 'Baghpat', 'Bahraich', 'Ballia', 'Balrampur', 'Banda', 'Barabanki',
      'Bareilly', 'Basti', 'Bhadohi', 'Bijnor', 'Budaun', 'Bulandshahr', 'Chandauli',
      'Chitrakoot', 'Deoria', 'Etah', 'Etawah', 'Faizabad', 'Farrukhabad', 'Fatehpur',
      'Firozabad', 'Gautam Buddha Nagar', 'Ghaziabad', 'Ghazipur', 'Gonda', 'Gorakhpur', 'Hamirpur',
      'Hapur (Panchsheel Nagar)', 'Hardoi', 'Hathras', 'Jalaun', 'Jaunpur', 'Jhansi', 'Kannauj',
      'Kanpur Dehat', 'Kanpur Nagar', 'Kanshiram Nagar (Kasganj)', 'Kaushambi', 'Kushinagar (Padrauna)', 'Lakhimpur - Kheri', 'Lalitpur',
      'Lucknow', 'Maharajganj', 'Mahoba', 'Mainpuri', 'Mathura', 'Mau', 'Meerut',
      'Mizapur', 'Moradabad', 'Muzaffarnagar', 'Pilibhit', 'Pratapgarh', 'RaeBareli', 'Rampur',
      'Saharanpur', 'Sambhal (Bhim Nagar)', 'Sant Kabir Nagar', 'Shahjahanpur', 'Shamali (Prabuddh Nagar)', 'Shravasti', 'Siddharth Nagar',
      'Sitapur', 'Sonbhandra', 'Sultanpur', 'Unnao', 'Varanasi'
    ],
    'West Bengal': [
      'Alipurduar', 'Bankura', 'Birbhum', 'Cooch Behar', 'Dakshin Dinajpur (South Dinajpur)', 'Darjeeling',
      'Hooghly', 'Howrah', 'Jalpaiguri', 'Jhargram', 'Kalimpong', 'Kolkata',
      'Malda', 'Murshidabad', 'Nadia', 'North 24 Parganas', 'Paschim Medinipur (West Medinipur)', 'Paschim (West) Burdwan (Bardhaman)',
      'Purba Burdwan (Bardhaman)', 'Purba Medinipur (East Medinipur)', 'Purulia', 'South 24 Parganas', 'Uttar Dinajpur (North Dinajpur)'
    ],
    'Andaman and Nicobar Island': [
      'Nicobar', 'North and Middle Andaman', 'South Andaman'
    ],
    'Chandigarh': [
      'Chandigarh'
    ],
    'Dadra and Nagar Haveli and Daman and Diu': [
      'Dadra And Nagar Haveli', 'Daman', 'Diu'
    ],
    'Delhi': [
      'Central Delhi', 'East Delhi', 'New Delhi', 'North Delhi',
      'North East Delhi', 'North West Delhi', 'Shahdara', 'South Delhi',
      'South East Delhi', 'South West Delhi', 'West Delhi'
    ],
    'Jammu and Kashmir': [
      'Anantnag', 'Bandipore', 'Baramulla', 'Budgam', 'Doda',
      'Ganderbal', 'Jammu', 'Kathua', 'Kishtwar', 'Kulgam',
      'Kupwara', 'Poonch', 'Pulwama', 'Rajouri', 'Ramban',
      'Reasi', 'Samba', 'Shopian', 'Srinagar', 'Udhampur'
    ],
    'Ladakh': [
      'Kargil', 'Leh', 'Zanskar', 'Drass', 'Sham', 'Nubra', 'Changthang'
    ],
    'Lakshadweep': [
      'Lakshadweep'
    ],
    'Puducherry': [
      'Karaikal', 'Yanam', 'Mahe', 'Pondicherry'
    ]
  };

  List<String> get _states => _stateDistrictMap.keys.toList();
  List<String> get _districts => _selectedState != null ? _stateDistrictMap[_selectedState!] ?? [] : [];

  Future<void> _showExpertiseFilterDialog(BuildContext context) async {
    String? tempExpertise = _selectedExpertise;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
        title: Text(
          AppLocalizations.of(context)!.selectExpertise,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ..._expertiseOptions.map((expertise) {
                final isSelected = tempExpertise == expertise;
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : Colors.grey.withOpacity(0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: RadioListTile<String>(
                    title: Text(
                      expertise,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppTheme.primaryColor : Colors.black87,
                      ),
                    ),
                    value: expertise,
                    groupValue: tempExpertise,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (value) {
                      setState(() {
                        tempExpertise = value;
                      });
                    },
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
            ],
          ),
        ),
        actions: [
          CustomButton(
            onPressed: () => Navigator.pop(context),
            text: AppLocalizations.of(context)!.cancel,
            buttonType: ButtonType.secondary,
          ),
          CustomButton(
            onPressed: () => Navigator.pop(context, tempExpertise),
            text: AppLocalizations.of(context)!.apply,
            buttonType: ButtonType.primary,
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedExpertise = result;
      });
    }
  }

  Future<void> _showLocationFilterDialog(BuildContext context) async {
    String? tempState = _selectedState;
    String? tempDistrict = _selectedDistrict;
    final result = await showDialog<Map<String, String?>>(      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
          title: Text(
            AppLocalizations.of(context)!.filterByLocation,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppLocalizations.of(context)!.state}:'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: tempState,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  hint: Text(AppLocalizations.of(context)!.selectState),
                  items: _states.map((state) {
                    return DropdownMenuItem<String>(
                      value: state,
                      child: Text(state),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      tempState = value;
                      tempDistrict = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Text('${AppLocalizations.of(context)!.district}:'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: tempDistrict,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  hint: Text(AppLocalizations.of(context)!.selectDistrict),
                  items: tempState != null
                      ? _stateDistrictMap[tempState]!.map((district) {
                    return DropdownMenuItem<String>(
                      value: district,
                      child: Text(district),
                    );
                  }).toList()
                      : [],
                  onChanged: tempState == null
                      ? null
                      : (value) {
                    setDialogState(() {
                      tempDistrict = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          actions: [
            CustomButton(
              onPressed: () => Navigator.pop(context),
              text: AppLocalizations.of(context)!.cancel,
              buttonType: ButtonType.secondary,
            ),
            CustomButton(
              onPressed: () => Navigator.pop(context, {'state': tempState, 'district': tempDistrict}),
              text: AppLocalizations.of(context)!.apply,
              buttonType: ButtonType.primary,
            ),
          ],
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _selectedState = result['state'];
        _selectedDistrict = result['district'];
      });
    }
  }

  List<QueryDocumentSnapshot> _filterLawyers(List<QueryDocumentSnapshot> lawyerDocs) {
    return lawyerDocs.where((doc) {
      final lawyerData = doc.data() as Map<String, dynamic>;
      final name = lawyerData['name']?.toString().toLowerCase() ?? '';
      final expertise = lawyerData['expertise']?.toString().toLowerCase() ?? '';
      final district = lawyerData['district']?.toString().toLowerCase() ?? '';
      final state = lawyerData['state']?.toString().toLowerCase() ?? '';

      final matchesSearch = _searchQuery.isEmpty ||
          (_searchByDistrict
              ? district.contains(_searchQuery.toLowerCase())
              : name.contains(_searchQuery.toLowerCase()));

      final matchesExpertise = _selectedExpertise == null || expertise == _selectedExpertise!.toLowerCase();
      final matchesState = _selectedState == null || state == _selectedState!.toLowerCase();
      final matchesDistrict = _selectedDistrict == null || district == _selectedDistrict!.toLowerCase();

      return matchesSearch && matchesExpertise && matchesState && matchesDistrict;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(
        title: localizations.hireALawyer,
      ),
      body: Container(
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _searchController,
                      label: '',
                      hint: _searchByDistrict
                          ? localizations.searchByDistrict
                          : localizations.searchByName,
                      prefixIcon: Icons.search,
                      onChanged: (query) {
                        setState(() {
                          _searchQuery = query;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(_searchByDistrict ? Icons.person : Icons.location_on),
                    tooltip: _searchByDistrict
                        ? localizations.switchToNameSearch
                        : localizations.switchToDistrictSearch,
                    onPressed: () {
                      setState(() {
                        _searchByDistrict = !_searchByDistrict;
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomButton(
                      onPressed: () => _showExpertiseFilterDialog(context),
                      text: localizations.filterByExpertise,
                      buttonType: ButtonType.primary,
                    ),
                    const SizedBox(width: 8),
                    CustomButton(
                      onPressed: () => _showLocationFilterDialog(context),
                      text: localizations.filterByLocation,
                      buttonType: ButtonType.primary,
                    ),
                    const SizedBox(width: 8),
                    CustomButton(
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _selectedExpertise = null;
                          _selectedState = null;
                          _selectedDistrict = null;
                          _searchController.clear();
                          _searchByDistrict = false;
                        });
                      },
                      text: localizations.reset,
                      buttonType: ButtonType.secondary,
                    ),
                  ],
                ),
              ),
            ),
          if (_selectedExpertise != null || _selectedState != null || _selectedDistrict != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_selectedExpertise != null)
                    Chip(
                      label: Text(_selectedExpertise!),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() => _selectedExpertise = null),
                    ),
                  if (_selectedState != null)
                    Chip(
                      label: Text('${localizations.state}: $_selectedState'),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() {
                        _selectedState = null;
                        _selectedDistrict = null;
                      }),
                    ),
                  if (_selectedDistrict != null)
                    Chip(
                      label: Text('${localizations.district}: $_selectedDistrict'),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() => _selectedDistrict = null),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('lawyers').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: LoadingIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: EmptyStateWidget(
                      icon: Icons.error_outline,
                      message: 'Error: ${snapshot.error}',
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: EmptyStateWidget(
                      icon: Icons.people_outline,
                      message: '${localizations.noLawyersAvailable}\n${localizations.tryAgainLater}',
                    ),
                  );
                }

                final filteredLawyers = _filterLawyers(snapshot.data!.docs);

                if (filteredLawyers.isEmpty) {
                  return Center(
                    child: EmptyStateWidget(
                      icon: Icons.search_off,
                      message: '${localizations.noMatchingLawyers}\n${localizations.tryDifferentFilters}',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredLawyers.length,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemBuilder: (context, index) {
                    final lawyerData = filteredLawyers[index].data() as Map<String, dynamic>;
                    final String name = lawyerData['name'] ?? 'Unknown';
                    final String expertise = lawyerData['expertise'] ?? 'N/A';
                    final String experience = lawyerData['experience'] ?? 'N/A';
                    final String state = lawyerData['state'] ?? 'N/A';
                    final String district = lawyerData['district'] ?? 'N/A';
                    final String profileImageUrl = lawyerData['profileImageUrl'] ?? '';
                    final String uid = filteredLawyers[index].id;

                    return CustomCard(
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      onTap: () => _showLawyerDetails(context, lawyerData, localizations, uid),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            CustomAvatar(
                              imageUrl: profileImageUrl,
                              radius: 30,
                              name: name,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  _buildInfoRow(Icons.business_center, expertise),
                                  _buildInfoRow(Icons.work, '${localizations.experienceYears}: $experience'),
                                  _buildInfoRow(Icons.location_on, '$district, $state'),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: Colors.teal),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey[700]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showLawyerDetails(BuildContext context, Map<String, dynamic> lawyerData, AppLocalizations localizations, String uid) {
    final String name = lawyerData['name'] ?? 'Unknown';
    final String expertise = lawyerData['expertise'] ?? 'N/A';
    final String experience = lawyerData['experience'] ?? 'N/A';
    final String bio = lawyerData['bio'] ?? 'No bio available.';
    final String email = lawyerData['email'] ?? 'N/A';
    final String state = lawyerData['state'] ?? 'N/A';
    final String district = lawyerData['district'] ?? 'N/A';
    final String profileImageUrl = lawyerData['profileImageUrl'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CustomAvatar(
                      imageUrl: profileImageUrl,
                      radius: 50,
                      name: name,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            expertise,
                            style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow(Icons.location_on, '$district, $state'),
                        const SizedBox(height: 4),
                        _buildDetailRow(Icons.email, email),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    const Expanded(child: CustomDivider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Details', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                    ),
                    const Expanded(child: CustomDivider()),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailSection(
                      context,
                      Icons.work,
                      localizations.experience,
                      '$experience ${localizations.years}',
                      Colors.orange,
                    ),
                    const SizedBox(height: 16),
                    _buildDetailSection(
                      context,
                      Icons.info,
                      localizations.bio,
                      bio,
                      Colors.purple,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onPressed: () => _navigateToChat(context, uid, name),
                      text: localizations.contactLawyer,
                      buttonType: ButtonType.primary,
                      isFullWidth: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(BuildContext context, IconData icon, String title, String content, Color color) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 40.0),
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToChat(BuildContext context, String lawyerId, String lawyerName) async {
    Navigator.pop(context);
    Navigator.push(
      context,
      FadePageRoute(
        page: ChatScreen(
          recipientUid: lawyerId,
          recipientName: lawyerName,
        ),
      ),
    );
  }
}