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
    this.onPressed,
  });
  final String title;
  final String description;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoBtn(
      onPressed: onPressed,
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      disabledColor: Colors.transparent,
      child: SeparatedRow(
        separatorBuilder: () => 10.hGap,
        children: [
          ?leading,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.bodyMedium.semiBold
                      .textColor(AppColors.textPrimaryColor)
                      .lineHeight(2),
                ),
                Text(
                  description,
                  style: AppStyles.bodySmall
                      .textColor(AppColors.textSecondaryColor)
                      .lineHeight(1.5),
                ),
              ],
            ),
          ),
          ?trailing,
          Icon(
            Icons.arrow_forward_ios,
            size: 18,
            color: AppColors.textHintColor,
          ),
        ],
      ),
    );
  }
}
