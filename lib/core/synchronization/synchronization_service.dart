import 'dart:async';
import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/infrastructure/repositories/note_repo_impl.dart';

typedef NetworkStatusReader = Future<NetworkStatus> Function();

final synchronizationServiceProvider = Provider<SynchronizationService>((ref) {
  final service = SynchronizationService(
    remoteStorage: ref.watch(firebaseNoteStorageProvider),
    pendingOperations: ref.watch(syncOperationsBoxProvider),
    notesBox: ref.watch(notesBoxProvider),
    readNetworkStatus: () => ref.read(networkInfoProvider).status,
  );
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(
  SyncStatusNotifier.new,
);

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    if (!FirebaseInitializer.isInitialized ||
        !FirebaseNoteStorage.isSupported) {
      return SyncStatus.idle;
    }

    final service = ref.watch(synchronizationServiceProvider);
    service.onStatusChanged = (status) {
      if (state != status) state = status;
    };

    ref.listen(authStateProvider, (previous, next) {
      final userId = next.asData?.value?.userId;
      if (userId == null) {
        unawaited(service.stopWatching());
        state = SyncStatus.idle;
        return;
      }
      final userChanged = previous?.asData?.value?.userId != userId;
      _synchronizeWhenOnline(service, userId, showStatus: userChanged);
    });

    ref.listen(networkStatusProvider, (_, next) {
      final userId = ref.read(authStateProvider).asData?.value?.userId;
      if (userId == null) return;
      final showStatus =
          state == SyncStatus.offline || service.hasPendingChanges(userId);
      if (next.asData?.value.isConnected == true) {
        unawaited(service.synchronize(userId, showStatus: showStatus));
      } else if (showStatus) {
        state = SyncStatus.offline;
      }
    });

    final userId = ref.read(authStateProvider).asData?.value?.userId;
    if (userId != null) {
      scheduleMicrotask(
        () => _synchronizeWhenOnline(service, userId, showStatus: true),
      );
    }
    return SyncStatus.idle;
  }

  void _synchronizeWhenOnline(
    SynchronizationService service,
    String userId, {
    bool showStatus = false,
  }) {
    final shouldShowStatus = showStatus || service.hasPendingChanges(userId);
    if (ref.read(networkStatusProvider).asData?.value.isConnected == true) {
      unawaited(service.synchronize(userId, showStatus: shouldShowStatus));
    } else if (shouldShowStatus) {
      state = SyncStatus.offline;
    }
  }
}

class SynchronizationService {
  SynchronizationService({
    required this.remoteStorage,
    required this.pendingOperations,
    required this.notesBox,
    required this.readNetworkStatus,
  });

  final NoteRemoteStorage remoteStorage;
  final Box<SyncOperation> pendingOperations;
  final Box<dynamic> notesBox;
  final NetworkStatusReader readNetworkStatus;

  Future<void> _operationTail = Future<void>.value();
  final Map<String, _SynchronizationRequest> _activeSynchronizations = {};
  StreamSubscription<RemoteNoteSnapshot>? _remoteSubscription;
  String? _watchedUserId;
  SyncStatus _status = SyncStatus.idle;
  void Function(SyncStatus status)? onStatusChanged;
  Object? lastError;
  StackTrace? lastErrorStackTrace;

  bool hasPendingOperations(String userId) =>
      pendingOperations.values.any((operation) => operation.userId == userId);

  bool hasPendingChanges(String userId) =>
      hasPendingOperations(userId) ||
      notesBox.values.any((value) => value is Note && value.ownerId == null);

