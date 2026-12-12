import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class SettingItem extends StatelessWidget {
  const SettingItem({
    required this.title,
    required this.description,
    super.key,
    this.leading,
    this.trailing,
  });
  final String title;
  final String description;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SeparatedRow(
      crossAxisAlignment: CrossAxisAlignment.start,
      padding: const EdgeInsets.all(5),
      separatorBuilder: () => 10.hGap,
      children: [
        ?leading,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppStyles.titleMedium.copyWith(
                  color: AppColors.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppStyles.bodySmall.copyWith(
                  color: AppColors.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
