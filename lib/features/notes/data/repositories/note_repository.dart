import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/note_model.dart';

class NoteRepository {
  NoteRepository({FirebaseFirestore? firestore, Uuid? uuid})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _uuid = uuid ?? const Uuid();

  final FirebaseFirestore _firestore;
  final Uuid _uuid;


  static const String _collection = 'notes';

  // get note
  Stream<List<NoteModel>> getNotes() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NoteModel.fromDocument(doc))
              .toList(growable: false),
        );
  }

  // add note
  Future<String> addNote({
    required String title,
    required String description,
  }) async {
    final id = _uuid.v4();
    final model = NoteModel(
      id: id,
      title: title,
      description: description,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _firestore.collection(_collection).doc(id).set(model.toMap());
    return id;
  }

  // update note
  Future<void> updateNote({
    required String id,
    required String title,
    required String description,
  }) async {
    await _firestore.collection(_collection).doc(id).update({
      'title': title,
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // delete note
  Future<void> deleteNote(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
