import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../screens/note_editor_page.dart';
import '../screens/note_viewer_page.dart';
import '../widgets/calendar_day_selector.dart';
import '../widgets/category_selector.dart';
import '../widgets/home_header.dart';
import '../widgets/search_bar.dart';
import '../widgets/notes_grid.dart';
import '../widgets/filter_dialog.dart';
import '../widgets/tag_selector.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Set<String> _allTags = {};
  String? _selectedTag;
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  final List<DateTime> _weekDays = [];

  @override
  void initState() {
    super.initState();
    // Load notes when the page is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotesProvider>(context, listen: false).loadNotes();
    });
    _generateWeekDays();
  }

  void _generateWeekDays() {
    // Get the current date
    final now = DateTime.now();

    // Find the start of the week (Tuesday in the example)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 2));
    if (startOfWeek.day > now.day) {
      // If we went to previous month, adjust
      final startOfWeek = now.subtract(Duration(days: now.weekday + 5));
    }

    // Generate 7 days starting from Tuesday
    _weekDays.clear();
    for (int i = 0; i < 7; i++) {
      _weekDays.add(startOfWeek.add(Duration(days: i)));
    }
  }

  // Extract all unique tags from notes
  void _extractTags(List<Note> notes) {
    final tags = <String>{};
    for (final note in notes) {
      tags.addAll(note.tags);
    }
    _allTags = tags;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<NotesProvider>(
          builder: (context, notesProvider, child) {
            final notes = notesProvider.notes;
            _extractTags(notes);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with month/year and buttons
                HomeHeader(
                  selectedDate: _selectedDate,
                  onFilterPressed: () => _showFilterDialog(context),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: NoteSearchBar(
                    initialQuery: notesProvider.searchQuery,
                    onSearch: (query) {
                      notesProvider.searchNotes(query);
                    },
                    onClear: () {
                      notesProvider.clearFilters();
                    },
                  ),
                ),

                // Calendar day selector
                CalendarDaySelector(
                  weekDays: _weekDays,
                  selectedDate: _selectedDate,
                  onDateSelected: (date) {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                ),

                // Category chips
                CategorySelector(
                  selectedCategory: _selectedCategory,
                  onCategorySelected: (category) {
                    setState(() {
                      _selectedCategory = category;
                      _selectedTag = null; // Clear tag selection when category is selected
                    });

                    // Filter notes by category
                    final notesProvider = Provider.of<NotesProvider>(
                      context,
                      listen: false,
                    );

                    if (category == null || category.isEmpty) {
                      notesProvider.clearFilters();
                    } else {
                      notesProvider.filterByCategory(category);
                    }
                  },
                ),
                
                // Tag selector
                TagSelector(
                  availableTags: _allTags.toList(),
                  selectedTag: _selectedTag,
                  onTagSelected: (tag) {
                    setState(() {
                      _selectedTag = tag;
                      _selectedCategory = null; // Clear category selection when tag is selected
                    });
                    
                    // Filter notes by tag
                    final notesProvider = Provider.of<NotesProvider>(
                      context,
                      listen: false,
                    );
                    notesProvider.filterByTag(tag);
                  },
                  onClearTag: () {
                    setState(() {
                      _selectedTag = null;
                    });
                    
                    // Clear tag filter
                    final notesProvider = Provider.of<NotesProvider>(
                      context,
                      listen: false,
                    );
                    notesProvider.clearFilters();
                  },
                ),

                // Notes grid
                Expanded(
                  child: NotesGrid(
                    notes: notes,
                    onNoteTap: (note) => _openNoteViewer(context, note),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createNewNote(context),
        tooltip: 'Add Note',
        backgroundColor: Colors.black,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => FilterDialog(
        onApplyFilter: (sortOption) {
          final notesProvider = Provider.of<NotesProvider>(
            context,
            listen: false,
          );

          switch (sortOption) {
            case SortOption.creationDateNewest:
              notesProvider.filterByDate(
                byCreationDate: true,
                ascending: false,
              );
              break;
            case SortOption.creationDateOldest:
              notesProvider.filterByDate(byCreationDate: true, ascending: true);
              break;
            case SortOption.modificationDateNewest:
              notesProvider.filterByDate(
                byCreationDate: false,
                ascending: false,
              );
              break;
            case SortOption.modificationDateOldest:
              notesProvider.filterByDate(
                byCreationDate: false,
                ascending: true,
              );
              break;
            case SortOption.alphabeticalAZ:
              notesProvider.filterAlphabetically(ascending: true);
              break;
            case SortOption.alphabeticalZA:
              notesProvider.filterAlphabetically(ascending: false);
              break;
          }
        },
      ),
    );
  }

  void _createNewNote(BuildContext context) async {
    final now = DateTime.now();
    final newNote = Note(
      title: '',
      content: '',
      createdAt: now,
      modifiedAt: now,
      category: _selectedCategory ?? '',
    );

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorPage(note: newNote, isNewNote: true),
      ),
    );

    if (result == true) {
      // Refresh the list if a note was added

      Provider.of<NotesProvider>(context, listen: false).loadNotes();
    }
  }



  void _openNoteViewer(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteViewerPage(noteId: note.id!)),
    ).then((_) {
      // Refresh the list when returning from the viewer
      Provider.of<NotesProvider>(context, listen: false).loadNotes();
    });
  }
}
