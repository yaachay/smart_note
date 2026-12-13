import 'package:cached_network_image/cached_network_image.dart';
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
    this.user,
    this.isLoading = false,
    this.isLoginSupported = true,
  });

  final String title;
  final Future<void> Function()? onLogin;
  final Future<void> Function()? onLogout;
  final User? user;
  final bool isLoading;
  final bool isLoginSupported;

  @override
  Widget build(BuildContext context) {
    final displayName = user?.userName?.trim();
    final profileTitle = user == null
        ? 'guestMode'.tr()
        : displayName == null || displayName.isEmpty
        ? user!.userEmail ?? 'account'.tr()
        : displayName;
    final profileDescription = user == null
        ? (isLoginSupported ? 'guestDescription' : 'authUnavailable').tr()
        : user!.userEmail ?? '';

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
              _buildAvatar(),
              Expanded(
                child: SeparatedColumn(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  separatorBuilder: () => 1.vGap,
                  children: [
                    Text(
                      profileTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.bodyLarge.bold,
                    ),
                    if (profileDescription.isNotEmpty)
                      Text(
                        profileDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.bodyMedium.textColor(
                          AppColors.textSecondaryColor,
                        ),
                      ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (user == null && !isLoginSupported)
                Icon(Icons.info_outline, color: AppColors.textHintColor)
              else
                LoadingBtn(
                  onPressed: user == null ? onLogin : onLogout,
                  tooltip: (user == null ? 'login' : 'logout').tr(),
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: AppColors.backgroundColor,
                    ),
                    alignment: Alignment.center,
                    child: user == null
                        ? SvgPicture.asset(
                            'assets/icons/google.svg',
                            width: 32,
                            height: 32,
                          )
                        : const Icon(
                            Icons.logout,
                            size: 28,
                            color: AppColors.error,
                          ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    final photoUrl =
        user?.photoURL ??
        'https://cdn.i-scmp.com/sites/default/files/d8/images/methode/2020/06/08/4b0bdfc6-a639-11ea-8ea0-d7434be00753_image_hires_121748.jpg';
    final haveAvatar = photoUrl.isEmpty;
    const placeholder = Icon(
      CupertinoIcons.person_alt_circle_fill,
      size: 50,
      fill: 1,
      color: AppColors.primary,
    );

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary),
      ),
      child: ClipOval(
        child: haveAvatar
            ? const Center(child: placeholder)
            : CachedNetworkImage(
                imageUrl: photoUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorWidget: (context, error, stackTrace) =>
                    const Center(child: placeholder),
              ),
      ),
    );
  }
}
