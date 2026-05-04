import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/note_service.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_model.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class NotesController extends GetxController {
  final RxList<Notes> notes = RxList<Notes>();
  final RxBool isLoading = false.obs;
  final RxBool isDeleteLoading = false.obs;
  final RxBool isFetchingNotesLoading = false.obs;
  final RxBool isUpdateLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    fetchNotes();
  }

  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  final RxBool isAdd = false.obs;
  /// When non-null, the form is editing this Firestore document id.
  final Rxn<String> editingNoteId = Rxn<String>();
  Notes? _noteBeingEdited;

  void toggleAddNote() {
    if (isAdd.value) {
      isAdd.value = false;
      _clearFormState();
    } else {
      editingNoteId.value = null;
      _noteBeingEdited = null;
      titleController.clear();
      descriptionController.clear();
      isAdd.value = true;
    }
  }

  void _clearFormState() {
    editingNoteId.value = null;
    _noteBeingEdited = null;
    titleController.clear();
    descriptionController.clear();
  }

  void startEditingNote(Notes note) {
    final id = note.id;
    if (id == null || id.isEmpty) return;
    editingNoteId.value = id;
    _noteBeingEdited = note;
    titleController.text = note.title;
    descriptionController.text = note.description;
    isAdd.value = true;
  }

  Map<String, dynamic> get notesBody => {
    'title': titleController.text,
    'description': descriptionController.text,
    'createdAt': DateTime.now().toIso8601String(),
    'updatedAt': DateTime.now().toIso8601String(),
    'id': DateTime.now().millisecondsSinceEpoch.toString(),
  };

  Future<void> fetchNotes() async {
    try {
      isFetchingNotesLoading.value = true;
      notes.value = await NoteServiceImpl().fetchNotes();
      debugPrint('fetchNotes: ${notes.length} notes');
    } catch (e, st) {
      debugPrint('fetchNotes failed: $e\n$st');
    } finally {
      isFetchingNotesLoading.value = false;
    }
  }

  Future<bool> clickAddNote() async {
    try {
      isLoading.value = true;
      final note = Notes.fromMap(notesBody);
      final saved = await NoteServiceImpl().addNote(note);
      if (!saved) {
        return false;
      }
      notes.add(note);
      titleController.clear();
      descriptionController.clear();
      try {
        notes.value = await NoteServiceImpl().fetchNotes();
      } catch (e, st) {
        debugPrint(
          'clickAddNote: refresh from server failed, keeping local list: $e\n$st',
        );
      }
      return true;
    } catch (e, st) {
      debugPrint('clickAddNote failed: $e\n$st');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> clickUpdateNote(String noteId) async {
    try {
      isUpdateLoading.value = true;
      final original = _noteBeingEdited;
      final note = Notes(
        id: noteId,
        title: titleController.text,
        description: descriptionController.text,
        createdAt: original?.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
      );
      final updated = await NoteServiceImpl().updateNote(noteId, note);
      if (!updated) {
        return false;
      }
      titleController.clear();
      descriptionController.clear();
      editingNoteId.value = null;
      _noteBeingEdited = null;
      try {
        notes.value = await NoteServiceImpl().fetchNotes();
      } catch (e, st) {
        debugPrint(
          'clickUpdateNote: refresh from server failed, refetching: $e\n$st',
        );
        await fetchNotes();
      }
      return true;
    } catch (e, st) {
      debugPrint('clickUpdateNote failed: $e\n$st');
      return false;
    } finally {
      isUpdateLoading.value = false;
    }
  }

  /// Submits the open form: update when [editingNoteId] is set, otherwise add.
  Future<bool> submitNoteForm() async {
    final id = editingNoteId.value;
    if (id != null && id.isNotEmpty) {
      return clickUpdateNote(id);
    }
    return clickAddNote();
  }

  Future<bool> deleteNote(String noteId) async {
    try {
      isDeleteLoading.value = true;
      final deleted = await NoteServiceImpl().deleteNote(noteId);
      if (!deleted) {
        return false;
      }
      await fetchNotes();
      isDeleteLoading.value = false;
      return true;
    } catch (e, st) {
      debugPrint('deleteNote failed: $e\n$st');
      return false;
    } finally {
      isDeleteLoading.value = false;
    }
  }
}
