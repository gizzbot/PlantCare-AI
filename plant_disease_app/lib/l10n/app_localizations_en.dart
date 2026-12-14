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
  String get disclaimer => 'Severity is an experimental estimate of visible discoloration, not a confirmed measurement of disease severity.';

  @override
  String get noImage => 'Please select an image first';

  @override
  String get analyzing => 'Analyzing image...';

  @override
  String get tryAgain => 'Try Again';
}
