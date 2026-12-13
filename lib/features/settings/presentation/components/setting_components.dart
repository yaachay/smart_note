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
      separatorBuilder: () => 5.vGap,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.bodyMedium.copyWith(color: AppColors.primary),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: SeparatedColumn(
            separatorBuilder: () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                color: AppColors.dividerColor,
                thickness: 1,
                height: 1.2,
              ),
            ),
            children: items,
          ),
        ),
      ],
    );
  }
}
