import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_colors.dart';
import 'theme/app_styles.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

// ───────────────────────── MODEL ─────────────────────────

enum Priority {
  low('Low', AppColors.priorityLow),
  medium('Medium', AppColors.priorityMedium),
  high('High', AppColors.priorityHigh);

  const Priority(this.label, this.color);

  final String label;
  final Color color;
}

enum TaskFilter { all, pending, done }

// Everything about one task to create objects
class Task {
  final String id;
  String title;
  bool isDone;
  Priority priority;
  DateTime? dueDate; // "?" means it can be null (no due date)

  Task({
    required this.id,
    required this.title,
    this.isDone = false,
    this.priority = Priority.medium,
    this.dueDate,
  });

  bool get isOverdue =>
      !isDone &&
      dueDate != null &&
      dueDate!.isBefore(DateUtils.dateOnly(DateTime.now()));

  // Object -> Map, so it can be turned into JSON text and saved.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
    'priority': priority.name,
    'dueDate': dueDate?.toIso8601String(),
  };

  // Map -> Object, used when loading.
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    isDone: json['isDone'] as bool,
    priority: Priority.values.byName(json['priority'] as String),
    dueDate: json['dueDate'] == null
        ? null
        : DateTime.parse(json['dueDate'] as String),
  );
}

// ───────────────────────── APP ─────────────────────────

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: HomePage(onToggleTheme: _toggleTheme),
    );
  }
}

// ───────────────────────── HOME SCREEN ─────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _storageKey = 'tasks';
  final _prefs = SharedPreferencesAsync();

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  String _query = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks(); // runs once, when the screen is first created
  }

  // ── Storage ──
  Future<void> _loadTasks() async {
    var loaded = <Task>[];
    try {
      final saved = await _prefs.getString(_storageKey);
      if (saved != null) {
        loaded = (jsonDecode(saved) as List)
            .map((item) => Task.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (error) {
      debugPrint('Could not load tasks: $error');
    }

    if (!mounted) return; // the screen may have closed while we waited
    setState(() {
      _tasks = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveTasks() async {
    final text = jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_storageKey, text);
  }

  // Every change goes through here: update the screen, then save.
  void _update(VoidCallback change) {
    setState(change);
    _saveTasks();
  }

  // ── Derived data (calculated, never stored) ──
  int get _doneCount => _tasks.where((t) => t.isDone).length;

  double get _progress => _tasks.isEmpty ? 0 : _doneCount / _tasks.length;

  List<Task> get _visibleTasks {
    final result = _tasks.where((task) {
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.isDone,
        TaskFilter.done => task.isDone,
      };
      final matchesSearch = task.title.toLowerCase().contains(
        _query.toLowerCase(),
      );
      return matchesFilter && matchesSearch;
    }).toList();

    // Unfinished first, then highest priority first.
    result.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return b.priority.index.compareTo(a.priority.index);
    });
    return result;
  }

  // Appbar Greeting
  static const _userName = 'Sarah';

  String get _greeting {
    final hour = DateTime.now().hour; // 0 to 23

    return switch (hour) {
      >= 5 && < 12 => 'Good morning',
      >= 12 && < 17 => 'Good afternoon',
      >= 17 && < 21 => 'Good evening',
      _ => 'Good night', // 9pm to 4:59am
    };
  }

  // ── Actions ──
  /// Pass a task to edit it, or nothing to create a new one.
  Future<void> _openEditor([Task? task]) async {
    final result = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      builder: (_) => TaskEditor(task: task),
    );

    if (result == null || !mounted) return; // user closed the sheet

    _update(() {
      final index = _tasks.indexWhere((t) => t.id == result.id);
      if (index == -1) {
        _tasks.add(result);
      } else {
        _tasks[index] = result;
      }
    });
  }

  // delete task action
  void _deleteTask(Task task) {
    final index = _tasks.indexOf(task);
    _update(() => _tasks.removeAt(index));

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${task.title}"'),
        showCloseIcon: true,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            if (!mounted) return;
            _update(() => _tasks.insert(index.clamp(0, _tasks.length), task));
          },
        ),
      ),
    );
  }

  // ── UI ──
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        // title: const Text('My todo app 🙂'),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                '$_greeting $_userName!',
                overflow:
                    TextOverflow.ellipsis, // "..." if the name is very long
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            const Icon(Icons.waving_hand, color: AppColors.wave, size: 22),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: AppSpacing.screen,
              child: Column(
                children: [
                  _buildProgressCard(),

                  const SizedBox(height: AppSpacing.m),

                  TextField(
                    decoration: AppDecorations.searchField('Search tasks'),
                    onChanged: (value) => setState(() => _query = value),
                  ),

                  const SizedBox(height: AppSpacing.m),

                  SegmentedButton<TaskFilter>(
                    segments: const [
                      ButtonSegment(
                        value: TaskFilter.all, 
                        label: Text('All')
                      ),
                      ButtonSegment(
                        value: TaskFilter.pending,
                        label: Text('Pending'),
                      ),
                      ButtonSegment(
                        value: TaskFilter.done,
                        label: Text('Done'),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (selection) =>
                        setState(() => _filter = selection.first),
                  ),

                  const SizedBox(height: AppSpacing.m),

                  Expanded(
                    child: visible.isEmpty
                        ? _buildEmptyState(theme)
                        : ListView.builder(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.listBottom,
                            ),
                            itemCount: visible.length,
                            itemBuilder: (context, index) =>
                                _buildTaskTile(theme, visible[index]),
                          ),
                  ),
                ],
              ),
            ),

      floatingActionButton: _isLoading
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('New task'),
            ),
    );
  }

  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppDecorations.progressCard,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(DateTime.now()),
                  style: AppTextStyles.cardDate,
                ),

                const SizedBox(height: AppSpacing.xs),

                const Text(
                  "Let's get productive!",
                  style: AppTextStyles.cardTitle,
                ),

                const SizedBox(height: AppSpacing.s),

                Text(
                  '$_doneCount of ${_tasks.length} tasks completed',
                  style: AppTextStyles.cardSubtitle,
                ),
              ],
            ),
          ),

          // Animates smoothly from the old value to the new one.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, value, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    color: AppColors.progressRing,
                    backgroundColor: AppColors.progressTrack,
                  ),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: AppTextStyles.progressPercent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: AppSpacing.m),
          Text(
            _tasks.isEmpty ? 'No tasks yet. Add one!' : 'Nothing to show here',
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(ThemeData theme, Task task) {
    return Dismissible(
      key: ValueKey(task.id), // tells Flutter exactly which row this is
      direction: DismissDirection.endToStart, // swipe right-to-left
      onDismissed: (_) => _deleteTask(task),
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
          onTap: () => _openEditor(task),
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
                // labelStyle: AppTextStyles.priorityChip(task.priority.color),
                labelStyle: TextStyle(color: Colors.white),
                side: BorderSide(color: task.priority.color),
                visualDensity: VisualDensity.compact,
              ),

              Checkbox(
                shape: const CircleBorder(),
                value: task.isDone,
                onChanged: (value) =>
                    _update(() => task.isDone = value ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── ADD / EDIT SHEET ─────────────────────────

class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, this.task});

  final Task? task; // null means "new task"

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
    _dueDate = widget.task?.dueDate;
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
        id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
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
