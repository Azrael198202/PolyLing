import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';
import 'package:polyling_app/services/translation_backend.dart';

class AiTranslateBackend implements TranslationBackend {
  @override
  Future<Language> detectLanguage(String text) {
    throw UnimplementedError('AI backend not wired yet.');
  }

  @override
  Future<TranslationResult> translate({
    required String text,
    required Language targetLanguage,
    Language? sourceLanguage,
  }) {
    throw UnimplementedError('AI backend not wired yet.');
  }
}
