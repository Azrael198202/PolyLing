import 'package:flutter/foundation.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';
import 'package:polyling_app/services/google_translate_backend.dart';
import 'package:polyling_app/services/mock_translate_backend.dart';
import 'package:polyling_app/services/translation_backend.dart';
import 'package:polyling_app/state/feature_flags.dart';

enum InputMode { text, voice, document }

class AppState extends ChangeNotifier {
  AppState() {
    _backend = _buildBackend();
    selectedTargets = [defaultTarget];
  }

  final List<Language> supportedLanguages = const [
    Language('en', 'English'),
    Language('es', 'Spanish'),
    Language('fr', 'French'),
    Language('de', 'German'),
    Language('pt', 'Portuguese'),
    Language('zh', 'Chinese'),
    Language('ja', 'Japanese'),
    Language('ko', 'Korean'),
    Language('ru', 'Russian'),
    Language('ar', 'Arabic'),
    Language('hi', 'Hindi'),
  ];

  final Language defaultTarget = const Language('en', 'English');

  late final TranslationBackend _backend;
  bool isLoading = false;
  InputMode inputMode = InputMode.text;
  Language? detectedSource;
  List<Language> selectedTargets = [];
  List<TranslationResult> results = [];

  bool get isPaidUser => FeatureFlags.enablePaidTier;

  int get targetLimit =>
      isPaidUser ? FeatureFlags.paidTargetLimit : FeatureFlags.freeTargetLimit;

  List<Language> get availableTargets => supportedLanguages
      .where((language) => !selectedTargets.contains(language))
      .toList();

  Future<void> setInputMode(InputMode mode) async {
    inputMode = mode;
    notifyListeners();
  }

  bool canAddMoreTargets() => selectedTargets.length < targetLimit;

  void addTarget(Language language) {
    if (selectedTargets.contains(language)) {
      return;
    }
    if (!canAddMoreTargets()) {
      return;
    }
    selectedTargets = [...selectedTargets, language];
    notifyListeners();
  }

  void removeTarget(Language language) {
    if (language == defaultTarget) {
      return;
    }
    selectedTargets = selectedTargets.where((item) => item != language).toList();
    notifyListeners();
  }

  Future<void> translateText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      detectedSource = null;
      results = [];
      notifyListeners();
      return;
    }
    isLoading = true;
    notifyListeners();
    try {
      detectedSource = await _backend.detectLanguage(trimmed);
      final futures = selectedTargets
          .map(
            (target) => _backend.translate(
              text: trimmed,
              targetLanguage: target,
              sourceLanguage: detectedSource,
            ),
          )
          .toList();
      results = await Future.wait(futures);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  TranslationBackend _buildBackend() {
    if (ApiConfig.googleApiKey.isNotEmpty) {
      return GoogleTranslateBackend(
        apiKey: ApiConfig.googleApiKey,
        supportedLanguages: supportedLanguages,
      );
    }
    return MockTranslateBackend(supportedLanguages: supportedLanguages);
  }
}
