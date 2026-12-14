import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';

enum NetworkStatus {
  connected,
  disconnected;

  bool get isConnected => this == NetworkStatus.connected;
  bool get isDisconnected => this == NetworkStatus.disconnected;

  String get message {
    switch (this) {
      case NetworkStatus.connected:
        return 'connectionRestored'.tr();
      case NetworkStatus.disconnected:
        return 'noInternetConnection'.tr();
    }
  }

  IconData get icon {
    switch (this) {
      case NetworkStatus.connected:
        return Icons.wifi;
      case NetworkStatus.disconnected:
        return Icons.wifi_off;
    }
  }

  Color get color {
    switch (this) {
      case NetworkStatus.connected:
        return AppColors.success;
      case NetworkStatus.disconnected:
        return AppColors.error;
    }
  }
}
