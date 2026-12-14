import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/application/services/note_content_service.dart';
import 'package:smart_note/features/notes/application/services/note_services.dart';
import 'package:smart_note/features/notes/presentation/components/components.dart';
import 'package:smart_note/features/notes/presentation/widgets/widgets.dart';

class NotesPage extends HookConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = useState('');
    final authState = ref.watch(authStateProvider);
    final notesAsync = ref.watch(noteServicesProvider);
    final selectedNoteIds = useState<Set<String>>({});
    final selectedCount = selectedNoteIds.value.length;
    final selectMode = useState<bool>(false);

    return Scaffold(
      appBar: AppBar(
        title: selectMode.value
            ? Text(
                'selectedNotesCount'.tr(
                  namedArgs: {'count': selectedCount.toString()},
                ),
              )
            : Text('Smart Note'.tr()),
        actions: [
          if (selectMode.value) ...[
            IconButton(
              tooltip: 'deleteSelectedNotes'.tr(),
              onPressed: selectedCount > 0
                  ? () => _confirmDeleteSelected(
                      context,
                      ref,
                      selectedNoteIds,
                      selectMode,
                    )
                  : null,
              icon: const Icon(Icons.delete_outline),
            ),
            IconButton(
              tooltip: 'cancel'.tr(),
              onPressed: () {
                selectedNoteIds.value = {};
                selectMode.value = false;
              },
              icon: const Icon(Icons.close),
            ),
          ] else
            IconButton(
              tooltip: 'settings'.tr(),
              onPressed: () => context.push(RouteNames.settings),
              icon: SvgPicture.asset(
                'assets/icons/settings.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  AppColors.textPrimaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 16),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => searchQuery.value = value,
              decoration: InputDecoration(
                hintText: 'searchNotes'.tr(),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            24.vGap,
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(noteServicesProvider.notifier).refresh(),
                child: authState.isLoading
                    ? _scrollablePlaceholder(
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : notesAsync.when(
                        skipLoadingOnRefresh: false,
                        skipLoadingOnReload: false,
                        data: (notes) {
                          if (notes.isEmpty) {
                            return _scrollablePlaceholder(
                              child: NotesPlaceholder(
                                title: 'noNotes'.tr(),
                                description: 'noNotesDescription'.tr(),
                                action: FilledButton.icon(
                                  onPressed: () =>
                                      context.push(RouteNames.editor),
                                  icon: const Icon(Icons.add),
                                  label: Text('createNote'.tr()),
                                ),
                              ),
                            );
                          }

                          final query = searchQuery.value.trim().toLowerCase();
                          final filteredNotes = notes
                              .where(
                                (display) =>
                                    query.isEmpty ||
                                    notePlainText(display).contains(query),
                              )
                              .toList(growable: false);

                          if (filteredNotes.isEmpty) {
                            return _scrollablePlaceholder(
                              child: NotesPlaceholder(
                                title: 'noSearchResults'.tr(),
                                description: 'noSearchResultsDescription'.tr(),
                              ),
                            );
                          }

                          return ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: filteredNotes.length,
                            separatorBuilder: (context, index) => 8.vGap,
                            itemBuilder: (context, index) {
                              final note = filteredNotes[index];
                              final noteId = note.noteId;
                              return NoteCard(
                                note,
                                isSelectable: selectMode.value,
                                isSelected:
                                    noteId != null &&
                                    selectedNoteIds.value.contains(noteId),
                                onPressed: () {
                                  if (selectMode.value) {
                                    _setNoteSelected(
                                      selectedNoteIds,
                                      noteId,
                                      !selectedNoteIds.value.contains(noteId),
                                    );
                                    return;
                                  }
                                  context.push(RouteNames.editor, extra: note);
                                },
                                onLongPressed: () {
                                  selectMode.value = true;
                                  _setNoteSelected(
                                    selectedNoteIds,
                                    noteId,
                                    true,
                                  );
                                },
                                onSelecteChanged: (value) => _setNoteSelected(
                                  selectedNoteIds,
                                  noteId,
                                  value ?? false,
                                ),
                              );
                            },
                          );
                        },
                        error: (error, stackTrace) => _scrollablePlaceholder(
                          child: NotesPlaceholder(
                            title: 'failedToLoadNotes'.tr(),
                            action: TextButton(
                              onPressed: () => ref
                                  .read(noteServicesProvider.notifier)
                                  .refresh(),
                              child: Text('retry'.tr()),
                            ),
                          ),
                        ),
                        loading: () => _scrollablePlaceholder(
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: selectedCount == 0
          ? FloatingActionButton(
              tooltip: 'createNote'.tr(),
              onPressed: () => context.push(RouteNames.editor),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

Widget _scrollablePlaceholder({required Widget child}) {
  return LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [SizedBox(height: constraints.maxHeight, child: child)],
    ),
  );
}

void _setNoteSelected(
  ValueNotifier<Set<String>> selectedNoteIds,
  String? noteId,
  bool isSelected,
) {
  if (noteId == null || noteId.isEmpty) return;

  final updatedIds = Set<String>.of(selectedNoteIds.value);
  if (isSelected) {
    updatedIds.add(noteId);
  } else {
    updatedIds.remove(noteId);
  }
  selectedNoteIds.value = updatedIds;
}

Future<void> _confirmDeleteSelected(
  BuildContext context,
  WidgetRef ref,
  ValueNotifier<Set<String>> selectedNoteIds,
  ValueNotifier<bool> selectMode,
) async {
  final noteIds = List<String>.of(selectedNoteIds.value);
  if (noteIds.isEmpty) return;

  final shouldDelete = await showConfirmDialog(
    context: context,
    title: 'deleteSelectedNotesConfirmation'.tr(),
    description: 'deleteSelectedNotesDescription'.tr(),
    confirmText: 'delete'.tr(),
    cancelText: 'cancel'.tr(),
  );
  if (shouldDelete != true || !context.mounted) return;

  final failedIds = <String>{};
  Object? firstError;
  final noteServices = ref.read(noteServicesProvider.notifier);
  for (final noteId in noteIds) {
    try {
      await noteServices.deleteNote(noteId);
    } on NoteException catch (error) {
      failedIds.add(noteId);
      firstError ??= error;
    }
  }

  if (!context.mounted) return;
  selectedNoteIds.value = failedIds;
  if (selectedNoteIds.value.isEmpty) {
    selectMode.value = false;
  }
  if (firstError != null) {
    Toast.error(context, '${'failedToDeleteNote'.tr()} $firstError');
  }
}
