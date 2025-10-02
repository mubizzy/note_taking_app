import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add new columns for version 2
      await db.execute('ALTER TABLE notes ADD COLUMN category TEXT DEFAULT ""');
      await db.execute(
        'ALTER TABLE notes ADD COLUMN isPinned INTEGER DEFAULT 0',
      );
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        modifiedAt TEXT NOT NULL,
        tags TEXT,
        category TEXT,
        isPinned INTEGER DEFAULT 0
      )
    ''');
  }

  // Create a new note
  Future<int> createNote(Note note) async {
    final db = await instance.database;
    return await db.insert('notes', note.toMap());
  }

  // Read a single note by id
  Future<Note> readNote(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'notes',
      columns: [
        'id',
        'title',
        'content',
        'createdAt',
        'modifiedAt',
        'tags',
        'category',
        'isPinned',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  // Read all notes
  Future<List<Note>> readAllNotes() async {
    final db = await instance.database;
    final result = await db.query('notes', orderBy: 'modifiedAt DESC');
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Update a note
  Future<int> updateNote(Note note) async {
    final db = await instance.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // Delete a note
  Future<int> deleteNote(int id) async {
    final db = await instance.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // Search notes by title or content
  Future<List<Note>> searchNotes(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'modifiedAt DESC',
    );
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Filter notes by date (created or modified)
  Future<List<Note>> filterNotesByDate({
    required bool byCreationDate,
    required bool ascending,
  }) async {
    final db = await instance.database;
    final orderBy = byCreationDate
        ? 'createdAt ${ascending ? 'ASC' : 'DESC'}'
        : 'modifiedAt ${ascending ? 'ASC' : 'DESC'}';
    final result = await db.query('notes', orderBy: orderBy);
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Filter notes alphabetically
  Future<List<Note>> filterNotesAlphabetically({
    required bool ascending,
  }) async {
    final db = await instance.database;
    final orderBy = 'title ${ascending ? 'ASC' : 'DESC'}';
    final result = await db.query('notes', orderBy: orderBy);
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Filter notes by tag
  Future<List<Note>> filterNotesByTag(String tag) async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'tags LIKE ?',
      whereArgs: ['%$tag%'],
      orderBy: 'modifiedAt DESC',
    );
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Filter notes by category
  Future<List<Note>> filterNotesByCategory(String category) async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'category LIKE ?',
      whereArgs: ['%$category%'],
      orderBy: 'modifiedAt DESC',
    );
    return result.map((json) => Note.fromMap(json)).toList();
  }

  // Close the database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}