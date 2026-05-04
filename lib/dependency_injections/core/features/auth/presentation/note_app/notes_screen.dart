import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/add_or_update_submit_button.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/note_time_format.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_details.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_model.dart';
import 'package:get/get.dart';

class NotesScreen extends StatelessWidget {
  NotesScreen({super.key});

  final NotesController notesController = Get.find<NotesController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        centerTitle: true,
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: Obx(() {
                final showForm = notesController.isAdd.value;
                final addLoading = notesController.isLoading.value;
                final updateLoading = notesController.isUpdateLoading.value;
                final editingId = notesController.editingNoteId.value;
                final isEditing = editingId != null && editingId.isNotEmpty;
                final loading = addLoading || updateLoading;
                if (!showForm) return const SizedBox.shrink();
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: notesController.titleController,
                        decoration: const InputDecoration(labelText: 'Title'),
                      ),
                      TextField(
                        controller: notesController.descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: AddOrUpdateSubmitButton(
                          loading: loading,
                          isEditing: isEditing,
                          onPressed: () async {
                            final wasEditing = isEditing;
                            final ok = await notesController.submitNoteForm();
                            if (!context.mounted) return;
                            final message = wasEditing
                                ? (ok
                                      ? 'Note updated successfully'
                                      : 'Failed to update note')
                                : (ok
                                      ? 'Note added successfully'
                                      : 'Failed to add note');
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(message)));
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            Expanded(
              child: Obx(() {
                notesController.isDeleteLoading.value;
                notesController.isUpdateLoading.value;
                if (notesController.isFetchingNotesLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (notesController.notes.isEmpty) {
                  return const Center(child: Text('No notes found'));
                }
                return ListView.builder(
                  itemCount: notesController.notes.length,
                  itemBuilder: (context, index) {
                    final note = notesController.notes[index];
                    final timeLine = formatNoteTimestampLine(
                      updatedAt: note.updatedAt,
                      createdAt: note.createdAt,
                    );
                    return Card(
                      elevation: 2,
                      color: const Color.fromARGB(255, 37, 37, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        isThreeLine: timeLine != null,
                        onTap: () {
                          showNotePreviewBottomSheet(context, note);
                        },
                        title: Text(
                          note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: _NoteTileSubtitle(
                          note: note,
                          timeLine: timeLine,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: notesController.isDeleteLoading.value
                                  ? null
                                  : () async {
                                      final ok = await notesController
                                          .deleteNote(note.id ?? '');
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'Note deleted'
                                                : 'Failed to delete note',
                                          ),
                                        ),
                                      );
                                    },
                              icon: const Icon(Icons.delete),
                            ),
                            IconButton(
                              onPressed: notesController.isUpdateLoading.value
                                  ? null
                                  : () {
                                      notesController.startEditingNote(note);
                                    },
                              icon: const Icon(Icons.edit),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: notesController.toggleAddNote,
        child: Obx(
          () => Icon(notesController.isAdd.value ? Icons.close : Icons.add),
        ),
      ),
    );
  }
}

class _NoteTileSubtitle extends StatelessWidget {
  const _NoteTileSubtitle({required this.note, required this.timeLine});

  final Notes note;
  final String? timeLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          note.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            height: 1.25,
            color: scheme.onSurface.withValues(alpha: 0.88),
          ),
        ),
        if (timeLine != null) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 12.5,
                color: muted.withValues(alpha: 0.75),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  timeLine!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    height: 1.1,
                    letterSpacing: 0.2,
                    fontWeight: FontWeight.w500,
                    color: muted.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
