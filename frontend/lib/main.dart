import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DiseasePredictionApp());
}

class DiseasePredictionApp extends StatelessWidget {
  const DiseasePredictionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Disease Prediction',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Tailwind Slate 900
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF06B6D4), // Cyan 500
          secondary: Color(0xFF3B82F6), // Blue 500
          surface: Color(0xFF1E293B), // Slate 800
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _allSymptoms = [
    'itching', ' skin_rash', ' nodal_skin_eruptions', ' dischromic _patches', 
    ' continuous_sneezing', ' shivering', ' chills', ' watering_from_eyes', 
    ' stomach_pain', ' acidity', ' ulcers_on_tongue', ' vomiting', ' cough', 
    ' chest_pain', ' yellowish_skin', ' nausea', ' loss_of_appetite', 
    ' abdominal_pain', ' yellowing_of_eyes', ' burning_micturition', 
    ' spotting_ urination', ' passage_of_gases', ' internal_itching', 
    ' indigestion', ' muscle_wasting', ' patches_in_throat', ' high_fever', 
    ' extra_marital_contacts', ' fatigue', ' weight_loss', ' restlessness', 
    ' lethargy', ' irregular_sugar_level', ' blurred_and_distorted_vision', 
    ' obesity', ' excessive_hunger', ' increased_appetite', ' polyuria', 
    ' sunken_eyes', ' dehydration', ' diarrhoea', ' breathlessness', 
    ' family_history', ' mucoid_sputum', ' headache', ' dizziness', 
    ' loss_of_balance', ' lack_of_concentration', ' stiff_neck', ' depression', 
    ' irritability', ' visual_disturbances', ' back_pain', ' weakness_in_limbs', 
    ' neck_pain', ' weakness_of_one_body_side', ' altered_sensorium', 
    ' dark_urine', ' sweating', ' muscle_pain', ' mild_fever', 
    ' swelled_lymph_nodes', ' malaise', ' red_spots_over_body', ' joint_pain', 
    ' pain_behind_the_eyes', ' constipation', ' toxic_look_(typhos)', 
    ' belly_pain', ' yellow_urine', ' receiving_blood_transfusion', 
    ' receiving_unsterile_injections', ' coma', ' acute_liver_failure', 
    ' swelling_of_stomach', ' distention_of_abdomen', 
    ' history_of_alcohol_consumption', ' fluid_overload', ' phlegm', 
    ' throat_irritation', ' redness_of_eyes', ' sinus_pressure', 
    ' fast_heart_rate', ' rusty_sputum', ' pain_during_bowel_movements', 
    ' pain_in_anal_region', ' bloody_stool', ' irritation_in_anus', ' cramps', 
    ' bruising', ' swollen_legs', ' swollen_blood_vessels', 
    ' prominent_veins_on_calf', ' weight_gain', ' cold_hands_and_feets', 
    ' mood_swings', ' puffy_face_and_eyes', ' enlarged_thyroid', 
    ' brittle_nails', ' swollen_extremeties', ' muscle_weakness', 
    ' abnormal_menstruation', ' anxiety', ' slurred_speech', ' palpitations', 
    ' drying_and_tingling_lips', ' knee_pain', ' hip_joint_pain', 
    ' swelling_joints', ' painful_walking', ' movement_stiffness', 
    ' spinning_movements', ' unsteadiness', ' pus_filled_pimples', 
    ' blackheads', ' scurring', ' bladder_discomfort', ' foul_smell_of urine', 
    ' continuous_feel_of_urine', ' skin_peeling', ' silver_like_dusting', 
    ' small_dents_in_nails', ' inflammatory_nails', ' blister', 
    ' red_sore_around_nose', ' yellow_crust_ooze'
  ];

  final List<String> _selectedSymptoms = [];
  bool _isLoading = false;
  String? _predictedDisease;
  String? _errorMessage;
  TextEditingController? _searchController;

  String _formatSymptom(String symptom) {
    return symptom.trim().replaceAll('_', ' ').split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  Future<void> _predictDisease() async {
    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one symptom')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _predictedDisease = null;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost:8001/diagnose'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'symptoms': _selectedSymptoms}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _predictedDisease = data['disease']?.toString().trim();
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to get prediction. Error \${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Make sure the backend is running.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addSymptom(String symptom) {
    if (!_selectedSymptoms.contains(symptom)) {
      setState(() {
        _selectedSymptoms.add(symptom);
      });
    }
  }

  void _removeSymptom(String symptom) {
    setState(() {
      _selectedSymptoms.remove(symptom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background Elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                ),
              ).animate().fadeIn(duration: 1.seconds).scale(),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.secondary.withOpacity(0.15),
                ),
              ).animate().fadeIn(duration: 1.seconds, delay: 200.ms).scale(),
            ),
            
            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'AI Health',
                    style: GoogleFonts.outfit(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                        ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                    ),
                  ).animate().slideY(begin: -0.2).fadeIn(),
                  const SizedBox(height: 8),
                  Text(
                    'Select your symptoms to get a diagnosis prediction based on our ML model.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ).animate().slideY(begin: -0.2).fadeIn(delay: 100.ms),
                  const SizedBox(height: 40),
                  
                  // Autocomplete Input
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      return _allSymptoms.where((String option) {
                        return _formatSymptom(option)
                            .toLowerCase()
                            .contains(textEditingValue.text.toLowerCase());
                      });
                    },
                    displayStringForOption: _formatSymptom,
                    onSelected: (String selection) {
                      _addSymptom(selection);
                      _searchController?.clear();
                    },
                    fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                      _searchController = textEditingController;
                      return TextField(
                        controller: textEditingController,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          hintText: 'Search symptoms...',
                          prefixIcon: const Icon(Icons.search, color: Colors.white54),
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 8.0,
                          borderRadius: BorderRadius.circular(16),
                          color: Theme.of(context).colorScheme.surface,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width - 48,
                              maxHeight: 250,
                            ),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final String option = options.elementAt(index);
                                return ListTile(
                                  title: Text(_formatSymptom(option)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  onTap: () {
                                    onSelected(option);
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ).animate().fadeIn(delay: 200.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Selected Symptoms Chips
                  if (_selectedSymptoms.isNotEmpty) ...[
                    Text(
                      'Selected Symptoms (${_selectedSymptoms.length}/11):',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedSymptoms.map((symptom) {
                        return Chip(
                          label: Text(_formatSymptom(symptom)),
                          deleteIcon: const Icon(Icons.close, size: 18),
                          onDeleted: () => _removeSymptom(symptom),
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
                        ).animate().scale(duration: 200.ms);
                      }).toList(),
                    ),
                  ],
                  
                  const Spacer(),
                  
                  // Results Card
                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(),
                    ).animate().fadeIn()
                  else if (_predictedDisease != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.surface,
                            Theme.of(context).colorScheme.surface.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.fromBorderSide(BorderSide(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          width: 1,
                        )),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: -5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.medical_information, size: 48, color: Color(0xFF06B6D4)),
                          const SizedBox(height: 16),
                          Text(
                            'Predicted Condition',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _predictedDisease!,
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().slideY(begin: 0.2).fadeIn(duration: 400.ms)
                  else if (_errorMessage != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.fromBorderSide(BorderSide(color: Colors.red.withOpacity(0.3))),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ).animate().fadeIn(),
                    
                  const SizedBox(height: 24),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _predictDisease,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Predict Disease',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ).animate().slideY(begin: 0.2).fadeIn(delay: 300.ms),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
