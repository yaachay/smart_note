import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Note'),
        actions: [
          IconButton(
            tooltip: 'settings'.tr(),
            onPressed: () => context.push(RouteNames.settings),
            icon: SvgPicture.asset(
              'assets/icons/settings.svg',
              width: 24,
              height: 24,
              color: AppColors.textPrimaryColor,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 50),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'searchNotes'.tr(),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            24.vGap,
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.note_add_outlined,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      16.vGap,
                      Text(
                        'noNotes'.tr(),
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      8.vGap,
                      Text(
                        'noNotesDescription'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      20.vGap,
                      FilledButton.icon(
                        onPressed: () => context.push(RouteNames.editor),
                        icon: const Icon(Icons.add),
                        label: Text('createNote'.tr()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'createNote'.tr(),
        onPressed: () => context.push(RouteNames.editor),
        child: const Icon(Icons.add),
      ),
    );
  }
}
