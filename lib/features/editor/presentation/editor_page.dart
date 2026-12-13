import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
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
    final controller = useMemoized(QuillController.basic);
    final isReadOnly = useState(controller.readOnly);
    useEffect(() => controller.dispose, [controller]);

    return Scaffold(
      appBar: AppBar(
        actions: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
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
                      showInlineCode: true,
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
                      showSubscript: false,
                      showSuperscript: false,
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
