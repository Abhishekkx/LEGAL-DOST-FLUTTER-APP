import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import '../../l10n/app_localizations_en.dart';
import '../../l10n/app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal Dost'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Legal Dost'**
  String get welcomeMessage;

  /// No description provided for @fileYourCase.
  ///
  /// In en, this message translates to:
  /// **'File Your Case'**
  String get fileYourCase;

  /// No description provided for @fileEFIR.
  ///
  /// In en, this message translates to:
  /// **'File an E-FIR'**
  String get fileEFIR;

  /// No description provided for @selectState.
  ///
  /// In en, this message translates to:
  /// **'Select State'**
  String get selectState;

  /// No description provided for @efirSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps to file an E-FIR:'**
  String get efirSteps;

  /// No description provided for @visitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get visitWebsite;

  /// No description provided for @reportCyberCrime.
  ///
  /// In en, this message translates to:
  /// **'Report Cyber Crime'**
  String get reportCyberCrime;

  /// No description provided for @nationalCyberPortal.
  ///
  /// In en, this message translates to:
  /// **'National Cyber Crime Reporting Portal'**
  String get nationalCyberPortal;

  /// No description provided for @cyberCrimePortal.
  ///
  /// In en, this message translates to:
  /// **'https://cybercrime.gov.in/'**
  String get cyberCrimePortal;

  /// No description provided for @reportLocalPolice.
  ///
  /// In en, this message translates to:
  /// **'Report to Local Police Station'**
  String get reportLocalPolice;

  /// No description provided for @emailSP.
  ///
  /// In en, this message translates to:
  /// **'Email Superintendent of Police if police inaction occurs.'**
  String get emailSP;

  /// No description provided for @emergencyHelpline.
  ///
  /// In en, this message translates to:
  /// **'Emergency Helpline'**
  String get emergencyHelpline;

  /// No description provided for @emergencyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Emergency Numbers'**
  String get emergencyNumbers;

  /// No description provided for @policeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Police Emergency: 100'**
  String get policeEmergency;

  /// No description provided for @allIndiaHelpline.
  ///
  /// In en, this message translates to:
  /// **'All India Helpline: 112'**
  String get allIndiaHelpline;

  /// No description provided for @writtenComplaint.
  ///
  /// In en, this message translates to:
  /// **'You can also file a written complaint at your nearest police station.'**
  String get writtenComplaint;

  /// No description provided for @legalAdvice.
  ///
  /// In en, this message translates to:
  /// **'Get Legal Suggestions'**
  String get legalAdvice;

  /// No description provided for @enterCaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Explain Your Case'**
  String get enterCaseDetails;

  /// No description provided for @enterCaseDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your situation...'**
  String get enterCaseDetailsHint;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop Recording'**
  String get stopRecording;

  /// No description provided for @getSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get getSuggestion;

  /// No description provided for @legalSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Legal Suggestions'**
  String get legalSuggestions;

  /// No description provided for @understandingCase.
  ///
  /// In en, this message translates to:
  /// **'Understanding Your Case'**
  String get understandingCase;

  /// No description provided for @understandingCaseHindi.
  ///
  /// In en, this message translates to:
  /// **'आपके मामले को समझना'**
  String get understandingCaseHindi;

  /// No description provided for @lawsInFavor.
  ///
  /// In en, this message translates to:
  /// **'Laws in Your Favor'**
  String get lawsInFavor;

  /// No description provided for @lawsInFavorHindi.
  ///
  /// In en, this message translates to:
  /// **'आपके पक्ष में कानून'**
  String get lawsInFavorHindi;

  /// No description provided for @lawsAgainstCase.
  ///
  /// In en, this message translates to:
  /// **'Laws Against Your Case'**
  String get lawsAgainstCase;

  /// No description provided for @lawsAgainstCaseHindi.
  ///
  /// In en, this message translates to:
  /// **'आपके मामले के खिलाफ कानून'**
  String get lawsAgainstCaseHindi;

  /// No description provided for @proceduresToFollow.
  ///
  /// In en, this message translates to:
  /// **'Procedures to Follow'**
  String get proceduresToFollow;

  /// No description provided for @proceduresToFollowHindi.
  ///
  /// In en, this message translates to:
  /// **'पालन करने की प्रक्रियाएँ'**
  String get proceduresToFollowHindi;

  /// No description provided for @actionableSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Actionable Suggestions'**
  String get actionableSuggestions;

  /// No description provided for @actionableSuggestionsHindi.
  ///
  /// In en, this message translates to:
  /// **'कार्यशील सुझाव'**
  String get actionableSuggestionsHindi;

  /// No description provided for @speechNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition not available'**
  String get speechNotAvailable;

  /// No description provided for @speechInitError.
  ///
  /// In en, this message translates to:
  /// **'Speech initialization error'**
  String get speechInitError;

  /// No description provided for @speechNotInitialized.
  ///
  /// In en, this message translates to:
  /// **'Speech not initialized. Try again.'**
  String get speechNotInitialized;

  /// No description provided for @recordingError.
  ///
  /// In en, this message translates to:
  /// **'Recording error'**
  String get recordingError;

  /// No description provided for @enterCaseDetailsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter or record case details.'**
  String get enterCaseDetailsPrompt;

  /// No description provided for @errorFetching.
  ///
  /// In en, this message translates to:
  /// **'Error fetching suggestions'**
  String get errorFetching;

  /// No description provided for @legalAidUpdates.
  ///
  /// In en, this message translates to:
  /// **'Legal Aid Updates'**
  String get legalAidUpdates;

  /// No description provided for @legalInformation.
  ///
  /// In en, this message translates to:
  /// **'Legal Information'**
  String get legalInformation;

  /// No description provided for @quizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzes;

  /// No description provided for @getLegalSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Get Legal Suggestions'**
  String get getLegalSuggestions;

  /// No description provided for @generalActsTab.
  ///
  /// In en, this message translates to:
  /// **'General Acts'**
  String get generalActsTab;

  /// No description provided for @scenarioBasedTab.
  ///
  /// In en, this message translates to:
  /// **'Scenario-Based'**
  String get scenarioBasedTab;

  /// No description provided for @hireLawyer.
  ///
  /// In en, this message translates to:
  /// **'Hire Lawyer'**
  String get hireLawyer;

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userRole;

  /// No description provided for @lawyerRole.
  ///
  /// In en, this message translates to:
  /// **'Lawyer'**
  String get lawyerRole;

  /// No description provided for @lawyerRegistration.
  ///
  /// In en, this message translates to:
  /// **'Lawyer Registration'**
  String get lawyerRegistration;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// Label for email input field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Error message for empty email field
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// Error message for invalid email format
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get invalidEmail;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get phoneRequired;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit phone number.'**
  String get invalidPhone;

  /// No description provided for @experienceYears.
  ///
  /// In en, this message translates to:
  /// **'Experience (Years)'**
  String get experienceYears;

  /// No description provided for @experienceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your experience level.'**
  String get experienceRequired;

  /// No description provided for @invalidExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience must be a number'**
  String get invalidExperience;

  /// No description provided for @expertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get expertise;

  /// No description provided for @expertiseRequired.
  ///
  /// In en, this message translates to:
  /// **'Expertise is required'**
  String get expertiseRequired;

  /// No description provided for @casesHandled.
  ///
  /// In en, this message translates to:
  /// **'Cases Handled'**
  String get casesHandled;

  /// No description provided for @casesHandledRequired.
  ///
  /// In en, this message translates to:
  /// **'Number of cases handled is required'**
  String get casesHandledRequired;

  /// No description provided for @invalidCasesHandled.
  ///
  /// In en, this message translates to:
  /// **'Cases handled must be a number'**
  String get invalidCasesHandled;

  /// No description provided for @whyBest.
  ///
  /// In en, this message translates to:
  /// **'Why You Are the Best'**
  String get whyBest;

  /// No description provided for @whyBestRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get whyBestRequired;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @otpRequired.
  ///
  /// In en, this message translates to:
  /// **'OTP is required'**
  String get otpRequired;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP must be 6 digits'**
  String get invalidOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @noContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'No legal content available.'**
  String get noContentAvailable;

  /// No description provided for @searchLegalTopics.
  ///
  /// In en, this message translates to:
  /// **'Search Legal Topics'**
  String get searchLegalTopics;

  /// No description provided for @generalActs.
  ///
  /// In en, this message translates to:
  /// **'General Acts'**
  String get generalActs;

  /// No description provided for @scenarioBased.
  ///
  /// In en, this message translates to:
  /// **'Scenario-Based'**
  String get scenarioBased;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noQuizAvailable.
  ///
  /// In en, this message translates to:
  /// **'No quiz available.'**
  String get noQuizAvailable;

  /// No description provided for @typesOfLegalAid.
  ///
  /// In en, this message translates to:
  /// **'Types of Legal Aid in India'**
  String get typesOfLegalAid;

  /// No description provided for @freeLegalServices.
  ///
  /// In en, this message translates to:
  /// **'1. Free Legal Services'**
  String get freeLegalServices;

  /// No description provided for @freeLegalServicesDescription.
  ///
  /// In en, this message translates to:
  /// **'Provided to marginalized communities, including women, children, and laborers.'**
  String get freeLegalServicesDescription;

  /// No description provided for @legalAidClinics.
  ///
  /// In en, this message translates to:
  /// **'2. Legal Aid Clinics'**
  String get legalAidClinics;

  /// No description provided for @legalAidClinicsDescription.
  ///
  /// In en, this message translates to:
  /// **'Available in rural areas, villages, courts, and law schools.'**
  String get legalAidClinicsDescription;

  /// No description provided for @helplines.
  ///
  /// In en, this message translates to:
  /// **'3. Helplines'**
  String get helplines;

  /// No description provided for @nationalLegalHelpline.
  ///
  /// In en, this message translates to:
  /// **'National Legal Helpline: 15100'**
  String get nationalLegalHelpline;

  /// No description provided for @womenHelpline.
  ///
  /// In en, this message translates to:
  /// **'Women Helpline: 181'**
  String get womenHelpline;

  /// No description provided for @childHelpline.
  ///
  /// In en, this message translates to:
  /// **'Child Helpline: 1098'**
  String get childHelpline;

  /// No description provided for @publicInterestLitigation.
  ///
  /// In en, this message translates to:
  /// **'4. Public Interest Litigation (PIL)'**
  String get publicInterestLitigation;

  /// No description provided for @publicInterestLitigationDescription.
  ///
  /// In en, this message translates to:
  /// **'For social justice and public interest cases.'**
  String get publicInterestLitigationDescription;

  /// No description provided for @ngoSupport.
  ///
  /// In en, this message translates to:
  /// **'5. NGO Support'**
  String get ngoSupport;

  /// No description provided for @ngoSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Support from organizations like CRY.'**
  String get ngoSupportDescription;

  /// No description provided for @howToGetLegalAid.
  ///
  /// In en, this message translates to:
  /// **'How to Get Legal Aid in India'**
  String get howToGetLegalAid;

  /// No description provided for @verifyEligibility.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Verify Eligibility'**
  String get verifyEligibility;

  /// No description provided for @verifyEligibilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Ensure you belong to a marginalized group (e.g., BPL, SC/ST, women, children) or cannot afford a lawyer.'**
  String get verifyEligibilityDescription;

  /// No description provided for @approachLegalServicesAuthority.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Approach Legal Services Authority'**
  String get approachLegalServicesAuthority;

  /// No description provided for @approachLegalServicesAuthorityDescription.
  ///
  /// In en, this message translates to:
  /// **'Visit your District Legal Services Authority (DLSA) office or call the helpline (15100).'**
  String get approachLegalServicesAuthorityDescription;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Step 3: Submit Application'**
  String get submitApplication;

  /// No description provided for @submitApplicationDescription.
  ///
  /// In en, this message translates to:
  /// **'Fill out an application form with personal details and proof of eligibility (e.g., income certificate).'**
  String get submitApplicationDescription;

  /// No description provided for @legalAidAssignment.
  ///
  /// In en, this message translates to:
  /// **'Step 4: Legal Aid Assignment'**
  String get legalAidAssignment;

  /// No description provided for @legalAidAssignmentDescription.
  ///
  /// In en, this message translates to:
  /// **'A government lawyer will be assigned to represent you in court or provide advice.'**
  String get legalAidAssignmentDescription;

  /// No description provided for @followUp.
  ///
  /// In en, this message translates to:
  /// **'Step 5: Follow-Up'**
  String get followUp;

  /// No description provided for @followUpDescription.
  ///
  /// In en, this message translates to:
  /// **'Track your case progress through the DLSA or helpline.'**
  String get followUpDescription;

  /// No description provided for @officialResources.
  ///
  /// In en, this message translates to:
  /// **'Official Resources'**
  String get officialResources;

  /// No description provided for @nalsaWebsite.
  ///
  /// In en, this message translates to:
  /// **'NALSA Website'**
  String get nalsaWebsite;

  /// No description provided for @ministryOfHomeAffairs.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Home Affairs'**
  String get ministryOfHomeAffairs;

  /// No description provided for @callNow.
  ///
  /// In en, this message translates to:
  /// **'Call Now'**
  String get callNow;

  /// No description provided for @delhi.
  ///
  /// In en, this message translates to:
  /// **'Delhi'**
  String get delhi;

  /// No description provided for @maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Maharashtra'**
  String get maharashtra;

  /// No description provided for @westBengal.
  ///
  /// In en, this message translates to:
  /// **'West Bengal'**
  String get westBengal;

  /// No description provided for @tamilNadu.
  ///
  /// In en, this message translates to:
  /// **'Tamil Nadu'**
  String get tamilNadu;

  /// No description provided for @jharkhand.
  ///
  /// In en, this message translates to:
  /// **'Jharkhand'**
  String get jharkhand;

  /// No description provided for @haryana.
  ///
  /// In en, this message translates to:
  /// **'Haryana'**
  String get haryana;

  /// No description provided for @madhyaPradesh.
  ///
  /// In en, this message translates to:
  /// **'Madhya Pradesh'**
  String get madhyaPradesh;

  /// No description provided for @emergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'Emergency Number'**
  String get emergencyNumber;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Legal Dost'**
  String get appName;

  /// No description provided for @takeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take a Quiz'**
  String get takeQuiz;

  /// No description provided for @fileCase.
  ///
  /// In en, this message translates to:
  /// **'File a Case'**
  String get fileCase;

  /// No description provided for @hireALawyer.
  ///
  /// In en, this message translates to:
  /// **'Hire a Lawyer'**
  String get hireALawyer;

  /// No description provided for @legalAid.
  ///
  /// In en, this message translates to:
  /// **'Legal Aid'**
  String get legalAid;

  /// No description provided for @getLegalAdvice.
  ///
  /// In en, this message translates to:
  /// **'Get Legal Advice'**
  String get getLegalAdvice;

  /// No description provided for @filterByExpertise.
  ///
  /// In en, this message translates to:
  /// **'Filter by Expertise'**
  String get filterByExpertise;

  /// No description provided for @selectExpertise.
  ///
  /// In en, this message translates to:
  /// **'Select Expertise'**
  String get selectExpertise;

  /// No description provided for @noLawyersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No lawyers available'**
  String get noLawyersAvailable;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select Your Role'**
  String get selectRole;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @lawyer.
  ///
  /// In en, this message translates to:
  /// **'Lawyer'**
  String get lawyer;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself...'**
  String get bioHint;

  /// No description provided for @bioRequired.
  ///
  /// In en, this message translates to:
  /// **'Bio is required.'**
  String get bioRequired;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by Name'**
  String get searchByName;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @stateRequired.
  ///
  /// In en, this message translates to:
  /// **'State is required'**
  String get stateRequired;

  /// No description provided for @districtRequired.
  ///
  /// In en, this message translates to:
  /// **'District is required'**
  String get districtRequired;

  /// No description provided for @contactingLawyer.
  ///
  /// In en, this message translates to:
  /// **'Contacting Lawyer'**
  String get contactingLawyer;

  /// No description provided for @contactLawyer.
  ///
  /// In en, this message translates to:
  /// **'Contact Lawyer'**
  String get contactLawyer;

  /// No description provided for @filterByLocation.
  ///
  /// In en, this message translates to:
  /// **'Filter by Location'**
  String get filterByLocation;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select District'**
  String get selectDistrict;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @searchByNameOrDistrict.
  ///
  /// In en, this message translates to:
  /// **'Search by Name or District'**
  String get searchByNameOrDistrict;

  /// No description provided for @switchToNameSearch.
  ///
  /// In en, this message translates to:
  /// **'Switch to Name Search'**
  String get switchToNameSearch;

  /// No description provided for @switchToDistrictSearch.
  ///
  /// In en, this message translates to:
  /// **'Switch to District Search'**
  String get switchToDistrictSearch;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @noMatchingLawyers.
  ///
  /// In en, this message translates to:
  /// **'No matching lawyers found'**
  String get noMatchingLawyers;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @searchByDistrict.
  ///
  /// In en, this message translates to:
  /// **'Search by District'**
  String get searchByDistrict;

  /// No description provided for @profileSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully!'**
  String get profileSavedSuccessfully;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number. Please enter a valid 10-digit phone number.'**
  String get invalidNumber;

  /// No description provided for @noMoreContent.
  ///
  /// In en, this message translates to:
  /// **'No more content available'**
  String get noMoreContent;

  /// Button to view a lawyer's profile
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @lawyerProfile.
  ///
  /// In en, this message translates to:
  /// **'Lawyer Profile'**
  String get lawyerProfile;

  /// Label for login button and app bar title when logging in
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Label for signup button and app bar title when signing up
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// Label for password input field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Error message for empty password field
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// Error message for password less than 6 characters
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// Prompt to switch to signup screen
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get noAccountSignup;

  /// Prompt to switch to login screen
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get haveAccountLogin;

  /// Label for the logout button
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Message shown after successful logout
  ///
  /// In en, this message translates to:
  /// **'Logged out successfully'**
  String get loggedOutSuccessfully;

  /// Button to start a chat with the lawyer
  ///
  /// In en, this message translates to:
  /// **'Chat with Lawyer'**
  String get chatWithLawyer;

  /// Prefix for chat screen title with recipient name
  ///
  /// In en, this message translates to:
  /// **'Chat with'**
  String get chatWith;

  /// Hint text for the message input field
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages found'**
  String get noMessages;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// No description provided for @keyTakeaways.
  ///
  /// In en, this message translates to:
  /// **'Key Takeaways'**
  String get keyTakeaways;

  /// No description provided for @chatComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Chat feature coming soon!'**
  String get chatComingSoon;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @contactDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Contact Developer'**
  String get contactDeveloper;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get ok;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your trusted companion for legal support and guidance.'**
  String get appSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @selectYourRole.
  ///
  /// In en, this message translates to:
  /// **'Select your role'**
  String get selectYourRole;

  /// No description provided for @userRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'For citizens and students'**
  String get userRoleTitle;

  /// No description provided for @userRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Access legal resources, connect with lawyers, and get AI-driven assistance.'**
  String get userRoleDescription;

  /// No description provided for @lawyerRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'For legal professionals'**
  String get lawyerRoleTitle;

  /// No description provided for @lawyerRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage cases, connect with clients, and offer your expertise.'**
  String get lawyerRoleDescription;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @communityComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Community page coming soon!'**
  String get communityComingSoon;

  /// No description provided for @editProfileComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Edit profile functionality coming soon!'**
  String get editProfileComingSoon;

  /// No description provided for @noBioAvailable.
  ///
  /// In en, this message translates to:
  /// **'No bio available'**
  String get noBioAvailable;

  /// No description provided for @experienceYearsRequired.
  ///
  /// In en, this message translates to:
  /// **'Experience years are required'**
  String get experienceYearsRequired;

  /// No description provided for @invalidExperienceYears.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of years'**
  String get invalidExperienceYears;

  /// No description provided for @uploadProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Profile Image'**
  String get uploadProfileImage;

  /// No description provided for @imageSelected.
  ///
  /// In en, this message translates to:
  /// **'Image selected'**
  String get imageSelected;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get registrationSuccessful;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already Have Account'**
  String get alreadyHaveAccount;

  /// No description provided for @welcomeToLegalDost.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Legal Dost'**
  String get welcomeToLegalDost;

  /// No description provided for @signInToAccessFeatures.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access features'**
  String get signInToAccessFeatures;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @tryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get tryAgainLater;

  /// No description provided for @tryDifferentFilters.
  ///
  /// In en, this message translates to:
  /// **'Try different filters'**
  String get tryDifferentFilters;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Legal help at your fingertips'**
  String get homeSubtitle;

  /// No description provided for @quiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quiz;

  /// No description provided for @legalSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Legal Suggestion'**
  String get legalSuggestion;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// No description provided for @contactSection.
  ///
  /// In en, this message translates to:
  /// **'Contact Section'**
  String get contactSection;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountType;

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Feature coming soon'**
  String get featureComingSoon;

  /// No description provided for @userNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'User not logged in. Please sign in to continue.'**
  String get userNotLoggedIn;

  /// No description provided for @featuredServices.
  ///
  /// In en, this message translates to:
  /// **'Featured Services'**
  String get featuredServices;

  /// No description provided for @legalSuggestionDesc.
  ///
  /// In en, this message translates to:
  /// **'Find expert advice tailored to your legal queries.'**
  String get legalSuggestionDesc;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @noChats.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChats;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @creatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Creating your profile...'**
  String get creatingProfile;

  /// No description provided for @authenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating, please wait...'**
  String get authenticating;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'hi': return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
