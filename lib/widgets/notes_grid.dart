import 'package:flutter/material.dart';
import '../models/note.dart';

class NotesGrid extends StatelessWidget {
  final List<Note> notes;
  final Function(Note) onNoteTap;

  const NotesGrid({super.key, required this.notes, required this.onNoteTap});

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        // Assign a color based on index for demo purposes
        final colors = [
          Colors.lightBlue.shade100,
          Colors.pink.shade100,
          Colors.yellow.shade100,
          Colors.green.shade100,
        ];
        final color = colors[index % colors.length];

        return _buildNoteCard(note, color);
      },
    );
  }

  Widget _buildNoteCard(Note note, Color backgroundColor) {
    return InkWell(
      onTap: () => onNoteTap(note),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.title.isEmpty ? 'Untitled' : note.title,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 16,
                color: Colors.black,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                note.content,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (note.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: note.tags.map((tag) {
                  return Chip(
                    label: Text(
                      tag, 
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black87, // Darker but not fully black for better visibility
                      ),
                    ),
                    backgroundColor: Colors.white, // Lighter background for better contrast
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_alt_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create a new note',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
