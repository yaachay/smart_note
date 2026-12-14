import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';

final firebaseNoteStorageProvider = Provider<NoteRemoteStorage>(
  (ref) => FirebaseNoteStorage(),
);

class RemoteNoteSnapshot {
  const RemoteNoteSnapshot({required this.notes, required this.deletedAt});

  const RemoteNoteSnapshot.empty() : notes = const {}, deletedAt = const {};

  final Map<String, Note> notes;
  final Map<String, DateTime> deletedAt;
}

abstract interface class NoteRemoteStorage {
  Future<RemoteNoteSnapshot> getUserNotes(String userId);

  Stream<RemoteNoteSnapshot> watchUserNotes(String userId);

  Future<void> saveNote(String userId, Note note);

  Future<void> deleteNote(
    String userId,
    String noteId, {
    required DateTime deletedAt,
  });
}

class FirebaseNoteStorage implements NoteRemoteStorage {
  FirebaseNoteStorage({FirebaseDatabase? database})
    : _database =
          database ??
          FirebaseDatabase.instanceFor(
            app: Firebase.app(),
            databaseURL: realtimeDatabaseURL,
          );

  final FirebaseDatabase _database;

  static bool get isSupported =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS => true,
        TargetPlatform.linux ||
        TargetPlatform.windows ||
        TargetPlatform.fuchsia => false,
      };

  @override
  Future<RemoteNoteSnapshot> getUserNotes(String userId) async {
    final snapshot = await _database.ref('users/$userId').get();
    return _parseSnapshot(userId, snapshot.value);
  }

  @override
  Stream<RemoteNoteSnapshot> watchUserNotes(String userId) => _database
      .ref('users/$userId')
      .onValue
      .map((event) => _parseSnapshot(userId, event.snapshot.value));

  @override
  Future<void> saveNote(String userId, Note note) {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    if (note.ownerId != null && note.ownerId != userId) {
      throw ArgumentError.value(
        note.ownerId,
        'note.ownerId',
        'Owner mismatch.',
      );
    }

    final payload = note.toJson()..remove('ownerId');
    return _database.ref('users/$userId').update({
      'notes/$noteId': payload,
      'deletedNotes/$noteId': null,
    });
  }

  @override
  Future<void> deleteNote(
    String userId,
    String noteId, {
    required DateTime deletedAt,
  }) {
    if (noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'noteId', 'Must not be empty.');
    }
    return _database.ref('users/$userId').update({
      'notes/$noteId': null,
      'deletedNotes/$noteId': {
        'deletedAt': deletedAt.toUtc().toIso8601String(),
      },
    });
  }

  RemoteNoteSnapshot _parseSnapshot(String userId, Object? value) {
    if (value == null) return const RemoteNoteSnapshot.empty();
    if (value is! Map) {
      throw const FormatException('The user note data must be an object.');
    }

    final values = _stringKeyedMap(value);
    final notes = <String, Note>{};
    final rawNotes = values['notes'];
    if (rawNotes != null) {
      if (rawNotes is! Map) {
        throw const FormatException('The user notes collection is invalid.');
      }
      for (final entry in rawNotes.entries) {
        final noteId = entry.key.toString();
        if (entry.value is! Map) {
          throw FormatException('Note "$noteId" must be an object.');
        }
        final noteValues = _stringKeyedMap(entry.value as Map);
        final note = Note.fromJson({
          ...noteValues,
          'noteId': noteValues['noteId'] ?? noteId,
          'ownerId': userId,
        });
        notes[noteId] = note;
      }
    }

    final deletedAt = <String, DateTime>{};
    final rawDeletedNotes = values['deletedNotes'];
    if (rawDeletedNotes != null) {
      if (rawDeletedNotes is! Map) {
        throw const FormatException('The deleted notes collection is invalid.');
      }
      for (final entry in rawDeletedNotes.entries) {
        final tombstone = entry.value;
        if (tombstone is! Map) {
          throw FormatException(
            'Note deletion "${entry.key}" must be an object.',
          );
        }
        final timestamp = _stringKeyedMap(tombstone)['deletedAt'];
        final parsedTimestamp = _parseDateTime(timestamp);
        if (parsedTimestamp == null) {
          throw FormatException(
            'Note deletion "${entry.key}" has an invalid timestamp.',
          );
        }
        deletedAt[entry.key.toString()] = parsedTimestamp;
      }
    }

    return RemoteNoteSnapshot(
      notes: Map.unmodifiable(notes),
      deletedAt: Map.unmodifiable(deletedAt),
    );
  }

  Map<String, dynamic> _stringKeyedMap(Map<dynamic, dynamic> value) =>
      value.map((key, value) => MapEntry(key.toString(), value));

  DateTime? _parseDateTime(Object? value) {
    if (value is String) return DateTime.tryParse(value)?.toUtc();
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return null;
  }
}
