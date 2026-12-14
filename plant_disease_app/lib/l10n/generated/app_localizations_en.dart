// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plant Disease Detection';

  @override
  String get home => 'Home';

  @override
  String get selectPlant => 'Select Plant';

  @override
  String get tomato => 'Tomato';

  @override
  String get detectDisease => 'Detect Disease';

  @override
  String get chooseImage => 'Choose Image';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get predictionResult => 'Prediction Result';

  @override
  String get disease => 'Disease';

  @override
  String get confidence => 'Confidence';

  @override
  String get severity => 'Severity Assessment';

  @override
  String get affectedArea => 'Estimated Visible Discoloration';

  @override
  String get candidateRegions => 'Candidate Regions';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get causes => 'Possible Causes';

  @override
  String get treatment => 'Management';

  @override
  String get prevention => 'Prevention';

  @override
  String get healthy => 'Healthy';

  @override
  String get low => 'Low';

  @override
  String get moderate => 'Moderate';

  @override
  String get high => 'High';

  @override
  String get language => 'Language';

  @override
  String get disclaimer =>
      'Severity is an experimental estimate of visible discoloration, not a confirmed measurement of disease severity.';

  @override
  String get noImage => 'Please select an image first';

  @override
  String get analyzing => 'Analyzing image...';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get welcomeMessage => 'Welcome to PlantCare AI';

  @override
  String get homeDescription =>
      'Detect plant diseases using deep learning and analyze leaf images.';

  @override
  String get tomatoAvailable => 'Available for detection';

  @override
  String get futurePlants =>
      'Other plants will be available in future updates.';

  @override
  String get continueButton => 'Continue';

  @override
  String get poweredBy => 'Powered by Deep Learning';

  @override
  String get selectTomatoLeafImage => 'Select a Tomato Leaf Image';

  @override
  String get chooseImageDescription =>
      'Choose an image from your gallery or take a photograph.';

  @override
  String get noImageSelected => 'No image selected';

  @override
  String get loadingModel => 'Loading disease detection model...';

  @override
  String get detectedCondition => 'Detected condition';

  @override
  String get classProbabilities => 'Class probabilities';

  @override
  String get fieldValidationNote =>
      'Note: Predictions are based on the trained PlantVillage tomato image classes. Field performance has not yet been validated.';

  @override
  String get visibleDiscoloration => 'Estimated Visible Discoloration';

  @override
  String get estimatedCategory => 'Estimated category';

  @override
  String get diseaseInformation => 'Disease Information & Management';

  @override
  String get possibleCause => 'Possible Cause';

  @override
  String get noRecommendations => 'No recommendations available.';

  @override
  String get bacterialSpot => 'Bacterial Spot';

  @override
  String get earlyBlight => 'Early Blight';

  @override
  String get lateBlight => 'Late Blight';

  @override
  String get yellowLeafCurlVirus => 'Tomato Yellow Leaf Curl Virus';

  @override
  String get modelLoadError => 'Could not load model';

  @override
  String get recommendationLoadError => 'Could not load recommendations';

  @override
  String get imageSelectionFailed => 'Image selection failed';

  @override
  String get detectionFailed => 'Detection failed';
}
