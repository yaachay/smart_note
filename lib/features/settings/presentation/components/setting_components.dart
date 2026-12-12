import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/settings/presentation/widgets/widgets.dart';

class SettingComponent extends StatelessWidget {
  const SettingComponent({required this.title, required this.items, super.key});
  final String title;
  final List<SettingItem> items;

  @override
  Widget build(BuildContext context) {
    return SeparatedColumn(
      padding: const EdgeInsets.all(20),
      separatorBuilder: () => 10.vGap,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppStyles.bodyLarge),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SeparatedColumn(
            separatorBuilder: () => Divider(color: AppColors.dividerColor),
            children: items,
          ),
        ),
      ],
    );
  }
}
