import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'app/app.dart';

class AppProcess extends ConsumerWidget {
  const AppProcess({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return SmartNoteApp(themeMode: themeMode);
  }
}
