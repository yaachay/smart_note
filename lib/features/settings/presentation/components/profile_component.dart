import 'package:easy_localization/easy_localization.dart';
import 'package:flextras/flextras.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class ProfileComponent extends StatelessWidget {
  const ProfileComponent({
    required this.title,
    super.key,
    this.onLogin,
    this.onLogout,
  });
  final String title;
  final VoidCallback? onLogin;
  final VoidCallback? onLogout;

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
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.zero,
          child: SeparatedRow(
            separatorBuilder: () => 10.hGap,
            padding: const EdgeInsets.all(15),
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CupertinoBtn(
                onPressed: () => showCustomPhotoView(
                  context,
                  images: [
                    'https://encrypted-tbn0.gstatic.com/licensed-image?q=tbn:ANd9GcRPMNKWjZgqS_z3Vn5s_dQ8TwZeybPap1xcHYlQTsBpMvpxF7TVzaRbmTevEZiRvCrfG_RSogU1c0QMQfuuZuf7qHzuZi943O06H8l84eR9qFres2oat1FsVPLJx14u3B1NMmydJCYVNA&s=19',
                  ],
                  heroTag: 'profile-avator',
                ),
                child: Hero(
                  tag: 'profile-avator',
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: const Icon(
                      CupertinoIcons.person_alt_circle_fill,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SeparatedColumn(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  separatorBuilder: () => 1.vGap,
                  children: [
                    Text('guestMode'.tr(), style: AppStyles.bodyLarge.bold),
                    Text(
                      'guestDescription'.tr(),
                      style: AppStyles.bodyMedium.textColor(
                        AppColors.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              LoadingBtn(
                onPressed: () => onLogin?.call(),
                tooltip: 'login'.tr(),
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: AppColors.backgroundColor,
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    'assets/icons/google.svg',
                    width: 32,
                    height: 32,
                  ),
                ),
              ),
              // LoadingBtn(
              //   onPressed: () => onLogout?.call(),
              //   tooltip: 'logout'.tr(),
              //   borderRadius: BorderRadius.circular(50),
              //   child: Container(
              //     width: 45,
              //     height: 45,
              //     decoration: BoxDecoration(
              //       borderRadius: BorderRadius.circular(50),
              //       color: AppColors.error.withValues(alpha: 0.15),
              //     ),
              //     child: const Icon(
              //       Icons.logout,
              //       size: 28,
              //       color: AppColors.error,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }
}
