import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/infrastructure/repositories/note_repo_impl.dart';
import 'package:smart_note/features/notes/infrastructure/usecases/note_usecase.dart';

void main() {
  late Directory hiveDirectory;
  late Box<dynamic> notesBox;
  late Box<SyncOperation> operationsBox;
  late _MemoryNoteStorage remoteStorage;
  late SynchronizationService synchronizationService;
  var networkStatus = NetworkStatus.disconnected;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (!Hive.isAdapterRegistered(HiveTypeIds.note)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.syncOperation)) {
      Hive.registerAdapter(SyncOperationAdapter());
    }
  });

  setUp(() async {
    networkStatus = NetworkStatus.disconnected;
    hiveDirectory = await Directory.systemTemp.createTemp(
      'smart_note_synchronization_',
    );
    Hive.init(hiveDirectory.path);
    notesBox = await Hive.openBox<dynamic>(HiveBoxes.notes);
    operationsBox = await Hive.openBox<SyncOperation>(HiveBoxes.syncOperations);
    remoteStorage = _MemoryNoteStorage();
    synchronizationService = SynchronizationService(
      remoteStorage: remoteStorage,
      pendingOperations: operationsBox,
      notesBox: notesBox,
      readNetworkStatus: () async => networkStatus,
    );
  });

  tearDown(() async {
    await synchronizationService.dispose();
    await remoteStorage.dispose();
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test('queues offline note changes and uploads them when online', () async {
    final repository = NoteRepoImpl(notesBox, ownerId: 'user-1');
    final statuses = <SyncStatus>[];
    synchronizationService.onStatusChanged = statuses.add;
    final note = await createNoteUsecase(
      repository,
      content: 'first content',
      ownerId: 'user-1',
      synchronizationService: synchronizationService,
    );
    final updatedNote = await updateNoteUsecase(
      repository,
      note,
      content: 'updated content',
      synchronizationService: synchronizationService,
    );

    await synchronizationService.synchronize('user-1');

    expect(synchronizationService.hasPendingOperations('user-1'), isTrue);
    expect(remoteStorage.notesFor('user-1'), isEmpty);

    networkStatus = NetworkStatus.connected;
    await updateNoteUsecase(
      repository,
      updatedNote,
      content: 'updated after reconnect',
      synchronizationService: synchronizationService,
    );
    await synchronizationService.synchronize('user-1');

    expect(statuses, contains(SyncStatus.syncing));
    expect(statuses, contains(SyncStatus.synced));
    expect(remoteStorage.notesFor('user-1'), contains(updatedNote.noteId));
    expect(
      remoteStorage.noteFor('user-1', updatedNote.noteId!)?.content,
      'updated after reconnect',
    );
    expect(synchronizationService.hasPendingOperations('user-1'), isFalse);
    expect(
      (await repository.getById(updatedNote.noteId!))?.content,
      'updated after reconnect',
    );
  });

  test('keeps online note CRUD synchronization out of the overlay', () async {
    networkStatus = NetworkStatus.connected;
    final statuses = <SyncStatus>[];
    synchronizationService.onStatusChanged = statuses.add;
    final repository = NoteRepoImpl(notesBox, ownerId: 'user-1');

    await createNoteUsecase(
      repository,
      content: 'background sync',
      ownerId: 'user-1',
      synchronizationService: synchronizationService,
    );
    await synchronizationService.synchronize('user-1');

    expect(statuses, isNot(contains(SyncStatus.syncing)));
    expect(statuses, isNot(contains(SyncStatus.synced)));
    expect(remoteStorage.notesFor('user-1'), hasLength(1));
  });

  test(
    'shows sync status while downloading remote notes after sign-in',
    () async {
      networkStatus = NetworkStatus.connected;
      final remoteNote = _note('cloud-note', 'user-1');
      await remoteStorage.saveNote('user-1', remoteNote);
      final statuses = <SyncStatus>[];
      var localNotesChanged = false;
      synchronizationService
        ..onStatusChanged = statuses.add
        ..onLocalNotesChanged = () => localNotesChanged = true;

      await synchronizationService.synchronize('user-1', showStatus: true);

      final localRepository = NoteRepoImpl(notesBox, ownerId: 'user-1');
      expect(await localRepository.getById(remoteNote.noteId!), remoteNote);
      expect(localNotesChanged, isTrue);
      expect(statuses, [SyncStatus.syncing, SyncStatus.synced]);
    },
  );

  test('coalesces overlapping sync requests for the same account', () async {
    networkStatus = NetworkStatus.connected;
    final statuses = <SyncStatus>[];
    synchronizationService.onStatusChanged = statuses.add;

    await Future.wait([
      synchronizationService.synchronize('user-1'),
      synchronizationService.synchronize('user-1', showStatus: true),
    ]);

    expect(remoteStorage.fetchCount, 1);
    expect(statuses, [SyncStatus.syncing, SyncStatus.synced]);
  });

  test('replays queued deletes as tombstones after reconnecting', () async {
    networkStatus = NetworkStatus.connected;
    final note = _note('note-2', 'user-1');
    final repository = NoteRepoImpl(notesBox, ownerId: 'user-1');
    await repository.create(note);
    await remoteStorage.saveNote('user-1', note);

    networkStatus = NetworkStatus.disconnected;
    await deleteNoteUsecase(
      repository,
      note.noteId!,
      ownerId: 'user-1',
      synchronizationService: synchronizationService,
    );
    await synchronizationService.synchronize('user-1');
    expect(synchronizationService.hasPendingOperations('user-1'), isTrue);

    networkStatus = NetworkStatus.connected;
    await synchronizationService.synchronize('user-1');

    expect(remoteStorage.notesFor('user-1'), isEmpty);
    expect(remoteStorage.deletionsFor('user-1'), contains(note.noteId));
    expect(synchronizationService.hasPendingOperations('user-1'), isFalse);
  });

  test(
    'keeps local notes isolated by owner and pulls that user cloud notes',
    () async {
      final userOneNote = _note('note-3', 'user-1');
      final userTwoNote = _note('note-4', 'user-2');
      final userOneRepo = NoteRepoImpl(notesBox, ownerId: 'user-1');
      final userTwoRepo = NoteRepoImpl(notesBox, ownerId: 'user-2');
      await userOneRepo.create(userOneNote);
      await userTwoRepo.create(userTwoNote);

      final cloudNote = _note('note-5', 'user-1');
      await remoteStorage.saveNote('user-1', cloudNote);
      networkStatus = NetworkStatus.connected;
      await synchronizationService.synchronize('user-1');

      expect(
        (await userOneRepo.getAll()).map((note) => note.noteId),
        containsAll([userOneNote.noteId, cloudNote.noteId]),
      );
      expect((await userTwoRepo.getAll()).map((note) => note.noteId), [
        userTwoNote.noteId,
      ]);
      expect(
        (await NoteRepoImpl(notesBox).getAll()).map((note) => note.noteId),
        containsAll([userOneNote.noteId, userTwoNote.noteId, cloudNote.noteId]),
      );
    },
  );

  test(
    'claims guest notes for the signed-in user and syncs them later',
    () async {
      final guestRepository = NoteRepoImpl(notesBox);
      final guestNote = await createNoteUsecase(
        guestRepository,
        content: 'written before sign in',
      );

      await synchronizationService.synchronize('user-1');

      final accountRepository = NoteRepoImpl(notesBox, ownerId: 'user-1');
      final claimedNote = await accountRepository.getById(guestNote.noteId!);
      expect(claimedNote?.ownerId, 'user-1');
      expect(await guestRepository.getById(guestNote.noteId!), isNotNull);
      expect(synchronizationService.hasPendingOperations('user-1'), isTrue);

      networkStatus = NetworkStatus.connected;
      await synchronizationService.synchronize('user-1');

      expect(remoteStorage.notesFor('user-1'), contains(guestNote.noteId));
      expect(synchronizationService.hasPendingOperations('user-1'), isFalse);
    },
  );

  test(
    'keeps signed-in notes visible in local guest mode after logout',
    () async {
      final note = _note('note-8', 'user-1');
      final accountRepository = NoteRepoImpl(notesBox, ownerId: 'user-1');
      await accountRepository.create(note);

      final guestRepository = NoteRepoImpl(notesBox);
      expect(await guestRepository.getById(note.noteId!), note);
      expect(
        (await guestRepository.getAll()).map((localNote) => localNote.noteId),
        contains(note.noteId),
      );
    },
  );

  test(
    'queues guest-mode edits for the note owner without syncing while signed out',
    () async {
      final note = _note('note-9', 'user-1');
      final accountRepository = NoteRepoImpl(notesBox, ownerId: 'user-1');
      final guestRepository = NoteRepoImpl(notesBox);
      await accountRepository.create(note);
      await remoteStorage.saveNote('user-1', note);

      final updatedNote = await updateNoteUsecase(
        guestRepository,
        note,
        content: 'edited while signed out',
        synchronizationService: synchronizationService,
      );
      expect(synchronizationService.hasPendingOperations('user-1'), isTrue);
      expect(
        remoteStorage.noteFor('user-1', note.noteId!)?.content,
        note.content,
      );

      networkStatus = NetworkStatus.connected;
      await synchronizationService.synchronize('user-1');

      expect(
        remoteStorage.noteFor('user-1', updatedNote.noteId!)?.content,
        'edited while signed out',
      );
    },
  );

  test('keeps failed uploads queued and exposes the sync error', () async {
    final note = _note('note-6', 'user-1');
    final statuses = <SyncStatus>[];
    synchronizationService.onStatusChanged = statuses.add;
    await synchronizationService.enqueueUpsert('user-1', note);
    remoteStorage.failSaves = true;
    networkStatus = NetworkStatus.connected;

    await synchronizationService.synchronize('user-1');

    expect(synchronizationService.hasPendingOperations('user-1'), isTrue);
    expect(synchronizationService.lastError, isA<StateError>());
    expect(statuses, contains(SyncStatus.error));
  });

  test('applies remote note changes while the account is online', () async {
    networkStatus = NetworkStatus.connected;
    final repository = NoteRepoImpl(notesBox, ownerId: 'user-1');
    final noteApplied = Completer<void>();
    synchronizationService.onLocalNotesChanged = noteApplied.complete;
    await synchronizationService.synchronize('user-1');

    final remoteNote = _note('note-7', 'user-1');
    remoteStorage.pushNote('user-1', remoteNote);
    await noteApplied.future.timeout(const Duration(seconds: 2));

    expect(await repository.getById(remoteNote.noteId!), remoteNote);
  });

  test(
    'synchronizes note changes between devices using the same account',
    () async {
      networkStatus = NetworkStatus.connected;
      final deviceTwoNotesBox = await Hive.openBox<dynamic>('device_two_notes');
      final deviceTwoOperationsBox = await Hive.openBox<SyncOperation>(
        'device_two_sync_operations',
      );
      final deviceTwoService = SynchronizationService(
        remoteStorage: remoteStorage,
        pendingOperations: deviceTwoOperationsBox,
        notesBox: deviceTwoNotesBox,
        readNetworkStatus: () async => networkStatus,
      );
      addTearDown(deviceTwoService.dispose);

      final deviceOneRepository = NoteRepoImpl(notesBox, ownerId: 'user-1');
      final deviceTwoRepository = NoteRepoImpl(
        deviceTwoNotesBox,
        ownerId: 'user-1',
      );
      await synchronizationService.synchronize('user-1');
      await deviceTwoService.synchronize('user-1');

      final noteImportedOnDeviceTwo = Completer<void>();
      deviceTwoService.onLocalNotesChanged = noteImportedOnDeviceTwo.complete;
      final note = _note('shared-note', 'user-1');
      await deviceOneRepository.create(note);
      await synchronizationService.enqueueUpsert('user-1', note);
      await synchronizationService.synchronize('user-1');
      await noteImportedOnDeviceTwo.future.timeout(const Duration(seconds: 2));
      expect(await deviceTwoRepository.getById(note.noteId!), note);

      final noteUpdatedOnDeviceOne = Completer<void>();
      synchronizationService.onLocalNotesChanged =
          noteUpdatedOnDeviceOne.complete;
      final updatedNote = note.copyWith(
        content: 'edited on device two',
        updatedAt: DateTime.utc(2026, 12, 15),
      );
      await deviceTwoRepository.update(updatedNote);
      await deviceTwoService.enqueueUpsert('user-1', updatedNote);
      await deviceTwoService.synchronize('user-1');
      await noteUpdatedOnDeviceOne.future.timeout(const Duration(seconds: 2));

      expect(
        (await deviceOneRepository.getById(note.noteId!))?.content,
        'edited on device two',
      );
    },
  );
}

Note _note(String noteId, String ownerId) {
  final timestamp = DateTime.utc(2026, 12, 14);
  return Note(
    noteId: noteId,
    content: noteId,
    createdAt: timestamp,
    updatedAt: timestamp,
    ownerId: ownerId,
  );
}

class _MemoryNoteStorage implements NoteRemoteStorage {
  final Map<String, Map<String, Note>> _notes = {};
  final Map<String, Map<String, DateTime>> _deletedAt = {};
  final Map<String, StreamController<RemoteNoteSnapshot>> _streams = {};
  bool failSaves = false;
  int fetchCount = 0;

  List<String> notesFor(String userId) =>
      List.unmodifiable(_notes[userId]?.keys ?? const []);

  List<String> deletionsFor(String userId) =>
      List.unmodifiable(_deletedAt[userId]?.keys ?? const []);

  Note? noteFor(String userId, String noteId) => _notes[userId]?[noteId];

  @override
  Future<RemoteNoteSnapshot> getUserNotes(String userId) async {
    fetchCount++;
    return _snapshot(userId);
  }

  @override
  Stream<RemoteNoteSnapshot> watchUserNotes(String userId) =>
      _streams.putIfAbsent(userId, StreamController.broadcast).stream;

  @override
  Future<void> saveNote(String userId, Note note) async {
    if (failSaves) throw StateError('Test upload failure.');
    final noteId = note.noteId!;
    _notes.putIfAbsent(userId, () => {})[noteId] = note;
    _deletedAt[userId]?.remove(noteId);
    _emit(userId);
  }

  @override
  Future<void> deleteNote(
    String userId,
    String noteId, {
    required DateTime deletedAt,
  }) async {
    _notes[userId]?.remove(noteId);
    _deletedAt.putIfAbsent(userId, () => {})[noteId] = deletedAt;
    _emit(userId);
  }

  void pushNote(String userId, Note note) {
    _notes.putIfAbsent(userId, () => {})[note.noteId!] = note;
    _deletedAt[userId]?.remove(note.noteId);
    _emit(userId);
  }

  Future<void> dispose() async {
    await Future.wait(_streams.values.map((stream) => stream.close()));
  }

  void _emit(String userId) {
    _streams[userId]?.add(_snapshot(userId));
  }

  RemoteNoteSnapshot _snapshot(String userId) => RemoteNoteSnapshot(
    notes: Map.unmodifiable(_notes[userId] ?? const {}),
    deletedAt: Map.unmodifiable(_deletedAt[userId] ?? const {}),
  );
}
