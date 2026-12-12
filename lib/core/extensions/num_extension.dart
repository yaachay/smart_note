import 'package:flutter/material.dart';

extension NumExtension on num {
  Widget get vGap => SizedBox(height: toDouble());
  Widget get hGap => SizedBox(width: toDouble());
  Widget get sGap => SizedBox(width: toDouble(), height: toDouble());
}
