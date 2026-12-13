import 'package:smart_note/features/notes/domain/models/note.dart';

abstract interface class NoteRepo {
  Future<List<Note>> getAll();

  Future<Note?> getById(String noteId);

  Future<void> create(Note note);

  Future<void> update(Note note);

  Future<void> delete(String noteId);
}
