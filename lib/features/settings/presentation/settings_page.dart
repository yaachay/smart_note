import 'package:easy_localization/easy_localization.dart';
import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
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

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: SeparatedColumn(
        separatorBuilder: () => 24.vGap,
        children: [
          SettingComponent(
            title: 'appearance'.tr(),
            items: [
              SettingItem(
                title: 'themeMode'.tr(),
                description: 'themeModeDescription'.tr(),
                trailing: DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox.shrink(),
                  items: ThemeMode.values
                      .map(
                        (mode) => DropdownMenuItem(
                          value: mode,
                          child: Text(_themeLabel(mode).tr()),
                        ),
                      )
                      .toList(),
                  onChanged: (mode) {
                    if (mode != null) {
                      _updateTheme(context, ref, mode);
                    }
                  },
                ),
              ),
              SettingItem(
                title: 'language'.tr(),
                description: 'languageDescription'.tr(),
                trailing: DropdownButton<Locale>(
                  value: selectedLocale,
                  underline: const SizedBox.shrink(),
                  items: locales
                      .map(
                        (option) => DropdownMenuItem(
                          value: option.locale,
                          child: Text(option.labelKey.tr()),
                        ),
                      )
                      .toList(),
                  onChanged: (locale) {
                    if (locale != null) {
                      _updateLocale(context, ref, locale);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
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
        _showSettingsError(context, error);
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
        _showSettingsError(context, error);
      }
    }
  }

  static void _showSettingsError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${'settingsUpdateFailed'.tr()} ($error)')),
    );
  }
}
