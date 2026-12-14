import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/prediction_service.dart';
import 'services/recommendation_service.dart';
import 'services/severity_service.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/generated/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlantDiseaseApp());
}

class PlantDiseaseApp extends StatefulWidget {
  const PlantDiseaseApp({super.key});

  @override
  State<PlantDiseaseApp> createState() => _PlantDiseaseAppState();
}

class _PlantDiseaseAppState extends State<PlantDiseaseApp> {
  Locale _locale = const Locale('en');

  void _changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PlantCare AI',
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('kn'),
        Locale('hi'),
        Locale('ta'),
        Locale('te'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        onLocaleChanged: _changeLanguage,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const HomeScreen({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedPlant = 'Tomato';

  @override
  
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
   
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        actions: [
          languageSelector(context, widget.onLocaleChanged),
          const SizedBox(width: 8),
        ],
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        title: const Text('PlantCare AI'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text(
              l10n.welcomeMessage,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.homeDescription,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 30),
            Text(
              l10n.selectPlant,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () => setState(() => selectedPlant = 'Tomato'),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.eco,
                      size: 45,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tomato,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(l10n.tomatoAvailable),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              l10n.futurePlants,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetectionScreen(
                        onLocaleChanged: widget.onLocaleChanged,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  l10n.continueButton,
                  style: const TextStyle(fontSize: 17),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Center(
              child: Text(
                l10n.poweredBy,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
Widget languageSelector(
  BuildContext context,
  ValueChanged<Locale> onChanged,
) {
  final currentLocale = Localizations.localeOf(context);

  const languages = {
    'en': 'English',
    'kn': 'ಕನ್ನಡ',
    'hi': 'हिन्दी',
    'ta': 'தமிழ்',
    'te': 'తెలుగు',
  };

  return DropdownButtonHideUnderline(
    child: DropdownButton<Locale>(
      value: currentLocale,
      dropdownColor: Colors.green.shade800,
      iconEnabledColor: Colors.white,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      items: languages.entries.map((entry) {
        return DropdownMenuItem<Locale>(
          value: Locale(entry.key),
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (locale) {
        if (locale != null) {
          onChanged(locale);
        }
      },
    ),
  );
}

class DetectionScreen extends StatefulWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const DetectionScreen({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final ImagePicker _picker = ImagePicker();
  final RecommendationService _recommendationService =
    RecommendationService();

  DiseaseRecommendation? _recommendation;
  String? _recommendationError;
  final SeverityService _severityService = SeverityService();
  final PredictionService _predictionService = PredictionService();

  Uint8List? _imageBytes;
  PredictionResult? _result;

  bool _modelLoading = true;
  bool _predicting = false;
  String? _error;
  SeverityResult? _severityResult;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _predictionService.loadModel();

      

      if (!mounted) return;

      setState(() {
        _modelLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _modelLoading = false;
        _error = 'Could not load model: $e';
      });
    }
  }

  Future<void> _selectImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 95,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _result = null;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Image selection failed: $e');
    }
  }

  Future<void> _detectDisease() async {
  if (_imageBytes == null || _modelLoading || _predicting) return;

  setState(() {
    _predicting = true;
    _error = null;
    _result = null;
    _severityResult = null;
  });

  try {
    final languageCode =
        Localizations.localeOf(context).languageCode;

    await _recommendationService.loadRecommendations(languageCode);
    final prediction =
        await _predictionService.predict(_imageBytes!);

    final severity =
        await _severityService.estimate(_imageBytes!);

    if (!mounted) return;

    setState(() {
      _result = prediction;
      _severityResult = severity;

      _recommendation =
          _recommendationService.getRecommendation(
        prediction.disease,
      );

      _predicting = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _error = 'Detection failed: $e';
      _predicting = false;
    });
  }
}

  
String _formatDisease(String name, AppLocalizations l10n) {
  switch (name) {
    case 'Tomato___Bacterial_spot':
      return l10n.bacterialSpot;

    case 'Tomato___Early_blight':
      return l10n.earlyBlight;

    case 'Tomato___Late_blight':
      return l10n.lateBlight;

    case 'Tomato___Tomato_Yellow_Leaf_Curl_Virus':
      return l10n.yellowLeafCurlVirus;

    case 'Tomato___healthy':
      return l10n.healthy;

    default:
      return name
          .replaceFirst('Tomato___', '')
          .replaceAll('_', ' ');
  }
}


  @override
  void dispose() {
    _predictionService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        actions: [
          languageSelector(context, widget.onLocaleChanged),
          const SizedBox(width: 8),
        ],
        
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        title: const Text('Tomato Disease Detection'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select a Tomato Leaf Image',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose an image from your gallery or take a photograph.',
            ),
            const SizedBox(height: 20),

            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              clipBehavior: Clip.antiAlias,
              child: _imageBytes == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo,
                            size: 65, color: Colors.green),
                        SizedBox(height: 12),
                        Text('No image selected'),
                      ],
                    )
                  : Image.memory(
                      _imageBytes!,
                      fit: BoxFit.contain,
                    ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _modelLoading
                        ? null
                        : () => _selectImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _modelLoading
                        ? null
                        : () => _selectImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            if (_modelLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('Loading disease detection model...'),
                  ],
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _imageBytes == null || _predicting
                    ? null
                    : _detectDisease,
                icon: const Icon(Icons.search),
                label: Text(
                  _predicting ? 'Analyzing...' : 'Detect Disease',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),

            if (_error != null) ...[
              const SizedBox(height: 15),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ],

            if (_result != null) ...[
              const SizedBox(height: 25),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prediction Result',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 25),
                      const Text('Detected condition'),
                      const SizedBox(height: 6),
                      Text(
                        _formatDisease(_result!.disease, l10n),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text('Model confidence'),
                      const SizedBox(height: 6),
                      Text(
                        '${_result!.confidence.toStringAsFixed(2)}%',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Class probabilities',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ..._result!.scores.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDisease(entry.key, l10n),
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: (entry.value / 100).clamp(0.0, 1.0),
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade200,
                                color: Colors.green,
                              ),
                              Text(
                                '${entry.value.toStringAsFixed(2)}%',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      const Text(
                        'Note: Predictions are based on the trained '
                        'PlantVillage tomato image classes. Field '
                        'performance has not yet been validated.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
const Divider(),
const SizedBox(height: 12),

if (_severityResult != null) ...[
  const Text(
    'Estimated Visible Discoloration',
    style: TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 12),

  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text('Affected leaf area'),
      Text(
        '${_severityResult!.affectedPercentage.toStringAsFixed(2)}%',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    ],
  ),

  const SizedBox(height: 12),

  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text('Estimated category'),
      Text(
        _formatSeverity(_severityResult!.severity, l10n),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ],
  ),

  const SizedBox(height: 10),

  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text('Candidate regions'),
      Text(
        '${_severityResult!.candidateRegions}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),

  const SizedBox(height: 12),

  Text(
    _severityResult!.note,
    style: const TextStyle(
      fontSize: 12,
      color: Colors.grey,
    ),
  ),

  const SizedBox(height: 20),
  const Divider(),
  const SizedBox(height: 12),
],

const Text(
  'Disease Information & Management',
  style: TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.bold,
  ),
),


if (_recommendationError != null)
  Text(
    _recommendationError!,
    style: const TextStyle(color: Colors.red),
  )
else if (_recommendation == null)
  const Text('No recommendations available.')
else ...[
  const SizedBox(height: 12),

  const Text(
    'Possible Cause',
    style: TextStyle(fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 5),
  Text(_recommendation!.cause),

  const SizedBox(height: 18),

  const Text(
    'Recommended Management',
    style: TextStyle(fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 8),

  ..._recommendation!.actions.map(
    (action) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(action)),
        ],
      ),
    ),
  ),

  const SizedBox(height: 12),

  const Text(
    'Prevention',
    style: TextStyle(fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 5),
  Text(_recommendation!.prevention),
],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

String _formatSeverity(String severity, AppLocalizations l10n) {
  switch (severity.toLowerCase()) {
    case 'low':
      return l10n.low;
    case 'moderate':
      return l10n.moderate;
    case 'high':
      return l10n.high;
    default:
      return severity;
  }
}

}
