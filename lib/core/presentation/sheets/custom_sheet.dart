import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/extensions/num_extension.dart';

Future<void> showCustomSheet({
  required BuildContext context,
  String? title,
  Widget? child,
  bool centerTitle = false,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) =>
        CustomSheet(title: title, centerTitle: centerTitle, child: child),
  );
}

class CustomSheet extends StatelessWidget {
  const CustomSheet({
    super.key,
    this.title,
    this.child,
    this.centerTitle = true,
  });
  final String? title;
  final Widget? child;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    return SeparatedColumn(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      separatorBuilder: () => 5.vGap,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        5.vGap,
        Container(
          width: 40,
          height: 5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.dividerColor,
          ),
        ),
        if (title != null)
          SizedBox(
            width: double.infinity,
            child: Text(
              title!,
              textAlign: centerTitle ? TextAlign.center : TextAlign.start,
              style: AppStyles.titleMedium.copyWith(
                color: AppColors.textPrimaryColor,
              ),
            ),
          ),
        ?child,
        10.vGap,
      ],
    );
  }
}
