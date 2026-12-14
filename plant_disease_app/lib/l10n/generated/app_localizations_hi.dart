// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'पौधों के रोगों का पता लगाना';

  @override
  String get home => 'होम';

  @override
  String get selectPlant => 'पौधा चुनें';

  @override
  String get tomato => 'टमाटर';

  @override
  String get detectDisease => 'रोग का पता लगाएं';

  @override
  String get chooseImage => 'चित्र चुनें';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get predictionResult => 'पूर्वानुमान परिणाम';

  @override
  String get disease => 'रोग';

  @override
  String get confidence => 'विश्वास स्तर';

  @override
  String get severity => 'गंभीरता का आकलन';

  @override
  String get affectedArea => 'दिखाई देने वाले रंग परिवर्तन का अनुमान';

  @override
  String get candidateRegions => 'संभावित क्षेत्र';

  @override
  String get recommendations => 'सुझाव';

  @override
  String get causes => 'संभावित कारण';

  @override
  String get treatment => 'प्रबंधन';

  @override
  String get prevention => 'रोकथाम';

  @override
  String get healthy => 'स्वस्थ';

  @override
  String get low => 'कम';

  @override
  String get moderate => 'मध्यम';

  @override
  String get high => 'अधिक';

  @override
  String get language => 'भाषा';

  @override
  String get disclaimer =>
      'यह दिखाई देने वाले रंग परिवर्तन का प्रायोगिक अनुमान है, रोग की गंभीरता का प्रमाणित माप नहीं।';

  @override
  String get noImage => 'कृपया पहले एक चित्र चुनें';

  @override
  String get analyzing => 'चित्र का विश्लेषण हो रहा है...';

  @override
  String get tryAgain => 'पुनः प्रयास करें';

  @override
  String get welcomeMessage => 'PlantCare AI में आपका स्वागत है';

  @override
  String get homeDescription =>
      'डीप लर्निंग का उपयोग करके पौधों के रोगों का पता लगाएं और पत्तियों की छवियों का विश्लेषण करें।';

  @override
  String get tomatoAvailable => 'रोग पहचान के लिए उपलब्ध';

  @override
  String get futurePlants => 'अन्य पौधे भविष्य के अपडेट में उपलब्ध होंगे।';

  @override
  String get continueButton => 'जारी रखें';

  @override
  String get poweredBy => 'डीप लर्निंग द्वारा संचालित';

  @override
  String get selectTomatoLeafImage => 'टमाटर के पत्ते की छवि चुनें';

  @override
  String get chooseImageDescription => 'अपनी गैलरी से छवि चुनें या फोटो लें।';

  @override
  String get noImageSelected => 'कोई छवि नहीं चुनी गई';

  @override
  String get loadingModel => 'पौधों के रोग पहचान मॉडल को लोड किया जा रहा है...';

  @override
  String get detectedCondition => 'पहचानी गई स्थिति';

  @override
  String get classProbabilities => 'वर्ग संभावनाएँ';

  @override
  String get fieldValidationNote =>
      'नोट: भविष्यवाणियाँ प्रशिक्षित PlantVillage टमाटर छवि वर्गों पर आधारित हैं। खेत की वास्तविक परिस्थितियों में अभी इनका सत्यापन नहीं हुआ है।';

  @override
  String get visibleDiscoloration => 'अनुमानित दिखाई देने वाला रंग परिवर्तन';

  @override
  String get estimatedCategory => 'अनुमानित श्रेणी';

  @override
  String get diseaseInformation => 'रोग की जानकारी और प्रबंधन';

  @override
  String get possibleCause => 'संभावित कारण';

  @override
  String get noRecommendations => 'कोई सुझाव उपलब्ध नहीं है।';

  @override
  String get bacterialSpot => 'बैक्टीरियल स्पॉट';

  @override
  String get earlyBlight => 'अर्ली ब्लाइट';

  @override
  String get lateBlight => 'लेट ब्लाइट';

  @override
  String get yellowLeafCurlVirus => 'टमाटर पीला पत्ती मरोड़ वायरस';

  @override
  String get modelLoadError => 'मॉडल लोड नहीं किया जा सका';

  @override
  String get recommendationLoadError => 'सुझाव लोड नहीं किए जा सके';

  @override
  String get imageSelectionFailed => 'छवि चुनने में विफलता';

  @override
  String get detectionFailed => 'रोग पहचान विफल रही';
}
