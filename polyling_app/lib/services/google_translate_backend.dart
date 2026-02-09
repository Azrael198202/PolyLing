import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:http/http.dart' as http;
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/models/translation_result.dart';
import 'package:polyling_app/services/translation_backend.dart';

class GoogleTranslateBackend implements TranslationBackend {
  GoogleTranslateBackend({
    required this.apiKey,
    required this.supportedLanguages,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final List<Language> supportedLanguages;
  final http.Client _client;
  final HtmlUnescape _unescape = HtmlUnescape();

  @override
  Future<Language> detectLanguage(String text) async {
    debugPrint(
      '[GoogleTranslate] detectLanguage chars=${text.length}',
    );
    final response = await _client.post(
      Uri.parse(
        'https://translation.googleapis.com/language/translate/v2/detect?key=$apiKey',
      ),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'q': text}),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Detect failed: ${response.statusCode} ${response.body}',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final detections =
        decoded['data']['detections'] as List<dynamic>? ?? const [];
    final top = (detections.isNotEmpty ? detections.first : const []) as List;
    final languageCode = (top.isNotEmpty ? top.first['language'] : 'en') as String;
    return _languageByCode(languageCode);
  }

  @override
  Future<TranslationResult> translate({
    required String text,
    required Language targetLanguage,
    Language? sourceLanguage,
  }) async {
    debugPrint(
      '[GoogleTranslate] translate chars=${text.length} '
      'target=${targetLanguage.code} '
      'source=${sourceLanguage?.code ?? "auto"}',
    );
    final response = await _client.post(
      Uri.parse('https://translation.googleapis.com/language/translate/v2?key=$apiKey'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'q': text,
        'target': targetLanguage.code,
        if (sourceLanguage != null) 'source': sourceLanguage.code,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Translate failed: ${response.statusCode} ${response.body}',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final translations =
        decoded['data']['translations'] as List<dynamic>? ?? const [];
    final translatedText =
        translations.isNotEmpty ? translations.first['translatedText'] as String : '';
    return TranslationResult(
      language: targetLanguage,
      text: _unescape.convert(translatedText),
    );
  }

  Language _languageByCode(String code) {
    return supportedLanguages.firstWhere(
      (language) => language.code == code,
      orElse: () => supportedLanguages.first,
    );
  }
}
