import 'package:polyling_app/models/language.dart';

class TranslationResult {
  const TranslationResult({
    required this.language,
    required this.text,
  });

  final Language language;
  final String text;
}
