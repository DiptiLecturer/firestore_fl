import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/note_model.dart';

typedef FirestoreMap = Map<String, dynamic>;

class NoteRepository {
  final FirebaseFirestore _firestore;

  NoteRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<FirestoreMap> _notesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('notes');
  }

  Stream<List<NoteModel>> watchNotes(String uid) {
    return _notesCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => NoteModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> addNote({
    required String uid,
    required String title,
    required String description,
  }) async {
    await _notesCollection(uid).add({
      'title': title,
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateNote({
    required String uid,
    required String noteId,
    required String title,
    required String description,
  }) async {
    await _notesCollection(uid).doc(noteId).update({
      'title': title,
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote({
    required String uid,
    required String noteId,
  }) async {
    await _notesCollection(uid).doc(noteId).delete();
  }
}
