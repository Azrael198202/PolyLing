import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';

class DetectedTranslation {
  const DetectedTranslation({
    required this.detectedSource,
    required this.result,
  });

  final Language detectedSource;
  final TranslationResult result;
}

abstract class TranslationBackend {
  Future<Language> detectLanguage(String text);

  Future<TranslationResult> translate({
    required String text,
    required Language targetLanguage,
    Language? sourceLanguage,
  });
}
