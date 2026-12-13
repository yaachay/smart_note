import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/storage/hive_boxes.dart';
import 'package:smart_note/features/notes/application/services/note_services.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';

void main() {
  late Directory hiveDirectory;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    hiveDirectory = await Directory.systemTemp.createTemp('smart_note_notes_');
    Hive.init(hiveDirectory.path);
    Hive.registerAdapter(NoteAdapter());
    await Hive.openBox<dynamic>(HiveBoxes.notes);
  });

  tearDown(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test('creates, updates, and deletes notes in local storage', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(noteServicesProvider.future), isEmpty);
    final service = container.read(noteServicesProvider.notifier);
    final created = await service.createNote(content: 'first content');

    expect(created.noteId, isNotEmpty);
    expect(created.createdAt, isNotNull);
    expect(created.updatedAt, created.createdAt);
    expect(Hive.box<dynamic>(HiveBoxes.notes).get(created.noteId), created);

    final updated = await service.updateNote(
      created,
      content: 'updated content',
    );
    expect(updated.content, 'updated content');
    expect(updated.createdAt, created.createdAt);
    expect(updated.updatedAt, isNotNull);
    expect(Hive.box<dynamic>(HiveBoxes.notes).get(created.noteId), updated);

    await service.deleteNote(created.noteId!);
    expect(Hive.box<dynamic>(HiveBoxes.notes).get(created.noteId), isNull);
    expect(container.read(noteServicesProvider).requireValue, isEmpty);
  });
}
