import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';

enum SyncStatus {
  idle,
  offline,
  syncing,
  synced,
  error;

  bool get isIdle => this == idle;
  bool get isOffline => this == offline;
  bool get isSyncing => this == syncing;
  bool get isSynced => this == synced;
  bool get isError => this == error;

  String get message {
    switch (this) {
      case idle:
        return '';
      case offline:
        return 'syncPending'.tr();
      case syncing:
        return 'syncing'.tr();
      case synced:
        return 'syncCompleted'.tr();
      case error:
        return 'syncFailed'.tr();
    }
  }

  IconData get icon {
    switch (this) {
      case idle:
        return Icons.sync;
      case offline:
        return Icons.cloud_off;
      case syncing:
        return Icons.sync;
      case synced:
        return Icons.cloud_done;
      case error:
        return Icons.sync_problem;
    }
  }

  Color get color {
    switch (this) {
      case idle:
      case offline:
      case syncing:
        return AppColors.primary;
      case synced:
        return AppColors.success;
      case error:
        return AppColors.error;
    }
  }
}
