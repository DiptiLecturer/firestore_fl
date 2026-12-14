import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../repositories/note_repository.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository _repository;

  NoteProvider({NoteRepository? repository})
      : _repository = repository ?? NoteRepository();

  String? _uid;
  List<NoteModel> _notes = [];
  List<NoteModel> get notes => List.unmodifiable(_notes);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StreamSubscription<List<NoteModel>>? _noteSubscription;

  /// Automatically syncs stream when AuthProvider's user changes
  void updateUser(String? newUid) {
    if (_uid == newUid) return;
    _uid = newUid;

    _noteSubscription?.cancel();
    _noteSubscription = null;
    _notes = [];
    _errorMessage = null;

    if (newUid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _listenNotes(newUid);
  }

  void _listenNotes(String uid) {
    _isLoading = true;
    notifyListeners();

    _noteSubscription = _repository.watchNotes(uid).listen(
          (fetchedNotes) {
        _notes = fetchedNotes;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Failed to load notes.';
        notifyListeners();
        debugPrint('Firestore stream error: $error');
      },
    );
  }

  Future<void> addNote(String title, String description) async {
    final uid = _requireUid();
    await _repository.addNote(
      uid: uid,
      title: title,
      description: description,
    );
  }

  Future<void> updateNote(String id, String title, String description) async {
    final uid = _requireUid();
    await _repository.updateNote(
      uid: uid,
      noteId: id,
      title: title,
      description: description,
    );
  }

  Future<void> deleteNote(String id) async {
    final uid = _requireUid();
    await _repository.deleteNote(uid: uid, noteId: id);
  }

  String _requireUid() {
    final uid = _uid;
    if (uid == null) throw StateError('User is not authenticated.');
    return uid;
  }

  @override
  void dispose() {
    _noteSubscription?.cancel();
    super.dispose();
  }
}