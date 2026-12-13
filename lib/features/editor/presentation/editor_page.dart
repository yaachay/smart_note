import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/application/services/note_content_service.dart';
import 'package:smart_note/features/notes/application/services/note_services.dart';
import 'package:smart_note/features/notes/domain/models/models.dart';

class EditorPage extends StatefulHookConsumerWidget {
  const EditorPage({super.key, this.note});
  final Note? note;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(() {
      final document = noteDocumentFromContent(widget.note?.content);
      return QuillController(
        document: document,
        selection: TextSelection.collapsed(offset: document.length - 1),
      );
    }, [widget.note?.noteId, widget.note?.content]);
    final isReadOnly = useState(controller.readOnly);
    final isSaving = useState(false);
    useEffect(() => controller.dispose, [controller]);

    Future<void> saveNote() async {
      if (isSaving.value) return;
      isSaving.value = true;
      try {
        final content = noteDocumentToContent(controller.document);
        final service = ref.read(noteServicesProvider.notifier);
        final note = widget.note;
        if (note == null) {
          await service.createNote(content: content);
        } else {
          await service.updateNote(note, content: content);
        }
        if (context.mounted) context.pop();
      } on NoteException catch (error) {
        if (context.mounted) {
          Toast.error(context, '${'failedToSaveNote'.tr()} $error');
        }
      } on ArgumentError catch (error) {
        if (context.mounted) {
          Toast.error(context, '${'failedToSaveNote'.tr()} $error');
        }
      } finally {
        if (context.mounted) isSaving.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'save'.tr(),
                  onPressed: isSaving.value || isReadOnly.value
                      ? null
                      : saveNote,
                  icon: isSaving.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    alignment: Alignment.centerLeft,
                    axis: Axis.horizontal,
                    child: child,
                  ),
                  child: isReadOnly.value
                      ? null
                      : Row(
                          children: [
                            IconButton(
                              tooltip: 'undo'.tr(),
                              onPressed: controller.hasUndo
                                  ? controller.undo
                                  : null,
                              color: AppColors.primary,
                              icon: const Icon(Icons.undo),
                            ),
                            IconButton(
                              tooltip: 'redo'.tr(),
                              onPressed: controller.hasRedo
                                  ? controller.redo
                                  : null,
                              color: AppColors.primary,
                              icon: const Icon(Icons.redo),
                            ),
                          ],
                        ),
                ),
                IconButton(
                  tooltip: 'search'.tr(),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        QuillToolbarSearchDialog(controller: controller),
                  ),
                  color: AppColors.primary,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isReadOnly.value = !isReadOnly.value;
            controller.readOnly = isReadOnly.value;
          });
        },
        child: Icon(isReadOnly.value ? Icons.edit : Icons.remove_red_eye),
      ),
      body: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                SizeTransition(sizeFactor: animation, child: child),
            child: isReadOnly.value
                ? null
                : QuillSimpleToolbar(
                    controller: controller,
                    config: const QuillSimpleToolbarConfig(
                      toolbarIconAlignment: WrapAlignment.start,
                      toolbarIconCrossAlignment: WrapCrossAlignment.start,
                      toolbarRunSpacing: 0,
                      showDividers: false,
                      showFontFamily: false,
                      showFontSize: false,
                      showSmallButton: false,
                      showUnderLineButton: true,
                      showStrikeThrough: true,
                      showInlineCode: false,
                      showColorButton: true,
                      showBackgroundColorButton: true,
                      showClearFormat: true,
                      showAlignmentButtons: true,
                      showLeftAlignment: false,
                      showCenterAlignment: false,
                      showRightAlignment: false,
                      showJustifyAlignment: true,
                      showHeaderStyle: true,
                      showListNumbers: true,
                      showListBullets: true,
                      showListCheck: true,
                      showCodeBlock: true,
                      showQuote: true,
                      showIndent: true,
                      showLink: true,
                      showUndo: false,
                      showRedo: false,
                      showDirection: false,
                      showSearchButton: false,
                      showSubscript: true,
                      showSuperscript: true,
                    ),
                  ),
          ),
          Expanded(
            child: QuillEditor.basic(
              controller: controller,
              config: QuillEditorConfig(
                padding: const EdgeInsets.all(20),
                placeholder: 'editorPlaceholder'.tr(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
