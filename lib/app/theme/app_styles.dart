import 'package:flutter/widgets.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppStyles {
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 20;
  static const double spacing2xl = 24;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const EdgeInsets pagePadding = EdgeInsets.all(spacingXl);
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    horizontal: spacingXl,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(spacingLg);
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: spacingXl,
    vertical: spacingSm,
  );

  static final BorderRadius borderRadiusSm = BorderRadius.circular(radiusSm);
  static final BorderRadius borderRadiusMd = BorderRadius.circular(radiusMd);
  static final BorderRadius borderRadiusLg = BorderRadius.circular(radiusLg);
  static final BorderRadius borderRadiusXl = BorderRadius.circular(radiusXl);

  static const TextStyle displayLarge = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 57,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 45,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle displaySmall = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle titleLarge = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle titleSmall = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 16,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 14,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 12,
  );
  static const TextStyle labelLarge = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: AppTypography.fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle heading1 = headlineLarge;
  static const TextStyle heading2 = headlineMedium;
  static const TextStyle heading3 = headlineSmall;
  static const TextStyle body = bodyMedium;
  static const TextStyle smallBody = bodySmall;

  static TextStyle primaryText(BuildContext context) =>
      bodyMedium.copyWith(color: AppColors.textPrimaryColor);

  static TextStyle secondaryText(BuildContext context) =>
      bodyMedium.copyWith(color: AppColors.textSecondaryColor);

  static TextStyle hintText(BuildContext context) =>
      bodySmall.copyWith(color: AppColors.textHintColor);

  static TextStyle heading(BuildContext context, {bool small = false}) =>
      (small ? headlineSmall : headlineMedium).copyWith(
        color: AppColors.textPrimaryColor,
      );

  static TextStyle title(BuildContext context) =>
      titleLarge.copyWith(color: AppColors.textPrimaryColor);

  static TextStyle button(BuildContext context) =>
      labelLarge.copyWith(color: AppColors.onPrimary);

  static TextStyle caption(BuildContext context) =>
      labelSmall.copyWith(color: AppColors.textSecondaryColor);
}
