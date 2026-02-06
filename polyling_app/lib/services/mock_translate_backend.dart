import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';
import 'package:polyling_app/services/translation_backend.dart';

class MockTranslateBackend implements TranslationBackend {
  MockTranslateBackend({required this.supportedLanguages});

  final List<Language> supportedLanguages;

  @override
  Future<Language> detectLanguage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return _languageByCode('en');
    }
    if (RegExp(r'[\u4e00-\u9fff]').hasMatch(trimmed)) {
      return _languageByCode('zh');
    }
    if (RegExp(r'[¡¿ñáéíóú]').hasMatch(trimmed.toLowerCase())) {
      return _languageByCode('es');
    }
    if (RegExp(r'[àâçéèêëîïôûùüÿ]').hasMatch(trimmed.toLowerCase())) {
      return _languageByCode('fr');
    }
    if (RegExp(r'[а-яА-Я]').hasMatch(trimmed)) {
      return _languageByCode('ru');
    }
    return _languageByCode('en');
  }

  @override
  Future<TranslationResult> translate({
    required String text,
    required Language targetLanguage,
    Language? sourceLanguage,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return TranslationResult(language: targetLanguage, text: '');
    }
    final sourceLabel = sourceLanguage?.name ?? 'Auto';
    final placeholder =
        '[${targetLanguage.name}] $trimmed (via $sourceLabel)';
    return TranslationResult(language: targetLanguage, text: placeholder);
  }

  Language _languageByCode(String code) {
    return supportedLanguages.firstWhere(
      (language) => language.code == code,
      orElse: () => supportedLanguages.first,
    );
  }
}
