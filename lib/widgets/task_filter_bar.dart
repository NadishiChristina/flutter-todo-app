import 'package:flutter/material.dart';

import '../models/task_filter.dart';

class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TaskFilter>(
      segments: const [
        ButtonSegment(value: TaskFilter.all, label: Text('All')),
        ButtonSegment(value: TaskFilter.pending, label: Text('Pending')),
        ButtonSegment(value: TaskFilter.done, label: Text('Done')),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.grey.shade200,
        foregroundColor: Colors.black87,
        selectedBackgroundColor: Colors.grey,
        selectedForegroundColor: const Color.fromARGB(255, 39, 39, 39),
        side: const BorderSide(color: Colors.grey, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
