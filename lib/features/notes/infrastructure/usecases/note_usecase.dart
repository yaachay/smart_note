import 'package:smart_note/core/services/uuid_service.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';

Future<List<Note>> getAllNotesUsecase(NoteRepo repo) async {
  return sortNotesByUpdatedAt(await repo.getAll());
}

Future<Note?> getNoteByIdUsecase(NoteRepo repo, String noteId) {
  return repo.getById(noteId);
}

Future<Note> createNoteUsecase(NoteRepo repo, {required String content}) async {
  final now = DateTime.now().toUtc();
  final note = Note(
    noteId: UuidService.generate(),
    content: content,
    createdAt: now,
    updatedAt: now,
  );
  await repo.create(note);
  return note;
}

Future<Note> updateNoteUsecase(
  NoteRepo repo,
  Note note, {
  required String content,
}) async {
  final noteId = note.noteId;
  if (noteId == null || noteId.isEmpty) {
    throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
  }

  final updatedNote = note.copyWith(
    content: content,
    updatedAt: DateTime.now().toUtc(),
  );
  await repo.update(updatedNote);
  return updatedNote;
}

Future<void> deleteNoteUsecase(NoteRepo repo, String noteId) {
  if (noteId.isEmpty) {
    throw ArgumentError.value(noteId, 'noteId', 'Must not be empty.');
  }
  return repo.delete(noteId);
}

List<Note> sortNotesByUpdatedAt(Iterable<Note> notes) {
  final sorted = List<Note>.of(notes);
  sorted.sort((a, b) {
    final aDate = a.updatedAt ?? a.createdAt;
    final bDate = b.updatedAt ?? b.createdAt;
    if (aDate == null) return bDate == null ? 0 : 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  });
  return sorted;
}
