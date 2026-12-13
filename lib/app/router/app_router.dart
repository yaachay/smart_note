import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/editor/presentation/editor_page.dart';
import '../../features/notes/domain/models/note.dart';
import '../../features/notes/presentation/notes_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import 'route_names.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RouteNames.notes,
  routes: [
    GoRoute(path: '/', redirect: (context, state) => RouteNames.notes),
    GoRoute(
      path: RouteNames.notes,
      name: RouteNames.notesName,
      builder: (context, state) => const NotesPage(),
    ),
    GoRoute(
      path: RouteNames.editor,
      name: RouteNames.editorName,
      builder: (context, state) {
        final extra = state.extra;
        if (extra == null) return const EditorPage();
        if (extra is! Note) {
          throw ArgumentError.value(extra, 'state.extra', 'Expected a Note.');
        }
        return EditorPage(note: extra);
      },
    ),
    GoRoute(
      path: RouteNames.settings,
      name: RouteNames.settingsName,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: Text('somethingWentWrong'.tr())),
    body: Center(child: Text(state.error?.toString() ?? 'unknownError'.tr())),
  ),
);
