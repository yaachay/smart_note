import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/infrastructure/repositories/note_repo_impl.dart';
import 'package:smart_note/features/notes/infrastructure/usecases/note_usecase.dart';

final noteServicesProvider = AsyncNotifierProvider<NoteServices, List<Note>>(
  NoteServices.new,
);

class NoteServices extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() {
    return getAllNotesUsecase(ref.watch(noteRepoProvider));
  }

  Future<Note?> getNoteById(String noteId) {
    return getNoteByIdUsecase(ref.read(noteRepoProvider), noteId);
  }

  Future<Note> createNote({required String content}) async {
    final currentNotes = await future;
    final note = await createNoteUsecase(
      ref.read(noteRepoProvider),
      content: content,
    );
    final latestNotes = state.asData?.value ?? currentNotes;
    state = AsyncData(sortNotesByUpdatedAt([...latestNotes, note]));
    return note;
  }

  Future<Note> updateNote(Note note, {required String content}) async {
    final currentNotes = await future;
    final updatedNote = await updateNoteUsecase(
      ref.read(noteRepoProvider),
      note,
      content: content,
    );
    final latestNotes = state.asData?.value ?? currentNotes;
    state = AsyncData(
      sortNotesByUpdatedAt([
        ...latestNotes.where((current) => current.noteId != updatedNote.noteId),
        updatedNote,
      ]),
    );
    return updatedNote;
  }

  Future<void> deleteNote(String noteId) async {
    final currentNotes = await future;
    await deleteNoteUsecase(ref.read(noteRepoProvider), noteId);
    final latestNotes = state.asData?.value ?? currentNotes;
    state = AsyncData(
      latestNotes.where((note) => note.noteId != noteId).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => getAllNotesUsecase(ref.read(noteRepoProvider)),
    );
  }
}
