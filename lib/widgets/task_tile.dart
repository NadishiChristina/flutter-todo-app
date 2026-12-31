import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';

/// One row in the list. It only DISPLAYS a task and reports what the user
/// did (tap, tick, swipe) through callbacks. The screen decides what to do.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(task.id), // tells Flutter exactly which row this is
      direction: DismissDirection.endToStart, // swipe right-to-left
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: AppSpacing.tileMargin,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        alignment: Alignment.centerRight,
        decoration: AppDecorations.swipeDelete,
        child: const Icon(Icons.delete, color: AppColors.onDelete),
      ),
      child: Card(
        margin: AppSpacing.tileMargin,
        color: task.isDone
            ? Color.alphaBlend(
                AppColors.taskDoneTint,
                theme.colorScheme.surface,
              )
            : null,
        child: ListTile(
          onTap: onTap,
          title: Text(
            task.title,
            style: TextStyle(
              color: task.isDone ? theme.colorScheme.outline : null,
            ),
          ),
          subtitle: task.dueDate == null
              ? null
              : Text(
                  '${task.isOverdue ? 'Overdue' : 'Due'} '
                  '${DateFormat('MMM d').format(task.dueDate!)}',
                  style: TextStyle(
                    color: task.isOverdue ? theme.colorScheme.error : null,
                  ),
                ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Chip(
                label: Text(task.priority.label),
                backgroundColor: task.priority.color,
                labelStyle: const TextStyle(color: Colors.white),
                side: BorderSide(color: task.priority.color),
                visualDensity: VisualDensity.compact,
              ),
              Checkbox(
                shape: const CircleBorder(),
                value: task.isDone,
                onChanged: (value) => onToggle(value ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
