// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../utils/toast_helper.dart';

class NoteEditorPage extends StatefulWidget {
  final Note note;
  final bool isNewNote;

  const NoteEditorPage({super.key, required this.note, this.isNewNote = false});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _tagController;
  late TextEditingController _categoryController;
  late List<String> _tags;
  bool _hasChanges = false;
  bool _isPinned = false;
  String _category = '';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _tagController = TextEditingController();
    _categoryController = TextEditingController(text: widget.note.category);
    _tags = List.from(widget.note.tags);
    _isPinned = widget.note.isPinned;
    _category = widget.note.category;

    // Ensure we have the latest note data
    if (!widget.isNewNote && widget.note.id != null) {
      _loadNoteData(widget.note.id!);
    }
  }

  // Load the latest note data from the database
  Future<void> _loadNoteData(int noteId) async {
    try {
      final notesProvider = Provider.of<NotesProvider>(context, listen: false);
      final note = await notesProvider.getNoteById(noteId);

      setState(() {
        _titleController.text = note.title;
        _contentController.text = note.content;
        _tags = List.from(note.tags);
        _categoryController.text = note.category;
        _category = note.category;
        _isPinned = note.isPinned;
      });
    } catch (e) {
      // Handle any errors
      print('Error loading note data: $e');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    if (tag.trim().isNotEmpty && !_tags.contains(tag.trim())) {
      setState(() {
        _tags.add(tag.trim());
        _hasChanges = true;
      });
    }
    _tagController.clear();
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
      _hasChanges = true;
    });
  }

  void _showTagsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Tags'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      decoration: const InputDecoration(
                        hintText: 'Add a tag',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          _addTag(value);
                        }
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      final value = _tagController.text;
                      if (value.isNotEmpty) {
                        _addTag(value);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tags
                    .map(
                      (tag) => Chip(
                        label: Text(tag),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () => _removeTag(tag),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showCategoryDialog() {
    final categoryMap = {
      'important': 'Important',
      'lecture': 'Lecture notes',
      'todo': 'To do lists',
      'shopping': 'Shopping',
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Select Category',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              ListView(
                shrinkWrap: true,
                children: [
                  ...categoryMap.entries.map(
                    (entry) => ListTile(
                      title: Text(entry.value),
                      leading: Radio<String>(
                        value: entry.key,
                        groupValue: _category,
                        onChanged: (value) {
                          setState(() {
                            _category = value!;
                            _hasChanges = true;
                          });
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _categoryController,
                        decoration: const InputDecoration(
                          hintText: 'Custom category',
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              _category = value;
                              _hasChanges = true;
                            });
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        final value = _categoryController.text;
                        if (value.isNotEmpty) {
                          setState(() {
                            _category = value;
                            _hasChanges = true;
                          });
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _shareNote() async {
    try {
      final title = _titleController.text.trim();
      final content = _contentController.text.trim();

      // Share the note content
      Share.share('$title\n\n$content');

      // Show success toast
      ToastHelper.showSuccessToast('Note shared successfully');
    } catch (e) {
      ToastHelper.showErrorToast('Failed to share note');
    }
  }

  String _getCategoryDisplayName(String categoryCode) {
    final categoryMap = {
      'important': 'Important',
      'lecture': 'Lecture notes',
      'todo': 'To do lists',
      'shopping': 'Shopping',
    };

    return categoryMap[categoryCode] ?? categoryCode;
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges &&
        _titleController.text == widget.note.title &&
        _contentController.text == widget.note.content) {
      return true;
    }

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text(
              'You have unsaved changes. Are you sure you want to discard them?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // Validate inputs
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    final notesProvider = Provider.of<NotesProvider>(context, listen: false);
    final now = DateTime.now();

    if (widget.isNewNote) {
      final newNote = Note(
        title: title,
        content: content,
        createdAt: widget.note.createdAt,
        modifiedAt: now,
        tags: _tags,
        category: _category,
        isPinned: _isPinned,
      );
      await notesProvider.addNote(newNote);
      ToastHelper.showSuccessToast('Note created successfully');
    } else {
      final updatedNote = widget.note.copyWith(
        title: title,
        content: content,
        modifiedAt: now,
        tags: _tags,
        category: _category,
        isPinned: _isPinned,
      );
      await notesProvider.updateNote(updatedNote);
      ToastHelper.showSuccessToast('Note updated successfully');
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  void _deleteNote() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Note'),
            content: const Text(
              'Are you sure you want to delete this note? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed && mounted) {
      if (widget.note.id != null) {
        await Provider.of<NotesProvider>(
          context,
          listen: false,
        ).deleteNote(widget.note.id!);
        ToastHelper.showSuccessToast('Note deleted successfully');
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isNewNote ? 'New Note' : 'Edit Note',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveNote,
              tooltip: 'Save note',
            ),
            // IconButton(
            //   icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            //   onPressed: () {
            //     setState(() {
            //       _isPinned = !_isPinned;
            //       _hasChanges = true;
            //     });
            //   },
            //   tooltip: _isPinned ? 'Unpin note' : 'Pin note',
            // ),
            IconButton(
              icon: const Icon(Icons.category),
              onPressed: _showCategoryDialog,
              tooltip: 'Set category',
            ),
            // IconButton(
            //   icon: const Icon(Icons.tag),
            //   onPressed: _showTagsDialog,
            //   tooltip: 'Manage tags',
            // ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareNote,
              tooltip: 'Share note',
            ),
            if (!widget.isNewNote)
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _deleteNote,
                tooltip: 'Delete note',
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title field with improved styling
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter note title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey[100]
                      : Colors.grey[800],
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                onChanged: (value) {
                  setState(() {
                    _hasChanges = true;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Category display with improved UI
              if (_category.isNotEmpty)
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.category_outlined),
                        const SizedBox(width: 8),
                        Text(
                          'Category: ',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Chip(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          label: Text(
                            _getCategoryDisplayName(_category),
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                            ),
                          ),
                          deleteIcon: const Icon(Icons.edit, size: 18),
                          onDeleted: _showCategoryDialog,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Tags section with improved UI
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.label_outline),
                          const SizedBox(width: 8),
                          Text(
                            'Tags',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _tagController,
                              decoration: InputDecoration(
                                hintText: 'Add a tag',
                                suffixIcon: const Icon(Icons.label_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onSubmitted: _addTag,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () => _addTag(_tagController.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_tags.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _tags
                              .map(
                                (tag) => Chip(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.secondaryContainer,
                                  label: Text(
                                    tag,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                  deleteIcon: const Icon(Icons.close, size: 18),
                                  onDeleted: () => _removeTag(tag),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Content field with improved styling
              TextField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Content',
                  hintText: 'Enter note content',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey[50]
                      : Colors.grey[900],
                ),
                maxLines: null,
                minLines: 15,
                onChanged: (value) {
                  setState(() {
                    _hasChanges = true;
                  });
                },
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _saveNote,
          tooltip: 'Save note',
          child: const Icon(Icons.save),
        ),
      ),
    );
  }
}
