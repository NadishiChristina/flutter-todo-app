import 'package:flutter/material.dart';

import '../theme/app_styles.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 40, color: theme.colorScheme.outline),
          const SizedBox(height: AppSpacing.m),
          Text(message, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
