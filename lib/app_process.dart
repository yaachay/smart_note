import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'app/app.dart';
import 'core/network/network_providers.dart';

class AppProcess extends ConsumerWidget {
  const AppProcess({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final networkStatus = ref.watch(networkStatusProvider);

    return SmartNoteApp(themeMode: themeMode, networkStatus: networkStatus);
  }
}