  Future<void> enqueueUpsert(String userId, Note note) async {
    final noteId = note.noteId;
    if (noteId == null || noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'note.noteId', 'Must not be empty.');
    }
    if (note.ownerId != userId) {
      throw ArgumentError.value(
        note.ownerId,
        'note.ownerId',
        'Owner mismatch.',
      );
    }
    await pendingOperations.put(
      '$userId::$noteId',
      SyncOperation(
        userId: userId,
        noteId: noteId,
        type: SyncOperationType.upsert.name,
        revision: UuidService.generate(),
        queuedAt: DateTime.now().toUtc(),
        noteJson: jsonEncode(note.toJson()),
      ),
    );
  }

  Future<void> enqueueDelete(String userId, String noteId) async {
    if (noteId.isEmpty) {
      throw ArgumentError.value(noteId, 'noteId', 'Must not be empty.');
    }
    await pendingOperations.put(
      '$userId::$noteId',
      SyncOperation(
        userId: userId,
        noteId: noteId,
        type: SyncOperationType.delete.name,
        revision: UuidService.generate(),
        queuedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> synchronize(String userId, {bool showStatus = false}) {
    final activeRequest = _activeSynchronizations[userId];
    if (activeRequest != null) {
      activeRequest.showStatus |= showStatus;
      return activeRequest.future;
    }

    final request = _SynchronizationRequest(showStatus);
    late final Future<void> future;
    future = _enqueue(() => _synchronize(userId, request)).whenComplete(() {
      if (identical(_activeSynchronizations[userId], request)) {
        _activeSynchronizations.remove(userId);
      }
    });
    request.future = future;
    _activeSynchronizations[userId] = request;
    return future;
  }

  Future<void> _synchronize(
    String userId,
    _SynchronizationRequest request,
  ) async {
    request.showStatus |=
        _status == SyncStatus.offline && hasPendingChanges(userId);
    var claimedNotes = false;
    try {
      claimedNotes = await _claimUnownedNotes(userId);
      if (claimedNotes) onLocalNotesChanged?.call();

      if (!(await readNetworkStatus()).isConnected) {
        if (request.showStatus || hasPendingChanges(userId)) {
          _emit(SyncStatus.offline);
        }
        return;
      }

      if (request.showStatus) _emit(SyncStatus.syncing);
      await _processPendingOperations(userId);
      final snapshot = await remoteStorage.getUserNotes(userId);
      final changed = await _mergeRemoteNotes(userId, snapshot);
      if (changed && !claimedNotes) onLocalNotesChanged?.call();
      await _watchRemoteChanges(userId);
      lastError = null;
      lastErrorStackTrace = null;
      _emit(request.showStatus ? SyncStatus.synced : SyncStatus.idle);
    } catch (error, stackTrace) {
      if (claimedNotes) onLocalNotesChanged?.call();
      lastError = error;
      lastErrorStackTrace = stackTrace;
      _emit(SyncStatus.error);
    }
  }

  Future<void> stopWatching() async {
    _watchedUserId = null;
    await _remoteSubscription?.cancel();
    _remoteSubscription = null;
  }

  Future<void> dispose() => stopWatching();

  void Function()? onLocalNotesChanged;

  Future<bool> _claimUnownedNotes(String userId) async {
    final userRepository = NoteRepoImpl(notesBox, ownerId: userId);
    var claimedAny = false;
    while (true) {
      final guestNotes = <Note>[];
      for (final key in notesBox.keys.toList(growable: false)) {
        final value = notesBox.get(key);
        if (value is! Note) {
          throw StateError('The notes box contains an invalid value.');
        }
        if (value.ownerId == null) guestNotes.add(value);
      }
      if (guestNotes.isEmpty) return claimedAny;

      for (final guestNote in guestNotes) {
        final noteId = guestNote.noteId;
        if (noteId == null || noteId.isEmpty) {
          throw StateError('A local note cannot sync without a note ID.');
        }

        final claimedNote = guestNote.copyWith(ownerId: userId);
        final existingValue = notesBox.get('$userId::$noteId');
        if (existingValue != null && existingValue is! Note) {
          throw StateError('The account notes box contains an invalid value.');
        }
        final existingNote = existingValue as Note?;
        var noteToSync = claimedNote;
        if (existingNote == null) {
          await userRepository.create(claimedNote);
        } else if (_noteTimestamp(
          claimedNote,
        ).isAfter(_noteTimestamp(existingNote))) {
          await userRepository.update(claimedNote);
        } else {
          noteToSync = existingNote;
        }

        await notesBox.delete(noteId);
        await enqueueUpsert(userId, noteToSync);
        claimedAny = true;
      }
    }
  }

  Future<void> _processPendingOperations(String userId) async {
    while (true) {
      final operations =
          pendingOperations.values
              .where((operation) => operation.userId == userId)
              .toList()
            ..sort((a, b) => a.queuedAt.compareTo(b.queuedAt));
      if (operations.isEmpty) return;

      for (final operation in operations) {
        if (pendingOperations.get(operation.key)?.revision !=
            operation.revision) {
          continue;
        }

        switch (operation.operationType) {
          case SyncOperationType.upsert:
            final json = operation.noteJson;
            if (json == null) {
              throw StateError('An upsert operation is missing its note data.');
            }
            final note = Note.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            );
            await remoteStorage.saveNote(userId, note);
            break;
          case SyncOperationType.delete:
            await remoteStorage.deleteNote(
              userId,
              operation.noteId,
              deletedAt: operation.queuedAt,
            );
            break;
        }

        if (pendingOperations.get(operation.key)?.revision ==
            operation.revision) {
          await pendingOperations.delete(operation.key);
        }
      }
    }
  }

  Future<bool> _mergeRemoteNotes(
    String userId,
    RemoteNoteSnapshot snapshot,
  ) async {
    final repository = NoteRepoImpl(notesBox, ownerId: userId);
    final localNotes = await repository.getAll();
    final localById = {
      for (final note in localNotes)
        if (note.noteId != null && note.noteId!.isNotEmpty) note.noteId!: note,
    };
    final noteIds = <String>{
      ...localById.keys,
      ...snapshot.notes.keys,
      ...snapshot.deletedAt.keys,
    };
    var changed = false;

    for (final noteId in noteIds) {
      if (pendingOperations.containsKey('$userId::$noteId')) continue;
      final local = localById[noteId];
      final remote = snapshot.notes[noteId];
      final deletedAt = snapshot.deletedAt[noteId];
      final localTime = local == null ? null : _noteTimestamp(local);
      final remoteTime = remote == null ? null : _noteTimestamp(remote);

      if (deletedAt != null &&
          (localTime == null || !localTime.isAfter(deletedAt)) &&
          (remoteTime == null || !remoteTime.isAfter(deletedAt))) {
        if (local != null) {
          await repository.delete(noteId);
          changed = true;
        }
        continue;
      }

      if (local == null && remote != null) {
        await repository.create(remote.copyWith(ownerId: userId));
        changed = true;
      } else if (local != null && remote == null) {
        await remoteStorage.saveNote(userId, local);
      } else if (local != null && remote != null) {
        final comparison = localTime!.compareTo(remoteTime!);
        if (comparison > 0) {
          await remoteStorage.saveNote(userId, local);
        } else if (comparison < 0 || local.content != remote.content) {
          await repository.update(remote.copyWith(ownerId: userId));
          changed = true;
        }
      }
    }
    return changed;
  }

  Future<void> _watchRemoteChanges(String userId) async {
    if (_watchedUserId == userId && _remoteSubscription != null) return;
    await stopWatching();
    _watchedUserId = userId;
    _remoteSubscription = remoteStorage
        .watchUserNotes(userId)
        .listen(
          (snapshot) {
            unawaited(
              _enqueue(() async {
                if (_watchedUserId != userId) return;
                try {
                  final changed = await _mergeRemoteNotes(userId, snapshot);
                  if (changed) onLocalNotesChanged?.call();
                  lastError = null;
                  lastErrorStackTrace = null;
                  if (_status == SyncStatus.error) _emit(SyncStatus.idle);
                } catch (error, stackTrace) {
                  lastError = error;
                  lastErrorStackTrace = stackTrace;
                  _emit(SyncStatus.error);
                }
              }),
            );
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_watchedUserId == userId) {
              lastError = error;
              lastErrorStackTrace = stackTrace;
              _emit(SyncStatus.error);
            }
          },
        );
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _operationTail.then((_) => operation());
    _operationTail = result.catchError((_, _) {});
    return result;
  }

  DateTime _noteTimestamp(Note note) =>
      (note.updatedAt ??
              note.createdAt ??
              DateTime.fromMillisecondsSinceEpoch(0))
          .toUtc();

  void _emit(SyncStatus status) {
    if (_status == status) return;
    _status = status;
    onStatusChanged?.call(status);
  }
}

class _SynchronizationRequest {
  _SynchronizationRequest(this.showStatus);

  bool showStatus;
  late Future<void> future;
}
