import 'package:flutter/material.dart';
import '../config/env.dart';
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
  Map<String, String> _suggestionResults = {};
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
      final results = await _fetchGeminiSuggestion(caseText);
      if (mounted) {
        setState(() {
          _suggestionResults = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _suggestionResults = {
            'understanding': 'Error fetching suggestions: $e',
            'lawsInFavor': 'Error fetching suggestions: $e',
            'lawsAgainst': 'Error fetching suggestions: $e',
            'procedures': 'Error fetching suggestions: $e',
            'suggestions': 'Error fetching suggestions: $e',
          };
          _isLoading = false;
        });
      }
    }
  }

  Future<Map<String, String>> _fetchGeminiSuggestion(String caseText) async {
    // Hardcoded Gemini key removed. It now comes from env.json (git-ignored).
    const apiKey = Env.geminiApiKey;
    const apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    
    // Enhanced prompt for better structured responses
    final prompt = '''
You are an expert Indian legal advisor with deep knowledge of Indian Penal Code (IPC), Civil Laws, and Constitutional Rights. Analyze this legal case: "$caseText"

Provide a comprehensive legal analysis in a natural, flowing format. Include all the following information in a well-structured response:

**UNDERSTANDING YOUR CASE:**
Provide a clear, detailed summary of the legal issue based on the case description. Identify the type of case (criminal/civil/constitutional) and key legal points.

**LAWS IN YOUR FAVOR:**
List specific Indian laws, sections, and provisions that support the case. Include relevant IPC sections, civil laws, or constitutional rights. Be specific with section numbers and brief explanations.

**LAWS AGAINST YOUR CASE:**
Identify potential legal challenges, opposing laws, or limitations that might apply. Mention any exceptions or defenses the other party might use.

**PROCEDURES TO FOLLOW:**
List specific legal procedures step-by-step. Include filing requirements, documentation needed, timelines, and relevant authorities (police, courts, tribunals).

**ACTIONABLE SUGGESTIONS:**
Provide practical, immediate steps the person should take. Include evidence collection, documentation, and next actions with specific timeframes.

IMPORTANT: 
- Respond in ${isEnglish ? 'English' : 'Hindi'}
- Be specific about Indian laws and procedures
- Use bullet points for clarity
- If the case description is unclear, ask for more details but still provide general guidance
- Focus on practical, actionable advice
- Include relevant section numbers from IPC, Civil Laws, or other applicable statutes
- Make the response natural and flowing, not just a list of points
''';

    final requestBody = jsonEncode({
      'contents': [
        {'parts': [{'text': prompt}]}
      ],
      'generationConfig': {
        'temperature': 0.3, // Lower temperature for more consistent responses
        'topK': 40,
        'topP': 0.95,
        'maxOutputTokens': 1024, // Increased for more detailed responses
      },
    });

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json', 'x-goog-api-key': apiKey},
      body: requestBody,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final generatedText = data['candidates'][0]['content']['parts'][0]['text'] as String;
      print('Generated Text: $generatedText'); // Debug the raw response
      
      // Parse the response into structured sections
      return _parseGeminiResponse(generatedText, caseText, isEnglish);
    } else {
      throw Exception('Failed to fetch suggestion: ${response.statusCode} - ${response.body}');
    }
  }

  Map<String, String> _parseGeminiResponse(String response, String caseText, bool isEnglish) {
    // Initialize with default values
    Map<String, String> results = {
      'understanding': _getDefaultUnderstanding(caseText, isEnglish),
      'lawsInFavor': _getDefaultLawsInFavor(caseText, isEnglish),
      'lawsAgainst': _getDefaultLawsAgainst(caseText, isEnglish),
      'procedures': _getDefaultProcedures(caseText, isEnglish),
      'suggestions': _getDefaultSuggestions(caseText, isEnglish),
    };

    print('Raw response: $response'); // Debug log

    // First, try to parse using the exact section headers from the prompt
    final sections = response.split('**');
    
    for (int i = 0; i < sections.length - 1; i++) {
      final section = sections[i].trim();
      final nextSection = sections[i + 1].trim();
      
      print('Section $i: "$section"'); // Debug log
      print('Next section $i: "$nextSection"'); // Debug log
      
      if (section.contains('UNDERSTANDING YOUR CASE') || 
          section.contains('आपके मामले को समझना') ||
          section.contains('Understanding Your Case')) {
        results['understanding'] = _extractContent(nextSection);
        print('Found understanding: ${results['understanding']}'); // Debug log
      } else if (section.contains('LAWS IN YOUR FAVOR') || 
                 section.contains('आपके पक्ष में कानून') ||
                 section.contains('Laws in Your Favor')) {
        results['lawsInFavor'] = _extractContent(nextSection);
        print('Found laws in favor: ${results['lawsInFavor']}'); // Debug log
      } else if (section.contains('LAWS AGAINST YOUR CASE') || 
                 section.contains('आपके मामले के खिलाफ कानून') ||
                 section.contains('Laws Against Your Case')) {
        results['lawsAgainst'] = _extractContent(nextSection);
        print('Found laws against: ${results['lawsAgainst']}'); // Debug log
      } else if (section.contains('PROCEDURES TO FOLLOW') || 
                 section.contains('पालन करने की प्रक्रियाएँ') ||
                 section.contains('Procedures to Follow')) {
        results['procedures'] = _extractContent(nextSection);
        print('Found procedures: ${results['procedures']}'); // Debug log
      } else if (section.contains('ACTIONABLE SUGGESTIONS') || 
                 section.contains('कार्यशील सुझाव') ||
                 section.contains('Actionable Suggestions')) {
        results['suggestions'] = _extractContent(nextSection);
        print('Found suggestions: ${results['suggestions']}'); // Debug log
      }
    }

    // If no sections were found, try alternative parsing
    bool foundAnySection = false;
    for (String value in results.values) {
      if (value != _getDefaultUnderstanding(caseText, isEnglish) &&
          value != _getDefaultLawsInFavor(caseText, isEnglish) &&
          value != _getDefaultLawsAgainst(caseText, isEnglish) &&
          value != _getDefaultProcedures(caseText, isEnglish) &&
          value != _getDefaultSuggestions(caseText, isEnglish)) {
        foundAnySection = true;
        break;
      }
    }

    if (!foundAnySection) {
      print('No sections found, trying alternative parsing...'); // Debug log
      
      // Try parsing by looking for specific patterns in the response
      final lines = response.split('\n');
      String currentSection = '';
      StringBuffer currentContent = StringBuffer();
      
      for (String line in lines) {
        line = line.trim();
        if (line.isEmpty) continue;
        
        if (line.contains('**Understanding Your Case**') || 
            line.contains('**UNDERSTANDING YOUR CASE**') ||
            line.contains('Understanding Your Case')) {
          if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
            _updateResults(results, currentSection, currentContent.toString(), isEnglish);
          }
          currentSection = 'understanding';
          currentContent.clear();
        } else if (line.contains('**Laws in Your Favor**') || 
                   line.contains('**LAWS IN YOUR FAVOR**') ||
                   line.contains('Laws in Your Favor')) {
          if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
            _updateResults(results, currentSection, currentContent.toString(), isEnglish);
          }
          currentSection = 'lawsInFavor';
          currentContent.clear();
        } else if (line.contains('**Laws Against Your Case**') || 
                   line.contains('**LAWS AGAINST YOUR CASE**') ||
                   line.contains('Laws Against Your Case')) {
          if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
            _updateResults(results, currentSection, currentContent.toString(), isEnglish);
          }
          currentSection = 'lawsAgainst';
          currentContent.clear();
        } else if (line.contains('**Procedures to Follow**') || 
                   line.contains('**PROCEDURES TO FOLLOW**') ||
                   line.contains('Procedures to Follow')) {
          if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
            _updateResults(results, currentSection, currentContent.toString(), isEnglish);
          }
          currentSection = 'procedures';
          currentContent.clear();
        } else if (line.contains('**Actionable Suggestions**') || 
                   line.contains('**ACTIONABLE SUGGESTIONS**') ||
                   line.contains('Actionable Suggestions')) {
          if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
            _updateResults(results, currentSection, currentContent.toString(), isEnglish);
          }
          currentSection = 'suggestions';
          currentContent.clear();
        } else if (currentSection.isNotEmpty) {
          if (currentContent.isNotEmpty) currentContent.write('\n');
          currentContent.write(line);
        }
      }
      
      // Don't forget the last section
      if (currentSection.isNotEmpty && currentContent.isNotEmpty) {
        _updateResults(results, currentSection, currentContent.toString(), isEnglish);
      }
    }

    // Format all content
    results.forEach((key, value) {
      results[key] = _formatContent(value, isEnglish);
    });

    print('Final results: $results'); // Debug log
    return results;
  }

  void _updateResults(Map<String, String> results, String section, String content, bool isEnglish) {
    if (content.trim().isNotEmpty) {
      results[section] = content.trim();
      print('Updated $section: ${results[section]}'); // Debug log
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
        elevation: 2,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Input Section
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.edit_note, color: Colors.teal, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                localizations.enterCaseDetails,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _caseController,
                            decoration: InputDecoration(
                              hintText: localizations.enterCaseDetailsHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.teal.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.teal, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            maxLines: 4,
                          ),
                          const SizedBox(height: 16),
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
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: _isLoading ? null : _submitCase,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Text(localizations.getSuggestion),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Legal Analysis Section
                  if (_suggestionResults.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.gavel, color: Colors.teal, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'Legal Analysis',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Display all legal information in a flowing format
                        _buildLegalAnalysisCard(),
                      ],
                    ),
                  
                  // Bottom padding for floating button
                  const SizedBox(height: 150),
                ],
              ),
            ),
            // Fixed floating action button at bottom center
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                child: Center(
                  child: FloatingActionButton(
                    onPressed: _isListening ? _stopListening : _startListening,
                    backgroundColor: _isListening ? Colors.red : Colors.teal,
                    elevation: 8,
                    child: Icon(_isListening ? Icons.mic_off : Icons.mic, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalAnalysisCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.teal.withOpacity(0.1), Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Understanding Your Case
              if (_suggestionResults['understanding']?.isNotEmpty == true) ...[
                _buildInfoSection(
                  'Case Understanding',
                  _suggestionResults['understanding']!,
                  Icons.info_outline,
                  Colors.blue,
                ),
                const SizedBox(height: 20),
              ],
              
              // Laws in Your Favor
              if (_suggestionResults['lawsInFavor']?.isNotEmpty == true) ...[
                _buildInfoSection(
                  'Laws in Your Favor',
                  _suggestionResults['lawsInFavor']!,
                  Icons.gavel,
                  Colors.green,
                ),
                const SizedBox(height: 20),
              ],
              
              // Laws Against Your Case
              if (_suggestionResults['lawsAgainst']?.isNotEmpty == true) ...[
                _buildInfoSection(
                  'Laws Against Your Case',
                  _suggestionResults['lawsAgainst']!,
                  Icons.warning_amber_outlined,
                  Colors.orange,
                ),
                const SizedBox(height: 20),
              ],
              
              // Procedures to Follow
              if (_suggestionResults['procedures']?.isNotEmpty == true) ...[
                _buildInfoSection(
                  'Procedures to Follow',
                  _suggestionResults['procedures']!,
                  Icons.checklist,
                  Colors.purple,
                ),
                const SizedBox(height: 20),
              ],
              
              // Actionable Suggestions
              if (_suggestionResults['suggestions']?.isNotEmpty == true) ...[
                _buildInfoSection(
                  'Actionable Suggestions',
                  _suggestionResults['suggestions']!,
                  Icons.lightbulb_outline,
                  Colors.teal,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, String content, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  String _extractContent(String text) {
    // Remove common prefixes and clean up the text
    text = text.replaceAll(':', '').trim();
    text = text.replaceAll('-', '•').trim();
    
    // Remove markdown formatting
    text = text.replaceAll('*', '').trim();
    text = text.replaceAll('**', '').trim();
    
    // Clean up numbered lists
    text = text.replaceAll(RegExp(r'^\d+\.\s*'), '• ');
    text = text.replaceAll(RegExp(r'\n\d+\.\s*'), '\n• ');
    
    // Remove extra whitespace
    text = text.replaceAll(RegExp(r'\n\s*\n'), '\n');
    text = text.trim();
    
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
        ? 'This appears to be a case of motor vehicle theft under Indian law. The complainant has reported their vehicle being stolen, which falls under the purview of theft laws in the Indian Penal Code.'
        : 'यह भारतीय कानून के तहत मोटर वाहन चोरी का मामला प्रतीत होता है। शिकायतकर्ता ने अपने वाहन के चोरी होने की रिपोर्ट की है, जो भारतीय दंड संहिता के चोरी कानूनों के अंतर्गत आता है।';
    } else if (lowerCase.contains('theft') || lowerCase.contains('चोरी')) {
      return isEnglish 
        ? 'This is a theft case under Indian Penal Code. The complainant has reported property being stolen, which is a criminal offense punishable under IPC.'
        : 'यह भारतीय दंड संहिता के तहत चोरी का मामला है। शिकायतकर्ता ने संपत्ति के चोरी होने की रिपोर्ट की है, जो आईपीसी के तहत दंडनीय आपराधिक अपराध है।';
    } else if (lowerCase.contains('cheat') || lowerCase.contains('धोखा')) {
      return isEnglish 
        ? 'This appears to be a case of cheating or fraud under Indian law. The complainant has been deceived or defrauded, which constitutes an offense under IPC.'
        : 'यह भारतीय कानून के तहत धोखाधड़ी या फ्रॉड का मामला प्रतीत होता है। शिकायतकर्ता को धोखा दिया गया है या धोखाधड़ी की गई है, जो आईपीसी के तहत अपराध है।';
    }
    return isEnglish 
      ? 'Based on your input: $caseText. This case requires legal analysis to determine the appropriate legal framework and procedures.'
      : 'आपके इनपुट के आधार पर: $caseText। इस मामले के लिए उचित कानूनी ढांचे और प्रक्रियाओं को निर्धारित करने के लिए कानूनी विश्लेषण की आवश्यकता है।';
  }

  String _getDefaultLawsInFavor(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• Section 378 IPC - Theft: Whoever, intending to take dishonestly any moveable property out of the possession of any person without that person\'s consent, commits theft.\n• Section 379 IPC - Punishment for theft: Whoever commits theft shall be punished with imprisonment of either description for a term which may extend to three years, or with fine, or with both.\n• Motor Vehicles Act, 1988: Provides additional protection for motor vehicle related offenses.'
        : '• धारा 378 आईपीसी - चोरी: जो कोई किसी व्यक्ति की सहमति के बिना किसी भी चल संपत्ति को उस व्यक्ति के कब्जे से बेईमानी से लेने का इरादा रखता है, वह चोरी करता है।\n• धारा 379 आईपीसी - चोरी की सजा: जो कोई चोरी करता है उसे तीन साल तक की कैद या जुर्माना या दोनों से दंडित किया जाएगा।\n• मोटर वाहन अधिनियम, 1988: मोटर वाहन से संबंधित अपराधों के लिए अतिरिक्त सुरक्षा प्रदान करता है।';
    } else if (lowerCase.contains('theft') || lowerCase.contains('चोरी')) {
      return isEnglish 
        ? '• Section 378 IPC - Theft: Defines theft as dishonestly taking any moveable property out of possession without consent.\n• Section 379 IPC - Punishment for theft: Provides punishment up to 3 years imprisonment or fine or both.\n• Section 380 IPC - Theft in dwelling house: Enhanced punishment for theft in dwelling house.'
        : '• धारा 378 आईपीसी - चोरी: चोरी को बेईमानी से सहमति के बिना किसी भी चल संपत्ति को कब्जे से बाहर लेने के रूप में परिभाषित करता है।\n• धारा 379 आईपीसी - चोरी की सजा: 3 साल तक की कैद या जुर्माना या दोनों की सजा प्रदान करता है।\n• धारा 380 आईपीसी - आवासीय घर में चोरी: आवासीय घर में चोरी के लिए बढ़ी हुई सजा।';
    } else if (lowerCase.contains('cheat') || lowerCase.contains('धोखा')) {
      return isEnglish 
        ? '• Section 420 IPC - Cheating and dishonestly inducing delivery of property: Punishment up to 7 years imprisonment and fine.\n• Section 415 IPC - Cheating: Defines cheating as fraudulently or dishonestly inducing a person to deliver property or consent to retention of property.\n• Section 417 IPC - Punishment for cheating: Punishment up to 1 year imprisonment or fine or both.'
        : '• धारा 420 आईपीसी - धोखाधड़ी और बेईमानी से संपत्ति का वितरण: 7 साल तक की कैद और जुर्माना।\n• धारा 415 आईपीसी - धोखाधड़ी: धोखाधड़ी को धोखेबाजी या बेईमानी से किसी व्यक्ति को संपत्ति वितरित करने या संपत्ति के अवधारण के लिए सहमति देने के लिए प्रेरित करने के रूप में परिभाषित करता है।\n• धारा 417 आईपीसी - धोखाधड़ी की सजा: 1 साल तक की कैद या जुर्माना या दोनों।';
    }
    return isEnglish 
      ? 'Consult a legal expert for specific laws applicable to your case. The relevant laws will depend on the nature of your legal issue and the specific circumstances involved.'
      : 'आपके मामले पर लागू विशिष्ट कानूनों के लिए कानूनी विशेषज्ञ से सलाह लें। प्रासंगिक कानून आपके कानूनी मुद्दे की प्रकृति और शामिल विशिष्ट परिस्थितियों पर निर्भर करेंगे।';
  }

  String _getDefaultLawsAgainst(String caseText, bool isEnglish) {
    return isEnglish 
      ? '• Burden of proof lies on the complainant: You need to establish the case beyond reasonable doubt.\n• Need to establish mens rea (criminal intent): The prosecution must prove the accused had criminal intent.\n• Statute of limitations: Some offenses have time limits for filing complaints.\n• Evidence requirements: Strong documentary and circumstantial evidence may be required.'
      : '• सबूत का बोझ शिकायतकर्ता पर है: आपको उचित संदेह से परे मामले को स्थापित करने की आवश्यकता है।\n• मेन्स रिया (आपराधिक इरादा) स्थापित करने की आवश्यकता: अभियोजन को साबित करना होगा कि आरोपी का आपराधिक इरादा था।\n• सीमा अधिनियम: कुछ अपराधों के लिए शिकायत दर्ज करने की समय सीमा होती है।\n• सबूत की आवश्यकताएं: मजबूत दस्तावेजी और परिस्थितिजन्य सबूत की आवश्यकता हो सकती है।';
  }

  String _getDefaultProcedures(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• File FIR at nearest police station within 24 hours\n• Provide vehicle registration details, insurance documents, and purchase receipts\n• Collect CCTV footage and witness statements if available\n• Contact insurance company and file claim within stipulated time\n• Keep copies of all documents and police complaint\n• Follow up with police investigation regularly'
        : '• 24 घंटों के भीतर निकटतम पुलिस स्टेशन में एफआईआर दर्ज करें\n• वाहन पंजीकरण विवरण, बीमा दस्तावेज और खरीद रसीदें प्रदान करें\n• उपलब्ध होने पर सीसीटीवी फुटेज और गवाह बयान एकत्र करें\n• बीमा कंपनी से संपर्क करें और निर्धारित समय के भीतर दावा दर्ज करें\n• सभी दस्तावेजों और पुलिस शिकायत की प्रतियां रखें\n• पुलिस जांच के साथ नियमित रूप से फॉलो-अप करें';
    }
    return isEnglish 
      ? '• File FIR at police station within reasonable time\n• Gather all relevant documents and evidence\n• Consult a lawyer for legal proceedings and representation\n• Keep detailed records of all communications and expenses\n• Follow up with authorities regularly\n• Consider alternative dispute resolution if applicable'
      : '• उचित समय के भीतर पुलिस स्टेशन में एफआईआर दर्ज करें\n• सभी प्रासंगिक दस्तावेज और सबूत एकत्र करें\n• कानूनी कार्यवाही और प्रतिनिधित्व के लिए वकील से सलाह लें\n• सभी संचार और खर्चों का विस्तृत रिकॉर्ड रखें\n• अधिकारियों के साथ नियमित रूप से फॉलो-अप करें\n• यदि लागू हो तो वैकल्पिक विवाद समाधान पर विचार करें';
  }

  String _getDefaultSuggestions(String caseText, bool isEnglish) {
    final lowerCase = caseText.toLowerCase();
    if (lowerCase.contains('car') && lowerCase.contains('stolen')) {
      return isEnglish 
        ? '• Immediately report to police and file FIR\n• Document all expenses and losses with receipts\n• Keep copies of all documents and communications\n• Consider hiring a lawyer for complex cases or if police are uncooperative\n• Monitor social media and online marketplaces for your vehicle\n• Contact local mechanics and scrap dealers to alert them\n• Consider installing GPS tracking in future vehicles'
        : '• तुरंत पुलिस को रिपोर्ट करें और एफआईआर दर्ज करें\n• रसीदों के साथ सभी खर्चों और नुकसान का दस्तावेजीकरण करें\n• सभी दस्तावेजों और संचार की प्रतियां रखें\n• जटिल मामलों या यदि पुलिस सहयोग नहीं कर रही है तो वकील किराए पर लेने पर विचार करें\n• अपने वाहन के लिए सोशल मीडिया और ऑनलाइन मार्केटप्लेस की निगरानी करें\n• स्थानीय मैकेनिक और स्क्रैप डीलरों को सतर्क करने के लिए संपर्क करें\n• भविष्य के वाहनों में जीपीएस ट्रैकिंग स्थापित करने पर विचार करें';
    }
    return isEnglish 
      ? '• Gather all evidence and documents immediately\n• Consult a qualified lawyer for legal advice and representation\n• Keep detailed records of all communications and expenses\n• Consider filing a police complaint if it\'s a criminal matter\n• Explore alternative dispute resolution options if applicable\n• Maintain regular follow-up with authorities and legal counsel'
      : '• तुरंत सभी सबूत और दस्तावेज एकत्र करें\n• कानूनी सलाह और प्रतिनिधित्व के लिए योग्य वकील से सलाह लें\n• सभी संचार और खर्चों का विस्तृत रिकॉर्ड रखें\n• यदि यह आपराधिक मामला है तो पुलिस शिकायत दर्ज करने पर विचार करें\n• यदि लागू हो तो वैकल्पिक विवाद समाधान विकल्पों का पता लगाएं\n• अधिकारियों और कानूनी सलाहकार के साथ नियमित फॉलो-अप बनाए रखें';
  }
}