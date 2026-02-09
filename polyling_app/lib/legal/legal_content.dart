import 'package:flutter/widgets.dart';

import 'copyright_content.dart';
import 'privacy_content.dart';
import 'security_content.dart';

enum LegalType { copyright, privacy, security }

class LegalContent {
  const LegalContent({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

LegalContent getLegalContent(LegalType type, Locale locale) {
  final lang = locale.languageCode.toLowerCase();
  switch (type) {
    case LegalType.copyright:
      return copyrightContentFor(lang);
    case LegalType.privacy:
      return privacyContentFor(lang);
    case LegalType.security:
      return securityContentFor(lang);
  }
}
