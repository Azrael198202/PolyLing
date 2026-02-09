import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';
import 'package:file_picker/file_picker.dart';
import 'package:polyling_app/services/document_parser.dart';
import 'package:polyling_app/services/google_translate_backend.dart';
import 'package:polyling_app/services/mock_translate_backend.dart';
import 'package:polyling_app/services/translation_backend.dart';
import 'package:polyling_app/state/feature_flags.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:shared_preferences/shared_preferences.dart';

enum InputMode { text, voice, document }

class AppState extends ChangeNotifier {
  AppState() {
    _backend = _buildBackend();
    selectedTargets = [];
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

  Language defaultTarget = const Language('en', 'English');

  late final TranslationBackend _backend;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final DocumentParser _documentParser = DocumentParser();
  bool isLoading = false;
  bool isListening = false;
  InputMode inputMode = InputMode.text;
  Language? detectedSource;
  List<Language> selectedTargets = [];
  List<TranslationResult> results = [];
  String? errorMessage;
  String inputText = '';
  String? documentName;
  bool _localeInitialized = false;
  bool speechAvailable = false;
  bool isProUser = false;
  static const String _proUserKey = 'is_pro_user';

  bool get isPaidUser => FeatureFlags.enablePaidTier;

  int get targetLimit =>
      isPaidUser ? FeatureFlags.paidTargetLimit : FeatureFlags.freeTargetLimit;

  List<Language> get availableTargets => supportedLanguages
      .where(
        (language) =>
            language != defaultTarget &&
            language != detectedSource &&
            !selectedTargets.contains(language),
      )
      .toList();

  void ensureLocale(Locale locale) {
    if (_localeInitialized) {
      return;
    }
    _localeInitialized = true;
    final matched = supportedLanguages.where(
      (language) => language.code == locale.languageCode,
    );
    if (matched.isEmpty) {
      return;
    }
    final language = matched.first;
    if (language == defaultTarget) {
      return;
    }
    defaultTarget = language;
    selectedTargets =
        selectedTargets.where((target) => target != defaultTarget).toList();
    notifyListeners();
  }

  Future<void> setInputMode(InputMode mode) async {
    inputMode = mode;
    notifyListeners();
  }

  Future<bool> checkSpeechAvailable() async {
    speechAvailable = await _speech.initialize();
    notifyListeners();
    return speechAvailable;
  }

  void setInputText(String text) {
    inputText = text;
    notifyListeners();
  }

  bool canAddMoreTargets() => selectedTargets.length < targetLimit;

  void addTarget(Language language) {
    if (language == defaultTarget) {
      return;
    }
    if (detectedSource != null && language == detectedSource) {
      return;
    }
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

  Future<void> startListening() async {
    errorMessage = null;
    if (!speechAvailable) {
      speechAvailable = await _speech.initialize();
    }
    if (!speechAvailable) {
      errorMessage = 'Speech recognition unavailable.';
      notifyListeners();
      return;
    }
    isListening = true;
    notifyListeners();
    await _speech.listen(
      onResult: (result) {
        inputText = result.recognizedWords;
        notifyListeners();
      },
    );
  }

  Future<void> stopListening() async {
    if (!isListening) {
      return;
    }
    await _speech.stop();
    isListening = false;
    notifyListeners();
  }

  Future<void> startListeningForSegment({
    required void Function(String text) onFinal,
    void Function(String text)? onPartial,
  }) async {
    errorMessage = null;
    debugPrint('[Speech] startListeningForSegment');
    if (isListening) {
      debugPrint('[Speech] already listening, ignore start');
      return;
    }
    if (!speechAvailable) {
      debugPrint('[Speech] initialize...');
      speechAvailable = await _speech.initialize();
      debugPrint('[Speech] initialized=$speechAvailable');
    }
    final dynamic permissionDynamic = _speech.hasPermission;
    final bool permission = permissionDynamic is Future<bool>
        ? await permissionDynamic
        : permissionDynamic == true;
    debugPrint(
      '[Speech] available=${_speech.isAvailable} permission=$permission',
    );
    if (!speechAvailable) {
      errorMessage = 'Speech recognition unavailable.';
      debugPrint('[Speech] unavailable');
      notifyListeners();
      return;
    }
    isListening = true;
    notifyListeners();
    await _speech.cancel();
    var gotResult = false;
    Timer? watchdog;
    try {
      debugPrint('[Speech] listen start');
      await _speech.listen(
      onResult: (result) async {
        gotResult = true;
        if (result.finalResult) {
          final text = result.recognizedWords.trim();
          debugPrint('[Speech] final="$text"');
          if (text.isNotEmpty) {
            onFinal(text);
          } else {
            errorMessage = 'No speech detected. Please try again.';
            notifyListeners();
          }
          await stopListening();
        } else {
          debugPrint('[Speech] partial="${result.recognizedWords}"');
          onPartial?.call(result.recognizedWords);
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 8),
      partialResults: true,
      listenMode: stt.ListenMode.confirmation,
      );
      debugPrint('[Speech] listen invoked');
      watchdog = Timer(const Duration(seconds: 20), () async {
        if (!gotResult && isListening) {
          errorMessage = 'No speech detected. Please try again.';
          debugPrint('[Speech] watchdog timeout');
          await stopListening();
          notifyListeners();
        }
      });
    } catch (error) {
      errorMessage = error.toString();
      isListening = false;
      debugPrint('[Speech] listen error=$error');
      notifyListeners();
    } finally {
      watchdog?.cancel();
    }
  }

  Future<void> pickDocument() async {
    errorMessage = null;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'docx', 'txt'],
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.isEmpty) {
      return;
    }
    final path = result.files.single.path;
    if (path == null) {
      errorMessage = 'Unable to read file path.';
      notifyListeners();
      return;
    }
    try {
      final parsed = await _documentParser.parseFile(path);
      documentName = parsed.fileName;
      inputText = parsed.text;
      notifyListeners();
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> translateText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      detectedSource = null;
      results = [];
      errorMessage = null;
      notifyListeners();
      return;
    }
    final effectiveTargets = selectedTargets
        .where((target) => target != defaultTarget)
        .toList();
    if (effectiveTargets.isEmpty) {
      errorMessage = 'Please select at least one target language.';
      results = [];
      notifyListeners();
      return;
    }
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      detectedSource = await _backend.detectLanguage(trimmed);
      final futures = effectiveTargets.map((target) async {
        if (detectedSource != null &&
            target.code == detectedSource!.code) {
          return TranslationResult(language: target, text: trimmed);
        }
        return _backend.translate(
          text: trimmed,
          targetLanguage: target,
          sourceLanguage: detectedSource,
        );
      }).toList();
      results = await Future.wait(futures);
      errorMessage = null;
    } catch (error) {
      results = [];
      errorMessage = error.toString();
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

  Future<String> translateForTarget(
    String text,
    Language target, {
    Language? sourceHint,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    debugPrint(
      '[Translate] request chars=${trimmed.length} '
      'target=${target.code} backend=${_backend.runtimeType}',
    );
    final detected = sourceHint ?? await _backend.detectLanguage(trimmed);
    if (detected != null && detected.code == target.code) {
      return trimmed;
    }
    final result = await _backend.translate(
      text: trimmed,
      targetLanguage: target,
      sourceLanguage: detected,
    );
    return result.text;
  }

  void setProUser(bool value) {
    if (isProUser == value) {
      return;
    }
    isProUser = value;
    notifyListeners();
    _persistProUser(value);
  }

  Future<void> loadProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_proUserKey) ?? false;
    if (isProUser == value) {
      return;
    }
    isProUser = value;
    notifyListeners();
  }

  Future<void> _persistProUser(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proUserKey, value);
  }
}
