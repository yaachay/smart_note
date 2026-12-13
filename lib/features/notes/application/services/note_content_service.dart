import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';

Document noteDocumentFromContent(String? content) {
  if (content == null || content.isEmpty) return Document();

  final decoded = jsonDecode(content);
  if (decoded is! List) {
    throw const FormatException('Note content must be a Quill document list.');
  }
  return Document.fromJson(decoded);
}

String noteDocumentToContent(Document document) {
  return jsonEncode(document.toDelta().toJson());
}

String notePlainText(Note note) {
  return noteDocumentFromContent(note.content).toPlainText().trim();
}
