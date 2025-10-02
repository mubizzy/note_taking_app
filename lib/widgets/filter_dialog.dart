import 'package:flutter/material.dart';

enum SortOption {
  creationDateNewest,
  creationDateOldest,
  modificationDateNewest,
  modificationDateOldest,
  alphabeticalAZ,
  alphabeticalZA,
}

class FilterDialog extends StatefulWidget {
  final Function(SortOption) onApplyFilter;

  const FilterDialog({super.key, required this.onApplyFilter});

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  SortOption _selectedOption = SortOption.modificationDateNewest;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sort Notes'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRadioTile(
              title: 'Creation Date (Newest First)',
              value: SortOption.creationDateNewest,
            ),
            _buildRadioTile(
              title: 'Creation Date (Oldest First)',
              value: SortOption.creationDateOldest,
            ),
            _buildRadioTile(
              title: 'Modification Date (Newest First)',
              value: SortOption.modificationDateNewest,
            ),
            _buildRadioTile(
              title: 'Modification Date (Oldest First)',
              value: SortOption.modificationDateOldest,
            ),
            _buildRadioTile(
              title: 'Alphabetical (A-Z)',
              value: SortOption.alphabeticalAZ,
            ),
            _buildRadioTile(
              title: 'Alphabetical (Z-A)',
              value: SortOption.alphabeticalZA,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onApplyFilter(_selectedOption);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildRadioTile({required String title, required SortOption value}) {
    return RadioListTile<SortOption>(
      title: Text(title),
      value: value,
      // ignore: deprecated_member_use
      groupValue: _selectedOption,
      // ignore: deprecated_member_use
      onChanged: (SortOption? newValue) {
        if (newValue != null) {
          setState(() {
            _selectedOption = newValue;
          });
        }
      },
    );
  }
}
