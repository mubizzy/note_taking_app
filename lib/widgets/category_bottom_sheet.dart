import 'package:flutter/material.dart';

class CategoryBottomSheet extends StatelessWidget {
  final String? selectedCategory;
  final Function(String?) onCategorySelected;

  const CategoryBottomSheet({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'Select Category',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(),
          _buildCategoryTile('All', null, context),
          _buildCategoryTile('Important', 'important', context),
          _buildCategoryTile('Lecture notes', 'lecture', context),
          _buildCategoryTile('To do lists', 'todo', context),
          _buildCategoryTile('Shopping', 'shopping', context),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String label, String? category, BuildContext context) {
    final isSelected = selectedCategory == category;

    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      leading: Radio<String?>(
        value: category,
        groupValue: selectedCategory,
        onChanged: (value) {
          onCategorySelected(value);
          Navigator.pop(context);
        },
      ),
      onTap: () {
        onCategorySelected(category);
        Navigator.pop(context);
      },
    );
  }
}