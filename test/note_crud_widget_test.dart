import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/localization/app_localization.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/editor/presentation/editor_page.dart';
import 'package:smart_note/features/notes/domain/models/note.dart';
import 'package:smart_note/features/notes/domain/repositories/note_repo.dart';
import 'package:smart_note/features/notes/infrastructure/repositories/note_repo_impl.dart';
import 'package:smart_note/features/notes/presentation/notes_page.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('creates, edits, and deletes notes through the UI', (
    tester,
  ) async {
    final repo = _MemoryNoteRepo();
    final router = GoRouter(
      initialLocation: '/notes',
      routes: [
        GoRoute(path: '/notes', builder: (context, state) => const NotesPage()),
        GoRoute(
          path: '/editor',
          builder: (context, state) {
            final extra = state.extra;
            if (extra != null && extra is! Note) {
              throw ArgumentError.value(extra, 'state.extra');
            }
            return EditorPage(note: extra as Note?);
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.translationsPath,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: AppLocalization.englishLocale,
        saveLocale: false,
        child: Builder(
          builder: (context) => ProviderScope(
            overrides: [noteRepoProvider.overrideWithValue(repo)],
            child: MaterialApp.router(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                ...context.localizationDelegates,
                FlutterQuillLocalizations.delegate,
              ],
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Note'));
    await tester.pumpAndSettle();
    expect(find.text('New Note'), findsOneWidget);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Untitled Note'), findsOneWidget);
    expect(repo.notes, hasLength(1));

    await tester.tap(find.text('Untitled Note'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Note'), findsOneWidget);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(repo.updateCount, 1);

    await tester.tap(find.byTooltip('Delete Note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(repo.notes, isEmpty);
    expect(find.text('No Notes Yet'), findsOneWidget);
  });

  testWidgets('deletes selected notes from the notes page', (tester) async {
    const note = Note(
      noteId: 'selected-note',
      content: '[{"insert":"Selected note\\n"}]',
    );
    const secondNote = Note(
      noteId: 'second-selected-note',
      content: '[{"insert":"Second note\\n"}]',
    );
    final repo = _MemoryNoteRepo()
      ..seed(note)
      ..seed(secondNote);
    final router = GoRouter(
      initialLocation: '/notes',
      routes: [
        GoRoute(path: '/notes', builder: (context, state) => const NotesPage()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.translationsPath,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: AppLocalization.englishLocale,
        saveLocale: false,
        child: Builder(
          builder: (context) => ProviderScope(
            overrides: [noteRepoProvider.overrideWithValue(repo)],
            child: MaterialApp.router(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                ...context.localizationDelegates,
                FlutterQuillLocalizations.delegate,
              ],
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Selected note'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);

    await tester.tap(find.text('Selected note'));
    await tester.pumpAndSettle();
    expect(find.text('0 selected'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Delete selected notes'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await tester.longPress(find.text('Selected note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second note'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Selected note'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);

    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Selected note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second note'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete selected notes'));
    await tester.pumpAndSettle();
    expect(find.text('Delete the selected notes?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repo.notes, isEmpty);
    expect(find.text('No Notes Yet'), findsOneWidget);
  });
}

class _MemoryNoteRepo implements NoteRepo {
  final Map<String, Note> _notes = {};
  int updateCount = 0;

  void seed(Note note) {
    final noteId = note.noteId;
    if (noteId == null) throw ArgumentError.notNull('note.noteId');
    _notes[noteId] = note;
  }

  List<Note> get notes => _notes.values.toList(growable: false);

  @override
  Future<List<Note>> getAll() async => notes;

  @override
  Future<Note?> getById(String noteId) async => _notes[noteId];

  @override
  Future<void> create(Note note) async {
    final noteId = note.noteId;
    if (noteId == null) throw ArgumentError.notNull('note.noteId');
    _notes[noteId] = note;
  }

  @override
  Future<void> update(Note note) async {
    final noteId = note.noteId;
    if (noteId == null || !_notes.containsKey(noteId)) {
      throw const NoteException('Note does not exist.');
    }
    _notes[noteId] = note;
    updateCount++;
  }

  @override
  Future<void> delete(String noteId) async {
    _notes.remove(noteId);
  }
}
