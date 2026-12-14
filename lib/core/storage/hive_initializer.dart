import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_note/core/auth/user.dart';
import 'package:smart_note/core/synchronization/sync_model.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';

import 'hive_boxes.dart';

abstract final class HiveInitializer {
  static Future<void>? _initialization;

  static Future<void> initialize() => _initialization ??= _initializeHive();

  static Future<void> _initializeHive() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteAdapter());
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(SyncOperationAdapter());
    await Future.wait([
      Hive.openBox<dynamic>(HiveBoxes.notes),
      Hive.openBox<dynamic>(HiveBoxes.settings),
      Hive.openBox<User>(HiveBoxes.users),
      Hive.openBox<SyncOperation>(HiveBoxes.syncOperations),
    ]);
  }
}
