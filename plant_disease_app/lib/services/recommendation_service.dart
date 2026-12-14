
import 'dart:convert';
import 'package:flutter/services.dart';

class DiseaseRecommendation {
  final String name;
  final String cause;
  final List<String> actions;
  final String prevention;

  DiseaseRecommendation({
    required this.name,
    required this.cause,
    required this.actions,
    required this.prevention,
  });

  factory DiseaseRecommendation.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiseaseRecommendation(
      name: json['name'],
      cause: json['cause'],
      actions: List<String>.from(json['actions']),
      prevention: json['prevention'],
    );
  }
}

class RecommendationService {
  Map<String, dynamic>? _recommendations;
  String _loadedLanguage = '';

  Future<void> loadRecommendations([
    String languageCode = 'en',
  ]) async {
    const supportedLanguages = ['en', 'kn', 'hi', 'ta', 'te'];

    final language = supportedLanguages.contains(languageCode)
        ? languageCode
        : 'en';

    if (_recommendations != null &&
        _loadedLanguage == language) {
      return;
    }

    final data = await rootBundle.loadString(
      'assets/data/recommendations_$language.json',
    );

    _recommendations =
        Map<String, dynamic>.from(jsonDecode(data));

    _loadedLanguage = language;
  }

  DiseaseRecommendation? getRecommendation(String diseaseKey) {
    if (_recommendations == null) {
      throw Exception('Recommendations have not been loaded.');
    }

    final data = _recommendations![diseaseKey];

    if (data == null) return null;

    return DiseaseRecommendation.fromJson(
      Map<String, dynamic>.from(data),
    );
  }
}
