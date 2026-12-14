import 'package:flextras/flextras.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class AppInfoComponent extends HookWidget {
  const AppInfoComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final packageInfoFuture = useMemoized(() => PackageInfo.fromPlatform());
    final packageInfoSnapshot = useFuture(packageInfoFuture);

    if (packageInfoSnapshot.hasError) {
      return Text(
        packageInfoSnapshot.error.toString(),
        style: AppStyles.bodySmall.textColor(AppColors.error),
      );
    }

    final packageInfo = packageInfoSnapshot.data;
    if (packageInfo == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SeparatedColumn(
      children: [
        Text(
          packageInfo.appName,
          style: AppStyles.bodySmall.textColor(AppColors.textHintColor),
        ),
        Text(
          kDebugMode
              ? 'v${packageInfo.version}+${packageInfo.buildNumber}'
              : 'v${packageInfo.version}',
          style: AppStyles.bodySmall.textColor(AppColors.textHintColor),
        ),
        Text(
          'Made with ❤️ by @yaachay',
          style: AppStyles.bodySmall.textColor(AppColors.textHintColor),
        ),
      ],
      separatorBuilder: () => 2.vGap,
    );
  }
}
