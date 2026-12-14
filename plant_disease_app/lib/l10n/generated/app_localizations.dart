import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant Disease Detection'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @selectPlant.
  ///
  /// In en, this message translates to:
  /// **'Select Plant'**
  String get selectPlant;

  /// No description provided for @tomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get tomato;

  /// No description provided for @detectDisease.
  ///
  /// In en, this message translates to:
  /// **'Detect Disease'**
  String get detectDisease;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Image'**
  String get chooseImage;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @predictionResult.
  ///
  /// In en, this message translates to:
  /// **'Prediction Result'**
  String get predictionResult;

  /// No description provided for @disease.
  ///
  /// In en, this message translates to:
  /// **'Disease'**
  String get disease;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'Severity Assessment'**
  String get severity;

  /// No description provided for @affectedArea.
  ///
  /// In en, this message translates to:
  /// **'Estimated Visible Discoloration'**
  String get affectedArea;

  /// No description provided for @candidateRegions.
  ///
  /// In en, this message translates to:
  /// **'Candidate Regions'**
  String get candidateRegions;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @causes.
  ///
  /// In en, this message translates to:
  /// **'Possible Causes'**
  String get causes;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get treatment;

  /// No description provided for @prevention.
  ///
  /// In en, this message translates to:
  /// **'Prevention'**
  String get prevention;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthy;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @moderate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get moderate;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Severity is an experimental estimate of visible discoloration, not a confirmed measurement of disease severity.'**
  String get disclaimer;

  /// No description provided for @noImage.
  ///
  /// In en, this message translates to:
  /// **'Please select an image first'**
  String get noImage;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing image...'**
  String get analyzing;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to PlantCare AI'**
  String get welcomeMessage;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'Detect plant diseases using deep learning and analyze leaf images.'**
  String get homeDescription;

  /// No description provided for @tomatoAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available for detection'**
  String get tomatoAvailable;

  /// No description provided for @futurePlants.
  ///
  /// In en, this message translates to:
  /// **'Other plants will be available in future updates.'**
  String get futurePlants;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by Deep Learning'**
  String get poweredBy;

  /// No description provided for @selectTomatoLeafImage.
  ///
  /// In en, this message translates to:
  /// **'Select a Tomato Leaf Image'**
  String get selectTomatoLeafImage;

  /// No description provided for @chooseImageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose an image from your gallery or take a photograph.'**
  String get chooseImageDescription;

  /// No description provided for @noImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get noImageSelected;

  /// No description provided for @loadingModel.
  ///
  /// In en, this message translates to:
  /// **'Loading disease detection model...'**
  String get loadingModel;

  /// No description provided for @detectedCondition.
  ///
  /// In en, this message translates to:
  /// **'Detected condition'**
  String get detectedCondition;

  /// No description provided for @classProbabilities.
  ///
  /// In en, this message translates to:
  /// **'Class probabilities'**
  String get classProbabilities;

  /// No description provided for @fieldValidationNote.
  ///
  /// In en, this message translates to:
  /// **'Note: Predictions are based on the trained PlantVillage tomato image classes. Field performance has not yet been validated.'**
  String get fieldValidationNote;

  /// No description provided for @visibleDiscoloration.
  ///
  /// In en, this message translates to:
  /// **'Estimated Visible Discoloration'**
  String get visibleDiscoloration;

  /// No description provided for @estimatedCategory.
  ///
  /// In en, this message translates to:
  /// **'Estimated category'**
  String get estimatedCategory;

  /// No description provided for @diseaseInformation.
  ///
  /// In en, this message translates to:
  /// **'Disease Information & Management'**
  String get diseaseInformation;

  /// No description provided for @possibleCause.
  ///
  /// In en, this message translates to:
  /// **'Possible Cause'**
  String get possibleCause;

  /// No description provided for @noRecommendations.
  ///
  /// In en, this message translates to:
  /// **'No recommendations available.'**
  String get noRecommendations;

  /// No description provided for @bacterialSpot.
  ///
  /// In en, this message translates to:
  /// **'Bacterial Spot'**
  String get bacterialSpot;

  /// No description provided for @earlyBlight.
  ///
  /// In en, this message translates to:
  /// **'Early Blight'**
  String get earlyBlight;

  /// No description provided for @lateBlight.
  ///
  /// In en, this message translates to:
  /// **'Late Blight'**
  String get lateBlight;

  /// No description provided for @yellowLeafCurlVirus.
  ///
  /// In en, this message translates to:
  /// **'Tomato Yellow Leaf Curl Virus'**
  String get yellowLeafCurlVirus;

  /// No description provided for @modelLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load model'**
  String get modelLoadError;

  /// No description provided for @recommendationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recommendations'**
  String get recommendationLoadError;

  /// No description provided for @imageSelectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Image selection failed'**
  String get imageSelectionFailed;

  /// No description provided for @detectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Detection failed'**
  String get detectionFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'kn', 'ta', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
