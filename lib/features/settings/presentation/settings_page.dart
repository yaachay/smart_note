import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/settings/presentation/components/components.dart';
import 'package:smart_note/features/settings/presentation/widgets/widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final selectedLocale = ref.watch(selectedLocaleProvider);
    final locales = ref.watch(supportedLocaleOptionsProvider);
    final authState = ref.watch(authStateProvider);

    ref.listen(authStateProvider, (previous, next) {
      if (next.hasError && previous?.hasError != true) {
        Toast.error(context, '${'failedToLoadAccount'.tr()} ${next.error}');
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: SingleChildScrollView(
        child: SeparatedColumn(
          separatorBuilder: () => 20.vGap,
          padding: const EdgeInsets.all(12),
          children: [
            ProfileComponent(
              title: 'account'.tr(),
              user: authState.asData?.value,
              isLoading: authState.isLoading,
              isLoginSupported:
                  GoogleLoginService.isSupported &&
                  FirebaseInitializer.isInitialized,
              onLogin: () => _signInWithGoogle(context, ref),
              onLogout: () => _confirmSignOut(context, ref),
            ),
            SettingComponent(
              title: 'appearance'.tr(),
              items: [
                SettingItem(
                  title: 'themeMode'.tr(),
                  description: 'themeModeDescription'.tr(),
                  trailing: Text(
                    _themeLabel(themeMode).tr(),
                    style: AppStyles.bodyMedium.semiBold.textColor(
                      AppColors.primary,
                    ),
                  ),
                  onPressed: () => showCustomSheet(
                    context: context,
                    title: 'themeMode'.tr(),
                    centerTitle: true,
                    child: SeparatedColumn(
                      separatorBuilder: () => Divider(
                        color: AppColors.dividerColor,
                        thickness: 1,
                        height: 1.2,
                      ),
                      children: ThemeMode.values
                          .map(
                            (e) => CupertinoBtn(
                              onPressed: () {
                                _updateTheme(context, ref, e);
                                Navigator.of(context).pop();
                              },
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _themeLabel(e).tr(),
                                    style: AppStyles.bodyMedium.textColor(
                                      AppColors.textPrimaryColor,
                                    ),
                                  ),
                                  Icon(
                                    Icons.check_rounded,
                                    color: e == themeMode
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                SettingItem(
                  title: 'language'.tr(),
                  description: 'languageDescription'.tr(),
                  trailing: SvgPicture.asset(
                    'assets/flags/${selectedLocale.languageCode}.svg',
                    width: 20,
                    height: 20,
                  ),
                  onPressed: () => showCustomSheet(
                    context: context,
                    title: 'language'.tr(),
                    centerTitle: true,
                    child: SeparatedRow(
                      separatorBuilder: () => 10.hGap,
                      children: locales
                          .map(
                            (e) => Expanded(
                              child: CupertinoBtn(
                                onPressed: () {
                                  _updateLocale(context, ref, e.locale);
                                  Navigator.of(context).pop();
                                },
                                child: Stack(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardColor,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: selectedLocale == e.locale
                                              ? AppColors.primary
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          10.vGap,
                                          SvgPicture.asset(
                                            'assets/flags/${e.locale.languageCode}.svg',
                                            width: 26,
                                            height: 26,
                                          ),
                                          5.vGap,
                                          Text(
                                            e.labelKey.tr(),
                                            style: AppStyles.body,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 5,
                                      right: 5,
                                      child: Icon(
                                        Icons.check_circle,
                                        color: selectedLocale == e.locale
                                            ? AppColors.primary
                                            : Colors.transparent,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
            const AppInfoComponent(),
          ],
        ),
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'systemDefault',
    ThemeMode.light => 'lightMode',
    ThemeMode.dark => 'darkMode',
  };

  static Future<void> _updateTheme(
    BuildContext context,
    WidgetRef ref,
    ThemeMode mode,
  ) async {
    try {
      await ref.read(themeModeProvider.notifier).setThemeMode(mode);
    } catch (error) {
      if (context.mounted) {
        Toast.error(context, '${'settingsUpdateFailed'.tr()} $error');
      }
    }
  }

  static Future<void> _updateLocale(
    BuildContext context,
    WidgetRef ref,
    Locale locale,
  ) async {
    try {
      await context.setLocale(locale);
      await ref.read(selectedLocaleProvider.notifier).setLocale(locale);
    } catch (error) {
      if (context.mounted) {
        Toast.error(context, '${'settingsUpdateFailed'.tr()} $error');
      }
    }
  }

  static Future<void> _signInWithGoogle(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final user = await ref.read(authServiceProvider).signInWithGoogle();
      if (context.mounted && user != null) {
        Toast.success(context, 'signInSuccessful'.tr());
      }
    } on FirebaseAuthException catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on GoogleSignInException catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on HiveError catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on StateError catch (error) {
      if (context.mounted) _showAuthError(context, error);
    }
  }

  static Future<void> _confirmSignOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final shouldSignOut = await showConfirmDialog(
      context: context,
      title: 'signOut'.tr(),
      description: 'confirmSignOut'.tr(),
      confirmText: 'signOut'.tr(),
      cancelText: 'cancel'.tr(),
    );
    if (shouldSignOut != true || !context.mounted) return;

    try {
      await ref.read(authServiceProvider).signOut();
      if (context.mounted) {
        Toast.success(context, 'signOutSuccessful'.tr());
      }
    } on FirebaseAuthException catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on GoogleSignInException catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on HiveError catch (error) {
      if (context.mounted) _showAuthError(context, error);
    } on StateError catch (error) {
      if (context.mounted) _showAuthError(context, error);
    }
  }

  static void _showAuthError(BuildContext context, Object error) {
    Toast.error(context, '${'authenticationFailed'.tr()} $error');
  }
}
