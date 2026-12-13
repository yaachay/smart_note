import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';

import 'custom_dialog.dart';

Future<bool?> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String description,
  required String confirmText,
  required String cancelText,
}) {
  return showCustomDialog<bool>(
    context: context,
    title: title,
    centerTitle: false,
    child: ConfirmDialog(
      description: description,
      confirmText: confirmText,
      cancelText: cancelText,
    ),
  );
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.description,
    required this.confirmText,
    required this.cancelText,
    super.key,
  });

  final String description;
  final String confirmText;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          description,
          style: AppStyles.bodyMedium.copyWith(
            color: AppColors.textSecondaryColor,
          ),
        ),
        const SizedBox(height: 20),
        OverflowBar(
          alignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelText),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(confirmText),
            ),
          ],
        ),
      ],
    );
  }
}
