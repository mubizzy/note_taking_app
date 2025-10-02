import 'package:flutter/material.dart';

class TagSelector extends StatefulWidget {
  final List<String> availableTags;
  final Function(String) onTagSelected;
  final VoidCallback onClearTag;
  final String? selectedTag;

  const TagSelector({
    super.key,
    required this.availableTags,
    required this.onTagSelected,
    required this.onClearTag,
    this.selectedTag,
  });

  @override
  State<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<TagSelector> {
  @override
  Widget build(BuildContext context) {
    if (widget.availableTags.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter by tag:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (widget.selectedTag != null)
                TextButton(
                  onPressed: widget.onClearTag,
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.availableTags.length,
              itemBuilder: (context, index) {
                final tag = widget.availableTags[index];
                final isSelected = tag == widget.selectedTag;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(tag),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        widget.onTagSelected(tag);
                      } else {
                        widget.onClearTag();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
