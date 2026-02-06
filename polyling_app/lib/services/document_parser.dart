import 'dart:io';

import 'package:docx_to_text/docx_to_text.dart';
import 'package:flutter_pdf_text/flutter_pdf_text.dart';

class DocumentParseResult {
  const DocumentParseResult({
    required this.text,
    required this.fileName,
  });

  final String text;
  final String fileName;
}

class DocumentParser {
  Future<DocumentParseResult> parseFile(String path) async {
    final file = File(path);
    final name = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'document';
    final extension = name.split('.').last.toLowerCase();
    if (extension == 'pdf') {
      final doc = await PDFDoc.fromFile(file);
      final text = await doc.text;
      return DocumentParseResult(text: text, fileName: name);
    }
    if (extension == 'docx') {
      final bytes = await file.readAsBytes();
      final text = await docxToText(bytes);
      return DocumentParseResult(text: text, fileName: name);
    }
    if (extension == 'txt') {
      final text = await file.readAsString();
      return DocumentParseResult(text: text, fileName: name);
    }
    return DocumentParseResult(text: '', fileName: name);
  }
}
