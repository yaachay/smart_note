import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';

import '../overlay_layer.dart';
import 'router/app_router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

export 'localization/app_localization.dart';
export 'providers/app_providers.dart';
export 'providers/locale_provider.dart';
export 'router/app_router.dart';
export 'router/route_names.dart';
export 'theme/app_colors.dart';
export 'theme/app_styles.dart';
export 'theme/app_theme.dart';
export 'theme/app_typography.dart';

class SmartNoteApp extends StatefulWidget {
  const SmartNoteApp({
    required this.themeMode,
    required this.networkStatus,
    super.key,
  });

  final ThemeMode themeMode;
  final AsyncValue<NetworkStatus> networkStatus;

  @override
  State<SmartNoteApp> createState() => _SmartNoteAppState();
}

class _SmartNoteAppState extends State<SmartNoteApp>
    with WidgetsBindingObserver {
  late Brightness _platformBrightness;

  @override
  void initState() {
    super.initState();
    _platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    WidgetsBinding.instance.addObserver(this);
    _syncBrightness();
  }

  @override
  void didUpdateWidget(covariant SmartNoteApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBrightness();
  }

  @override
  void didChangePlatformBrightness() {
    _platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _syncBrightness();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _syncBrightness() {
    final brightness = switch (widget.themeMode) {
      ThemeMode.system => _platformBrightness,
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
    };
    if (AppColors.brightnessNotifier.value != brightness) {
      AppColors.isDarkMode = brightness == Brightness.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Brightness>(
      valueListenable: AppColors.brightnessNotifier,
      builder: (context, _, _) {
        return MaterialApp.router(
          title: 'Smart Note',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: widget.themeMode,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: [
            ...context.localizationDelegates,
            const _FlutterQuillFallbackDelegate(),
          ],
          routerConfig: appRouter,
          builder: (context, child) {
            return OverlayLayer(
              networkStatus: widget.networkStatus,
              child: child!,
            );
          },
          themeAnimationDuration: const Duration(milliseconds: 200),
          themeAnimationCurve: Curves.easeInOut,
        );
      },
    );
  }
}

class _FlutterQuillFallbackDelegate
    extends LocalizationsDelegate<FlutterQuillLocalizations> {
  const _FlutterQuillFallbackDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FlutterQuillLocalizations> load(Locale locale) {
    final quillLocale = FlutterQuillLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
    return FlutterQuillLocalizations.delegate.load(quillLocale);
  }

  @override
  bool shouldReload(covariant _FlutterQuillFallbackDelegate old) => false;
}
