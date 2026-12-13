import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';
import 'package:smart_note/features/notes/application/services/note_content_service.dart';
import 'package:smart_note/features/notes/domain/models/models.dart';

class NoteCard extends HookWidget {
  const NoteCard(
    this.note, {
    super.key,
    this.isSelected = false,
    this.isSelectable = false,
    this.onPressed,
    this.onLongPressed,
    this.onSelecteChanged,
  });
  final Note note;
  final bool isSelected;
  final bool isSelectable;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPressed;
  final void Function(bool?)? onSelecteChanged;

  @override
  Widget build(BuildContext context) {
    final content = notePlainText(note).trim();
    final createdAt = note.createdAt;
    final updatedAt = note.updatedAt;
    final isModified = updatedAt != createdAt;

    return CupertinoBtn(
      onPressed: onPressed,
      onLongPress: onLongPressed,
      child: ColoredBox(
        color: AppColors.cardColor,
        child: SeparatedRow(
          separatorBuilder: () => 10.hGap,
          padding: const EdgeInsets.fromLTRB(5, 8, 5, 5),
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: isSelectable
                  ? Checkbox(value: isSelected, onChanged: onSelecteChanged)
                  : null,
            ),
            Expanded(
              child: SeparatedColumn(
                crossAxisAlignment: CrossAxisAlignment.start,
                separatorBuilder: () => 2.vGap,
                children: [
                  Text(
                    content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyMedium.textColor(
                      AppColors.textPrimaryColor,
                    ),
                  ),
                  if (createdAt != null && updatedAt != null)
                    Text(
                      (isModified ? updatedAt : createdAt).format,
                      style: AppStyles.bodySmall.textColor(
                        AppColors.textHintColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
