// lib/data/repositories/note_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/note.dart';

class NoteRepository {
  final HiveService _hiveService;
  static const String _noteBox = 'noteBox';

  NoteRepository(this._hiveService);

  Future<void> addNote(Note note) async {
    await _hiveService.add<Note>(_noteBox, note);
  }

  Future<List<Note>> getAllNotes() async {
    return await _hiveService.getAll<Note>(_noteBox);
  }

  Future<void> updateNote(dynamic key, Note note) async {
    final box = await _hiveService.openBox<Note>(_noteBox);
    await box.put(key, note);
  }

  Future<void> deleteNote(dynamic key) async {
    final box = await _hiveService.openBox<Note>(_noteBox);
    await box.delete(key);
  }
}
