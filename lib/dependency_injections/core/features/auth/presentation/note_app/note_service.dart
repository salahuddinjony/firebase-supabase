import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class NoteService {
  Future<List<Notes>> fetchNotes();
  Future<bool> addNote(Notes note);
  Future<bool> deleteNote(String noteId);
  Future<bool> updateNote(String noteId, Notes note);
}

class NoteServiceImpl implements NoteService {
  @override
  Future<List<Notes>> fetchNotes() async {
    try {
      final user = await getCurrentUser();
      debugPrint('NoteServiceImpl.fetchNotes: user: $user');
      final uid = user?.uid;
      if (uid != null) {
        final snapshot = await FirebaseFirestore.instance
            .collection('notes')
            .doc(uid)
            .collection('notes')
            .get();
        debugPrint('NoteServiceImpl.fetchNotes: snapshot: $snapshot');
        debugPrint('NoteServiceImpl.fetchNotes: snapshot.docs: ${snapshot.docs}');
        return snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = doc.id;
          return Notes.fromMap(data);
        }).toList();
      }
      return [];
    } catch (e, st) {
      debugPrint('NoteServiceImpl.fetchNotes failed: $e\n$st');
      rethrow;
    }
  }

  @override
  Future<bool> addNote(Notes note) async {
    try {
      final user = await getCurrentUser();
      final uid = user?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('notes')
            .doc(uid)
            .collection('notes')
            .add(note.toMap());
        debugPrint('note added successfully: ${note.toMap()}');
        return true;
      }
      debugPrint('NoteServiceImpl.addNote: no signed-in user (uid is null)');
      return false;
    } catch (e, st) {
      debugPrint('NoteServiceImpl.addNote failed: $e\n$st');
      return false;
    }
  }
  @override
  Future<bool> updateNote(String noteId, Notes note) async {
    try {
      final user = await getCurrentUser();
      final uid = user?.uid;
      if (uid != null) {
        debugPrint('NoteServiceImpl.updateNote: note: ${note.toMap()}');
        debugPrint('NoteServiceImpl.updateNote: noteId: $noteId');
        debugPrint('NoteServiceImpl.updateNote: uid: $uid');
        await FirebaseFirestore.instance
            .collection('notes')
            .doc(uid)
            .collection('notes')
            .doc(noteId)
            .update(note.toMap());
        debugPrint('note updated successfully: ${note.toMap()}');
        return true;
      }
      debugPrint('NoteServiceImpl.updateNote: no signed-in user (uid is null)');
      return false;
    } catch (e, st) {
      debugPrint('NoteServiceImpl.updateNote failed: $e\n$st');
      return false;
    }
  }
  @override
  Future<bool> deleteNote(String noteId) async {
    try {
      final user = await getCurrentUser();
      final uid = user?.uid;
      if (uid == null || noteId.isEmpty) {
        return false;
      }
      await FirebaseFirestore.instance
          .collection('notes')
          .doc(uid)
          .collection('notes')
          .doc(noteId)
          .delete();
      return true;
    } catch (e, st) {
      debugPrint('NoteServiceImpl.deleteNote failed: $e\n$st');
      return false;
    }
  }
}

Future<User?> getCurrentUser() async {
  return FirebaseAuth.instance.currentUser;
}
