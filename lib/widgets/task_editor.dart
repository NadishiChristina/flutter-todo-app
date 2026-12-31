import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/priority.dart';
import '../models/task.dart';
import '../theme/app_styles.dart';

/// Bottom sheet used for both adding and editing a task.
class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, this.task, this.initialDate});

  final Task? task; // null means "new task"
  final DateTime? initialDate; // default due date for a new task

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late final TextEditingController _controller;
  late Priority _priority;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    // Work on copies, so closing the sheet changes nothing.
    _controller = TextEditingController(text: widget.task?.title ?? '');
    _priority = widget.task?.priority ?? Priority.medium;
    _dueDate = widget.task?.dueDate ?? widget.initialDate;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _dueDate ?? today;

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      // An overdue date must still be inside the allowed range.
      firstDate: current.isBefore(today) ? current : today,
      lastDate: DateTime(today.year + 5, 12, 31),
    );

    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    // Close the sheet and hand the task back to whoever opened it.
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        isDone: widget.task?.isDone ?? false,
        priority: _priority,
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom, // keyboard
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.task == null ? 'New task' : 'Edit task',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.l),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _save(), // keyboard "done" also saves
            decoration: const InputDecoration(
              labelText: 'What needs doing?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (final priority in Priority.values)
                ChoiceChip(
                  label: Text(priority.label),
                  selected: _priority == priority,
                  onSelected: (_) => setState(() => _priority = priority),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event),
                label: Text(
                  _dueDate == null
                      ? 'Add due date'
                      : DateFormat('MMM d, yyyy').format(_dueDate!),
                ),
              ),
              if (_dueDate != null)
                IconButton(
                  tooltip: 'Remove date',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _dueDate = null),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
