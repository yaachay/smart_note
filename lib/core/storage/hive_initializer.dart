import 'package:hive_ce_flutter/hive_flutter.dart';

import 'hive_boxes.dart';

abstract final class HiveInitializer {
  static Future<void>? _initialization;

  static Future<void> initialize() => _initialization ??= _initializeHive();

  static Future<void> _initializeHive() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(HiveBoxes.notes),
      Hive.openBox<dynamic>(HiveBoxes.settings),
    ]);
  }
}
