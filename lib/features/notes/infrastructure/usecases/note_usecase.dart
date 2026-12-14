import 'dart:async';

import 'package:smart_note/core/services/uuid_service.dart';
import 'package:smart_note/core/synchronization/synchronization_service.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';

Future<List<Note>> getAllNotesUsecase(NoteRepo repo) async {
  return sortNotesByUpdatedAt(await repo.getAll());
}

Future<Note?> getNoteByIdUsecase(NoteRepo repo, String noteId) {
  return repo.getById(noteId);
}

Future<Note> createNoteUsecase(
  NoteRepo repo, {
  required String content,
  String? ownerId,
  SynchronizationService? synchronizationService,
}) async {
  final now = DateTime.now().toUtc();
  final note = Note(
    noteId: UuidService.generate(),
    content: content,
    createdAt: now,
    updatedAt: now,
    ownerId: ownerId,
  );
  await repo.create(note);
  await _queueUpsert(
    synchronizationService,
    ownerId,
    note,
    activeUserId: ownerId,
  );
  return note;
}

Future<Note> updateNoteUsecase(
  NoteRepo repo,
  Note note, {
  required String content,
  String? ownerId,
  SynchronizationService? synchronizationService,
}) async {
  final noteId = note.noteId;
  if (noteId == null || noteId.isEmpty) {
    throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
  }

  final updatedNote = note.copyWith(
    content: content,
    updatedAt: DateTime.now().toUtc(),
    ownerId: ownerId ?? note.ownerId,
  );
  await repo.update(updatedNote);
  await _queueUpsert(
    synchronizationService,
    updatedNote.ownerId,
    updatedNote,
    activeUserId: ownerId,
  );
  return updatedNote;
}

Future<void> deleteNoteUsecase(
  NoteRepo repo,
  String noteId, {
  String? ownerId,
  SynchronizationService? synchronizationService,
}) async {
  if (noteId.isEmpty) {
    throw ArgumentError.value(noteId, 'noteId', 'Must not be empty.');
  }
  final note = await repo.getById(noteId);
  await repo.delete(noteId);
  final syncOwnerId = note?.ownerId ?? ownerId;
  if (syncOwnerId == null || synchronizationService == null) return;
  await synchronizationService.enqueueDelete(syncOwnerId, noteId);
  if (syncOwnerId == ownerId) {
    unawaited(
      synchronizationService.synchronize(syncOwnerId, showStatus: false),
    );
  }
}

Future<void> _queueUpsert(
  SynchronizationService? synchronizationService,
  String? noteOwnerId,
  Note note, {
  required String? activeUserId,
}) async {
  if (noteOwnerId == null || synchronizationService == null) return;
  await synchronizationService.enqueueUpsert(noteOwnerId, note);
  if (noteOwnerId == activeUserId) {
    unawaited(
      synchronizationService.synchronize(noteOwnerId, showStatus: false),
    );
  }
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
