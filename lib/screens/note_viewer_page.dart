import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../utils/pdf_export.dart';
import '../utils/toast_helper.dart';
import 'note_editor_page.dart';

class NoteViewerPage extends StatefulWidget {
  final int noteId;

  const NoteViewerPage({super.key, required this.noteId});

  @override
  State<NoteViewerPage> createState() => _NoteViewerPageState();
}

class _NoteViewerPageState extends State<NoteViewerPage> {
  late Future<Note> _noteFuture;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  void _loadNote() {
    _noteFuture = Provider.of<NotesProvider>(
      context,
      listen: false,
    ).getNoteById(widget.noteId);
  }

  void _editNote(Note note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorPage(note: note)),
    );

    if (result == true) {
      // Reload the note if it was updated
      setState(() {
        _loadNote();
      });
    }
  }

  void _deleteNote(Note note) async {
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

    if (confirmed) {
      await Provider.of<NotesProvider>(
        context,
        listen: false,
      ).deleteNote(note.id!);
      ToastHelper.showSuccessToast('Note deleted successfully');
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  void _shareNote(Note note) {
    Share.share('${note.title}\n\n${note.content}', subject: note.title);
    ToastHelper.showSuccessToast('Note shared successfully');
  }

  void _exportToPdf(Note note) async {
    try {
      final file = await PdfExportUtil.exportNoteToPdf(note);
      
      ToastHelper.showSuccessToast('Note exported to PDF successfully');
      
      // Share the PDF file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: note.title,
        text: 'Sharing note as PDF',
      );
    } catch (e) {
      ToastHelper.showErrorToast('Failed to export note');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Note Details',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.black
                : Colors.white,
          ),
        ),

        actions: [
          // Share button
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _noteFuture.then(_shareNote),
            tooltip: 'Share note',
          ),
          // Export to PDF button
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _noteFuture.then(_exportToPdf),
            tooltip: 'Export as PDF',
          ),
          // Edit button
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _noteFuture.then(_editNote),
            tooltip: 'Edit note',
          ),
          // Delete button
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _noteFuture.then(_deleteNote),
            tooltip: 'Delete note',
          ),
        ],
      ),
      body: FutureBuilder<Note>(
        future: _noteFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading note: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Note not found'));
          }

          final note = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  note.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Dates
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Created: ${DateFormat('MMM dd, yyyy - HH:mm').format(note.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.update, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Modified: ${DateFormat('MMM dd, yyyy - HH:mm').format(note.modifiedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),

                // Tags
                if (note.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: note.tags
                        .map(
                          (tag) => Chip(
                            label: Text(tag),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                          ),
                        )
                        .toList(),
                  ),
                ],

                // Content
                const SizedBox(height: 24),
                Text(
                  note.content,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
