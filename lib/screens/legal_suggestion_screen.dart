import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:convert';

class LegalSuggestionScreen extends StatefulWidget {
  const LegalSuggestionScreen({super.key});

  @override
  State<LegalSuggestionScreen> createState() => _LegalSuggestionScreenState();
}

class _LegalSuggestionScreenState extends State<LegalSuggestionScreen> {
  final TextEditingController _caseController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isSpeechInitialized = false;
  String? _suggestionResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) => print('Speech status: $status'),
        onError: (error) => print('Speech error: $error'),
      );
      if (available) {
        setState(() => _isSpeechInitialized = true);
      } else {
        setState(() => _isSpeechInitialized = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.speechNotAvailable)),
          );
        }
      }
    } catch (e) {
      setState(() => _isSpeechInitialized = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.speechInitError}: $e')),
        );
      }
    }
  }

  void _startListening() async {
    if (!_isSpeechInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.speechNotInitialized)),
        );
      }
      return;
    }
    if (!_isListening) {
      setState(() => _isListening = true);
      try {
        await _speech.listen(
          onResult: (result) {
            setState(() {
              _caseController.text = result.recognizedWords;
            });
          },
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 2),
          partialResults: true,
          localeId: Localizations.localeOf(context).languageCode == 'en' ? 'en_IN' : 'hi_IN',
          cancelOnError: true,
        );
      } catch (e) {
        if (mounted) {
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppLocalizations.of(context)!.recordingError}: $e')),
          );
        }
      }
    }
  }

  void _stopListening() {
    if (_isListening) {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _submitCase() async {
    String caseText = _caseController.text.trim();
    if (caseText.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.enterCaseDetailsPrompt)),
        );
      }
      return;
    }
    setState(() => _isLoading = true);
    try {
      final response = await _fetchGeminiSuggestion(caseText);
      if (mounted) {
        setState(() {
          _suggestionResult = response;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _suggestionResult = '${AppLocalizations.of(context)!.errorFetching}: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _fetchGeminiSuggestion(String caseText) async {
    const apiKey = 'AIzaSyAl2ZZno-C2hmXh58-1hHoXAJtUJqLjl3Q'; // Replace with your actual API key
    const apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final prompt = '''
You are a legal expert specializing in Indian law. Analyze this case: "$caseText"

Provide a detailed legal analysis with these exact sections:

**Understanding of the Case**:
- Provide a clear summary of the legal issue based on the case description

**Laws in Your Favor**:
- List specific Indian laws, sections, and provisions that support the case
- Include relevant IPC sections, civil laws, or constitutional rights
- For example: "Section 378 IPC - Theft", "Section 420 IPC - Cheating", etc.

**Laws Against Your Case**:
- Identify potential legal challenges or opposing laws
- Mention any limitations or exceptions that might apply

**Procedures to Follow**:
- List specific legal procedures to follow
- Include filing requirements, documentation needed, and timelines
- Mention relevant authorities (police, courts, tribunals)

**Actionable Suggestions**:
- Provide practical steps the person should take immediately
- Include evidence collection, documentation, and next actions

Respond in ${isEnglish ? 'English' : 'Hindi'}. Be specific about Indian laws and procedures. If the case description is unclear, ask for more details but still provide general guidance based on common legal scenarios.
''';
    final requestBody = jsonEncode({
      'contents': [
        {'parts': [{'text': prompt}]}
      ],
      'generationConfig': {
        'temperature': 0.5,
        'topK': 40,
        'topP': 0.95,
        'maxOutputTokens': 512,
      },
    });
    final response = await http.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: requestBody,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final generatedText = data['candidates'][0]['content']['parts'][0]['text'] as String;
      print('Generated Text: $generatedText'); // Debug the raw response
      
      // Improved parsing with better fallbacks
      String understanding = _getDefaultUnderstanding(caseText, isEnglish);
      String lawsInFavor = _getDefaultLawsInFavor(caseText, isEnglish);
      String lawsAgainst = _getDefaultLawsAgainst(caseText, isEnglish);
      String procedures = _getDefaultProcedures(caseText, isEnglish);
      String suggestions = _getDefaultSuggestions(caseText, isEnglish);
      
      // Try to parse the AI response
      final sections = generatedText.split('**');
      for (int i = 0; i < sections.length - 1; i++) {
        final section = sections[i].trim();
        final nextSection = sections[i + 1].trim();
        
        if (section.contains('Understanding of the Case') || section.contains('आपके मामले को समझना')) {
          understanding = _extractContent(nextSection);
        } else if (section.contains('Laws in Your Favor') || section.contains('आपके पक्ष में कानून')) {
          lawsInFavor = _extractContent(nextSection);
        } else if (section.contains('Laws Against Your Case') || section.contains('आपके मामले के खिलाफ कानून')) {
          lawsAgainst = _extractContent(nextSection);
        } else if (section.contains('Procedures to Follow') || section.contains('पालन करने की प्रक्रियाएँ')) {
          procedures = _extractContent(nextSection);
        } else if (section.contains('Actionable Suggestions') || section.contains('कार्यशील सुझाव')) {
          suggestions = _extractContent(nextSection);
        }
      }
      
      // Format the content
      understanding = _formatContent(understanding, isEnglish);
      lawsInFavor = _formatContent(lawsInFavor, isEnglish);
      lawsAgainst = _formatContent(lawsAgainst, isEnglish);
      procedures = _formatContent(procedures, isEnglish);
      suggestions = _formatContent(suggestions, isEnglish);
      return '''
${isEnglish ? 'Legal Analysis' : 'कानूनी विश्लेषण'}
${isEnglish ? 'Understanding Your Case' : 'आपके मामले को समझना'}
$understanding
${isEnglish ? 'Laws in Your Favor' : 'आपके पक्ष में कानून'}
$lawsInFavor
${isEnglish ? 'Laws Against Your Case' : 'आपके मामले के खिलाफ कानून'}
$lawsAgainst
${isEnglish ? 'Procedures to Follow' : 'पालन करने की प्रक्रियाएँ'}
$procedures
${isEnglish ? 'Actionable Suggestions' : 'कार्यशील सुझाव'}
$suggestions
      ''';
    } else {
      throw Exception('Failed to fetch suggestion: ${response.statusCode} - ${response.body}');
    }
  }

  @override
  void dispose() {
    _caseController.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.legalAdvice),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.enterCaseDetails,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _caseController,
                      decoration: InputDecoration(
                        hintText: localizations.enterCaseDetailsHint,
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _isListening ? _stopListening : _startListening,
                          icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                          label: Text(_isListening
                              ? localizations.stopRecording
                              : localizations.record),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isListening ? Colors.red : Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _submitCase,
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(localizations.getSuggestion),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_suggestionResult != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.legalSuggestions,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 10),
                  _buildSuggestionSection('Understanding Your Case', _extractSection('Understanding Your Case')),
                  _buildSuggestionSection('Laws in Your Favor', _extractSection('Laws in Your Favor')),
                  _buildSuggestionSection('Laws Against Your Case', _extractSection('Laws Against Your Case')),
                  _buildSuggestionSection('Procedures to Follow', _extractSection('Procedures to Follow')),
                  _buildSuggestionSection('Actionable Suggestions', _extractSection('Actionable Suggestions')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionSection(String sectionTitle, String content) {
    final localizations = AppLocalizations.of(context)!;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    String title;
    switch (sectionTitle) {
      case 'Understanding Your Case':
        title = isEnglish ? localizations.understandingCase : localizations.understandingCaseHindi;
        break;
      case 'Laws in Your Favor':
        title = isEnglish ? localizations.lawsInFavor : localizations.lawsInFavorHindi;
        break;
      case 'Laws Against Your Case':
        title = isEnglish ? localizations.lawsAgainstCase : localizations.lawsAgainstCaseHindi;
        break;
      case 'Procedures to Follow':
        title = isEnglish ? localizations.proceduresToFollow : localizations.proceduresToFollowHindi;
        break;
      case 'Actionable Suggestions':
        title = isEnglish ? localizations.actionableSuggestions : localizations.actionableSuggestionsHindi;
        break;
      default:
        title = sectionTitle;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
              ),
              const SizedBox(height: 8),
              Text(
                content.isEmpty ? 'N/A' : content,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _extractSection(String title) {
    if (_suggestionResult == null) return '';
    final lines = _suggestionResult!.split('\n');
    StringBuffer content = StringBuffer();
    bool isSection = false;
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].contains(title)) {
        isSection = true;
        continue;
      }
      if (isSection) {
        if (lines[i].isEmpty || lines[i].startsWith('Legal Analysis') || lines[i].startsWith('कानूनी विश्लेषण')) {
          break;
        }
        if (content.isNotEmpty) content.write('\n');
        content.write(lines[i].trim());
      }
    }
    return content.toString();
  }

  String _extractContent(String text) {
    // Remove common prefixes and clean up the text
    text = text.replaceAll(':', '').trim();
    text = text.replaceAll('-', '•').trim();
    return text;
  }

  String _formatContent(String content, bool isEnglish) {
    if (content.isEmpty) return isEnglish ? 'No information available' : 'कोई जानकारी उपलब्ध नहीं';
    return content.replaceAll('\n', '\n• ').trim();
  }

  String _getDefaultUnderstanding(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? 'This appears to be a case of motor vehicle theft under Indian law'
        : 'यह भारतीय कानून के तहत मोटर वाहन चोरी का मामला प्रतीत होता है';
    } else if (lowerCase.contains('theft') || lowerCase.contains('चोरी')) {
      return isEnglish 
        ? 'This is a theft case under Indian Penal Code'
        : 'यह भारतीय दंड संहिता के तहत चोरी का मामला है';
    } else if (lowerCase.contains('cheat') || lowerCase.contains('धोखा')) {
      return isEnglish 
        ? 'This appears to be a case of cheating or fraud'
        : 'यह धोखाधड़ी या फ्रॉड का मामला प्रतीत होता है';
    }
    return isEnglish 
      ? 'Based on your input: $caseText'
      : 'आपके इनपुट के आधार पर: $caseText';
  }

  String _getDefaultLawsInFavor(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• Section 378 IPC - Theft\n• Section 379 IPC - Punishment for theft\n• Motor Vehicles Act, 1988'
        : '• धारा 378 आईपीसी - चोरी\n• धारा 379 आईपीसी - चोरी की सजा\n• मोटर वाहन अधिनियम, 1988';
    } else if (lowerCase.contains('theft') || lowerCase.contains('चोरी')) {
      return isEnglish 
        ? '• Section 378 IPC - Theft\n• Section 379 IPC - Punishment for theft'
        : '• धारा 378 आईपीसी - चोरी\n• धारा 379 आईपीसी - चोरी की सजा';
    } else if (lowerCase.contains('cheat') || lowerCase.contains('धोखा')) {
      return isEnglish 
        ? '• Section 420 IPC - Cheating and dishonestly inducing delivery of property\n• Section 415 IPC - Cheating'
        : '• धारा 420 आईपीसी - धोखाधड़ी और बेईमानी से संपत्ति का वितरण\n• धारा 415 आईपीसी - धोखाधड़ी';
    }
    return isEnglish 
      ? 'Consult a legal expert for specific laws applicable to your case'
      : 'आपके मामले पर लागू विशिष्ट कानूनों के लिए कानूनी विशेषज्ञ से सलाह लें';
  }

  String _getDefaultLawsAgainst(String caseText, bool isEnglish) {
    return isEnglish 
      ? '• Burden of proof lies on the complainant\n• Need to establish mens rea (criminal intent)'
      : '• सबूत का बोझ शिकायतकर्ता पर है\n• मेन्स रिया (आपराधिक इरादा) स्थापित करने की आवश्यकता';
  }

  String _getDefaultProcedures(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• File FIR at nearest police station\n• Provide vehicle registration details\n• Collect CCTV footage if available\n• Contact insurance company'
        : '• निकटतम पुलिस स्टेशन में एफआईआर दर्ज करें\n• वाहन पंजीकरण विवरण प्रदान करें\n• उपलब्ध होने पर सीसीटीवी फुटेज एकत्र करें\n• बीमा कंपनी से संपर्क करें';
    }
    return isEnglish 
      ? '• File FIR at police station\n• Gather all relevant documents\n• Consult a lawyer for legal proceedings'
      : '• पुलिस स्टेशन में एफआईआर दर्ज करें\n• सभी प्रासंगिक दस्तावेज एकत्र करें\n• कानूनी कार्यवाही के लिए वकील से सलाह लें';
  }

  String _getDefaultSuggestions(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• Immediately report to police\n• Document all expenses and losses\n• Keep copies of all documents\n• Consider hiring a lawyer for complex cases'
        : '• तुरंत पुलिस को रिपोर्ट करें\n• सभी खर्चों और नुकसान का दस्तावेजीकरण करें\n• सभी दस्तावेजों की प्रतियां रखें\n• जटिल मामलों के लिए वकील किराए पर लेने पर विचार करें';
    }
    return isEnglish 
      ? '• Gather all evidence and documents\n• Consult a qualified lawyer\n• Keep detailed records of all communications'
      : '• सभी सबूत और दस्तावेज एकत्र करें\n• योग्य वकील से सलाह लें\n• सभी संचार का विस्तृत रिकॉर्ड रखें';
  }
}