import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/database_helper.dart';

class NotesProvider with ChangeNotifier {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isFiltered = false;
  String _searchQuery = '';

  List<Note> get notes => _isFiltered ? _filteredNotes : _notes;
  String get searchQuery => _searchQuery;

  // Load all notes from the database
  Future<void> loadNotes() async {
    _notes = await DatabaseHelper.instance.readAllNotes();
    notifyListeners();
  }

  // Add a new note
  Future<void> addNote(Note note) async {
    final id = await DatabaseHelper.instance.createNote(note);
    final newNote = note.copyWith(id: id);
    _notes.insert(0, newNote); // Add to the beginning of the list
    notifyListeners();
  }

  // Get a note by id
  Future<Note> getNoteById(int id) async {
    return await DatabaseHelper.instance.readNote(id);
  }

  // Update an existing note
  Future<void> updateNote(Note note) async {
    await DatabaseHelper.instance.updateNote(note);
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
    }
    notifyListeners();
  }

  // Delete a note
  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    _notes.removeWhere((note) => note.id == id);
    if (_isFiltered) {
      _filteredNotes.removeWhere((note) => note.id == id);
    }
    notifyListeners();
  }

  // Search notes by title or content
  Future<void> searchNotes(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _isFiltered = false;
    } else {
      _isFiltered = true;
      _filteredNotes = await DatabaseHelper.instance.searchNotes(query);
    }
    notifyListeners();
  }

  // Filter notes by date
  Future<void> filterByDate({
    required bool byCreationDate,
    required bool ascending,
  }) async {
    _isFiltered = true;
    _filteredNotes = await DatabaseHelper.instance.filterNotesByDate(
      byCreationDate: byCreationDate,
      ascending: ascending,
    );
    notifyListeners();
  }

  // Filter notes alphabetically
  Future<void> filterAlphabetically({required bool ascending}) async {
    _isFiltered = true;
    _filteredNotes = await DatabaseHelper.instance.filterNotesAlphabetically(
      ascending: ascending,
    );
    notifyListeners();
  }

  // Filter notes by tag
  Future<void> filterByTag(String tag) async {
    if (tag.isEmpty) {
      _isFiltered = false;
    } else {
      _isFiltered = true;
      _filteredNotes = await DatabaseHelper.instance.filterNotesByTag(tag);
    }
    notifyListeners();
  }

  // Filter notes by category
  Future<void> filterByCategory(String category) async {
    if (category.isEmpty) {
      _isFiltered = false;
    } else {
      _isFiltered = true;
      _filteredNotes = await DatabaseHelper.instance.filterNotesByCategory(
        category,
      );
    }
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _isFiltered = false;
    _searchQuery = '';
    notifyListeners();
  }
}
