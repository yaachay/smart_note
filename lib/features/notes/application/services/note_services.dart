import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/auth/auth.dart';
import 'package:smart_note/core/firebase/firebase_initializer.dart';
import 'package:smart_note/core/firebase/firebase_storage.dart';
import 'package:smart_note/core/storage/storage.dart';
import 'package:smart_note/core/synchronization/synchronization_service.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';
import 'package:smart_note/features/notes/infrastructure/repositories/note_repo_impl.dart';
import 'package:smart_note/features/notes/infrastructure/usecases/note_usecase.dart';

typedef _NoteDependencies = ({
  NoteRepo repo,
  String? ownerId,
  SynchronizationService? synchronizationService,
});

final noteServicesProvider = AsyncNotifierProvider<NoteServices, List<Note>>(
  NoteServices.new,
);

class NoteServices extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final notesBox = ref.watch(notesBoxProvider);
    final authState = ref.watch(authStateProvider);
    if (authState.isLoading) return const <Note>[];
    if (authState.hasError) {
      return Future.error(authState.error!, authState.stackTrace!);
    }
    final user = authState.asData?.value;
    final synchronizationService =
        FirebaseInitializer.isInitialized && FirebaseNoteStorage.isSupported
        ? ref.read(synchronizationServiceProvider)
        : null;
    if (synchronizationService != null) {
      synchronizationService.onLocalNotesChanged = () {
        if (state.hasValue) unawaited(_refresh(synchronizeRemote: false));
      };
      final userId = user?.userId;
      if (userId != null) {
        await synchronizationService.synchronize(userId, showStatus: true);
      }
    }

    return getAllNotesUsecase(NoteRepoImpl(notesBox, ownerId: user?.userId));
  }

  Future<Note?> getNoteById(String noteId) {
    final dependencies = _dependencies();
    return getNoteByIdUsecase(dependencies.repo, noteId);
  }

  Future<Note> createNote({required String content}) async {
    final currentNotes = await future;
    final dependencies = _dependencies();
    final note = await createNoteUsecase(
      dependencies.repo,
      content: content,
      ownerId: dependencies.ownerId,
      synchronizationService: dependencies.synchronizationService,
    );
    final latestNotes = state.asData?.value ?? currentNotes;
    state = AsyncData(sortNotesByUpdatedAt([...latestNotes, note]));
    return note;
  }

  Future<Note> updateNote(Note note, {required String content}) async {
    final currentNotes = await future;
    final dependencies = _dependencies();
    final updatedNote = await updateNoteUsecase(
      dependencies.repo,
      note,
      content: content,
      ownerId: dependencies.ownerId,
      synchronizationService: dependencies.synchronizationService,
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
    final dependencies = _dependencies();
    await deleteNoteUsecase(
      dependencies.repo,
      noteId,
      ownerId: dependencies.ownerId,
      synchronizationService: dependencies.synchronizationService,
    );
    final latestNotes = state.asData?.value ?? currentNotes;
    state = AsyncData(
      latestNotes.where((note) => note.noteId != noteId).toList(),
    );
  }

  Future<void> refresh() async {
    await _refresh(synchronizeRemote: true);
  }

  Future<void> _refresh({required bool synchronizeRemote}) async {
    state = const AsyncLoading();
    final dependencies = _dependencies();
    state = await AsyncValue.guard(() async {
      final ownerId = dependencies.ownerId;
      final synchronizationService = dependencies.synchronizationService;
      if (synchronizeRemote &&
          ownerId != null &&
          synchronizationService != null) {
        await synchronizationService.synchronize(ownerId, showStatus: true);
      }
      return getAllNotesUsecase(dependencies.repo);
    });
  }

  _NoteDependencies _dependencies() {
    final userId = ref.read(authStateProvider).asData?.value?.userId;
    final notesBox = ref.read(notesBoxProvider);
    final synchronizationService =
        FirebaseInitializer.isInitialized && FirebaseNoteStorage.isSupported
        ? ref.read(synchronizationServiceProvider)
        : null;

    return (
      repo: NoteRepoImpl(notesBox, ownerId: userId),
      ownerId: userId,
      synchronizationService: synchronizationService,
    );
  }
}
