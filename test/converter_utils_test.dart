import 'package:flutter_test/flutter_test.dart';
import 'package:smart_note/core/utils/converter_utils.dart';

void main() {
  test('converts a JSON object to and from a map', () {
    final map = <String, dynamic>{
      'noteId': 'note-1',
      'content': 'Sample note',
      'createdAt': '2026-12-12T00:00:00.000',
    };

    expect(str2Map(map2Str(map)), map);
  });

  test('converts a JSON array of objects to and from maps', () {
    final maps = <Map<String, dynamic>>[
      {'noteId': 'note-1', 'content': 'First'},
      {'noteId': 'note-2', 'content': 'Second'},
    ];

    expect(str2MapList(mapList2Str(maps)), maps);
  });

  test('encodes model values using their toJson methods', () {
    const value = _JsonValue('note-1');

    expect(str2Map(map2Str(value)), {'noteId': 'note-1'});
    expect(str2MapList(mapList2Str([value])), [
      {'noteId': 'note-1'},
    ]);
  });

  test('rejects JSON with the wrong top-level or item shape', () {
    expect(() => str2Map('[]'), throwsFormatException);
    expect(() => str2MapList('{}'), throwsFormatException);
    expect(() => str2MapList('[1]'), throwsFormatException);
  });
}

class _JsonValue {
  const _JsonValue(this.noteId);

  final String noteId;

  Map<String, dynamic> toJson() => {'noteId': noteId};
}
