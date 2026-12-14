import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/auth/user.dart';
import 'package:smart_note/core/synchronization/sync_model.dart';

import 'hive_boxes.dart';

export 'hive_boxes.dart';
export 'hive_initializer.dart';
export 'hive_type_ids.dart';

final notesBoxProvider = Provider<Box<dynamic>>(
  (ref) => Hive.box<dynamic>(HiveBoxes.notes),
);

final settingsBoxProvider = Provider<Box<dynamic>>(
  (ref) => Hive.box<dynamic>(HiveBoxes.settings),
);

final usersBoxProvider = Provider<Box<User>>(
  (ref) => Hive.box<User>(HiveBoxes.users),
);

final syncOperationsBoxProvider = Provider<Box<SyncOperation>>(
  (ref) => Hive.box<SyncOperation>(HiveBoxes.syncOperations),
);
