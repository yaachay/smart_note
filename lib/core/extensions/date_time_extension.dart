import 'package:easy_localization/easy_localization.dart';

extension DateTimeExtension on DateTime {
  String get format => DateFormat('MMM dd, yyyy • hh:mm aa').format(this);
}
