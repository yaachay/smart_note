import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/extensions/num_extension.dart';

Future<T?> showCustomDialog<T>({
  required BuildContext context,
  String? title,
  Widget? child,
  bool centerTitle = false,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) =>
        CustomDialog(title: title, centerTitle: centerTitle, child: child),
  );
}

class CustomDialog extends StatelessWidget {
  const CustomDialog({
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
    return Dialog(
      backgroundColor: AppColors.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SeparatedColumn(
        padding: const EdgeInsets.all(20),
        separatorBuilder: () => 16.vGap,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Text(
              title!,
              textAlign: centerTitle ? TextAlign.center : TextAlign.start,
              style: AppStyles.titleMedium.copyWith(
                color: AppColors.textPrimaryColor,
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}
