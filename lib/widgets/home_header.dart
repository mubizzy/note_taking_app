import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class HomeHeader extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onFilterPressed;

  const HomeHeader({
    super.key,
    required this.selectedDate,
    required this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat('yyyy MMMM').format(selectedDate),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              // Theme toggle button
              IconButton(
                icon: Icon(
                  Provider.of<ThemeProvider>(context).isDarkMode
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
                onPressed: () {
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme();
                },
                tooltip: 'Toggle theme',
              ),
              // Filter button
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: onFilterPressed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
