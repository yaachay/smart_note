import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';

final noteRepoProvider = Provider<NoteRepo>(
  (ref) => NoteRepoImpl(ref.watch(notesBoxProvider)),
);

class NoteRepoImpl implements NoteRepo {
  const NoteRepoImpl(this._box);

  final Box<dynamic> _box;

  @override
  Future<List<Note>> getAll() async {
    return _box.values
        .map((value) {
          if (value is! Note) {
            throw const NoteException(
              'The notes box contains an invalid value.',
            );
          }
          return value;
        })
        .toList(growable: false);
  }

  @override
  Future<Note?> getById(String noteId) async {
    final value = _box.get(noteId);
    if (value == null) return null;
    if (value is! Note) {
      throw const NoteException('The notes box contains an invalid value.');
    }
    return value;
  }

  @override
  Future<void> create(Note note) async {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    if (_box.containsKey(noteId)) {
      throw NoteException('A note with ID "$noteId" already exists.');
    }
    await _box.put(noteId, note);
  }

  @override
  Future<void> update(Note note) async {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    if (await getById(noteId) == null) {
      throw NoteException('Note "$noteId" does not exist.');
    }
    await _box.put(noteId, note);
  }

  @override
  Future<void> delete(String noteId) async {
    await _box.delete(noteId);
  }
}
