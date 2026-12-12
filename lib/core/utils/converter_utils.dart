import 'dart:convert';

Map<String, dynamic> str2Map(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! Map) {
    throw const FormatException('Expected a JSON object.');
  }
  return Map<String, dynamic>.from(decoded);
}

String map2Str(Object? value) => jsonEncode(value);

List<Map<String, dynamic>> str2MapList(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! List) {
    throw const FormatException('Expected a JSON array.');
  }

  return List<Map<String, dynamic>>.generate(decoded.length, (index) {
    final value = decoded[index];
    if (value is! Map) {
      throw FormatException('Expected a JSON object at index $index.');
    }
    return Map<String, dynamic>.from(value);
  }, growable: false);
}

String mapList2Str(List<Object?> values) => jsonEncode(values);
