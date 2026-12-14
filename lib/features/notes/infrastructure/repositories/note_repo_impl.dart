import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';

final noteRepoProvider = Provider<NoteRepo>(
  (ref) => NoteRepoImpl(
    ref.watch(notesBoxProvider),
    ownerId: ref.watch(authStateProvider).asData?.value?.userId,
  ),
);

class NoteRepoImpl implements NoteRepo {
  const NoteRepoImpl(this._box, {this.ownerId});

  final Box<dynamic> _box;
  final String? ownerId;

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
        .where(_isVisible)
        .toList(growable: false);
  }

  @override
  Future<Note?> getById(String noteId) async {
    final directValue = _box.get(_storageKey(noteId));
    if (directValue != null) {
      if (directValue is! Note) {
        throw const NoteException('The notes box contains an invalid value.');
      }
      if (directValue.noteId == noteId && _isVisible(directValue)) {
        return directValue;
      }
    }

    for (final key in _box.keys) {
      final value = _box.get(key);
      if (value is! Note) {
        throw const NoteException('The notes box contains an invalid value.');
      }
      if (value.noteId == noteId && _isVisible(value)) return value;
    }
    return null;
  }

  @override
  Future<void> create(Note note) async {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    if (note.ownerId != ownerId) {
      throw ArgumentError.value(
        note.ownerId,
        'note.ownerId',
        'Owner mismatch.',
      );
    }
    final storageKey = _storageKeyForOwner(noteId, note.ownerId);
    if (_box.containsKey(storageKey)) {
      throw NoteException('A note with ID "$noteId" already exists.');
    }
    await _box.put(storageKey, note);
  }

  @override
  Future<void> update(Note note) async {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    final existingNote = await getById(noteId);
    if (existingNote == null) {
      throw NoteException('Note "$noteId" does not exist.');
    }
    final canClaimGuestNote =
        existingNote.ownerId == null && note.ownerId == ownerId;
    if (existingNote.ownerId != note.ownerId && !canClaimGuestNote) {
      throw ArgumentError.value(
        note.ownerId,
        'note.ownerId',
        'Owner mismatch.',
      );
    }

    final oldKey = _storageKeyForOwner(noteId, existingNote.ownerId);
    final newKey = _storageKeyForOwner(noteId, note.ownerId);
    await _box.put(newKey, note);
    if (oldKey != newKey) await _box.delete(oldKey);
  }

  @override
  Future<void> delete(String noteId) async {
    final note = await getById(noteId);
    if (note == null) return;
    await _box.delete(_storageKeyForOwner(noteId, note.ownerId));
  }

  String _storageKey(String noteId) =>
      ownerId == null ? noteId : '$ownerId::$noteId';

  bool _isVisible(Note note) =>
      ownerId == null || note.ownerId == null || note.ownerId == ownerId;

  String _storageKeyForOwner(String noteId, String? noteOwnerId) =>
      noteOwnerId == null ? noteId : '$noteOwnerId::$noteId';
}
