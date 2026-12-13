import 'package:flutter/material.dart';
import 'package:smart_note/app/theme/app_colors.dart';
import 'package:smart_note/app/theme/app_styles.dart';

abstract final class Toast {
  static const Duration _defaultDuration = Duration(seconds: 3);

  static void show(
    BuildContext context,
    String message, {
    Color? color,
    IconData? icon,
    Duration duration = _defaultDuration,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: color ?? AppColors.textPrimaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  message,
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void success(
    BuildContext context,
    String message, {
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message,
      color: AppColors.success,
      icon: Icons.check_circle_outline,
      duration: duration,
    );
  }

  static void warning(
    BuildContext context,
    String message, {
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message,
      color: AppColors.warning,
      icon: Icons.warning_amber_outlined,
      duration: duration,
    );
  }

  static void info(
    BuildContext context,
    String message, {
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message,
      color: AppColors.info,
      icon: Icons.info_outline,
      duration: duration,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message,
      color: AppColors.error,
      icon: Icons.error_outline,
      duration: duration,
    );
  }
}
