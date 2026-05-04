import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/note_time_format.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_model.dart';

/// Full-screen preview (e.g. navigation). Prefer [showNotePreviewBottomSheet] from the list.
class NotesDetails extends StatelessWidget {
  const NotesDetails({super.key, required this.note});

  final Notes note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note'),
        centerTitle: true,
        backgroundColor: scheme.inverseSurface,
        foregroundColor: scheme.onInverseSurface,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: NotePreviewSections(note: note),
            ),
          ),
          const Divider(height: 1),
          NotePreviewActionsBar(
            note: note,
            parentMessengerContext: context,
            onCloseSheet: () {
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// Draggable sheet: full title, description, timestamps, Edit / Delete.
Future<void> showNotePreviewBottomSheet(
  BuildContext parentContext,
  Notes note,
) {
  return showModalBottomSheet<void>(
    context: parentContext,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.92;

      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: maxHeight,
          child: Material(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 1,
              minChildSize: 0.45,
              maxChildSize: 1,
              builder: (context, scrollController) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 8, 4),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                          Expanded(
                            child: Text(
                              'Note preview',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                    Expanded(
                      child: NotePreviewScrollBody(
                        note: note,
                        scrollController: scrollController,
                      ),
                    ),
                    const Divider(height: 1),
                    NotePreviewActionsBar(
                      note: note,
                      parentMessengerContext: parentContext,
                      onCloseSheet: () {
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}

class NotePreviewScrollBody extends StatelessWidget {
  const NotePreviewScrollBody({
    super.key,
    required this.note,
    required this.scrollController,
  });

  final Notes note;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          sliver: SliverToBoxAdapter(child: NotePreviewSections(note: note)),
        ),
      ],
    );
  }
}

class NotePreviewSections extends StatelessWidget {
  const NotePreviewSections({super.key, required this.note});

  final Notes note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final created = formatDetailTimestamp(note.createdAt);
    final updated = formatDetailTimestamp(note.updatedAt);
    final body = note.description.trim().isEmpty
        ? 'No description'
        : note.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          note.title.trim().isEmpty ? 'Untitled' : note.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              body,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: note.description.trim().isEmpty
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
                fontStyle: note.description.trim().isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'DETAILS',
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        if (created != null)
          _MetaRow(
            icon: Icons.event_available_outlined,
            label: 'Created',
            value: created,
          ),
        if (updated != null) ...[
          if (created != null) const SizedBox(height: 10),
          _MetaRow(
            icon: Icons.update_rounded,
            label: 'Last updated',
            value: updated,
          ),
        ],
        if (created == null && updated == null)
          Text(
            'No saved timestamps for this note.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.35,
                  color: scheme.onSurface.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class NotePreviewActionsBar extends StatelessWidget {
  const NotePreviewActionsBar({
    super.key,
    required this.note,
    required this.parentMessengerContext,
    this.onCloseSheet,
  });

  final Notes note;
  final BuildContext parentMessengerContext;
  final VoidCallback? onCloseSheet;

  @override
  Widget build(BuildContext context) {
    final notesController = Get.find<NotesController>();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete note?'),
                      content: const Text(
                        'This removes the note from your account. This cannot be undone.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm != true) return;

                  final ok = await notesController.deleteNote(note.id ?? '');
                  if (!parentMessengerContext.mounted) return;
                  ScaffoldMessenger.of(parentMessengerContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok ? 'Note deleted' : 'Failed to delete note',
                      ),
                    ),
                  );
                  if (ok) onCloseSheet?.call();
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  notesController.startEditingNote(note);
                  onCloseSheet?.call();
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
