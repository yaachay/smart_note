import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_note/core/core.dart';

part 'sync_model.g.dart';

@HiveType(typeId: HiveTypeIds.syncOperation)
class SyncOperation {
  const SyncOperation({
    required this.userId,
    required this.noteId,
    required this.type,
    required this.revision,
    required this.queuedAt,
    this.noteJson,
  });

  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String noteId;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final String revision;

  @HiveField(4)
  final DateTime queuedAt;

  @HiveField(5)
  final String? noteJson;

  String get key => '$userId::$noteId';

  SyncOperationType get operationType => SyncOperationType.values.byName(type);
}
