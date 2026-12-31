import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_filter.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import '../utils/greeting.dart';
import '../widgets/empty_state.dart';
import '../widgets/name_dialog.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_editor.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_tile.dart';
import '../widgets/week_calendar_strip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  String _query = '';
  String? _userName; // null = we don't know the name yet
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData(); // runs once, when the screen is first created
  }

  // ── Storage ──

  Future<void> _loadData() async {
    var loaded = <Task>[];
    String? name;
    try {
      name = await _storage.loadName();
      loaded = await _storage.loadTasks();
    } catch (error) {
      debugPrint('Could not load data: $error');
    }

    if (!mounted) return; // the screen may have closed while we waited
    setState(() {
      _tasks = loaded;
      _userName = name;
      _isLoading = false;
    });

    if (name == null) _askName();
  }

  /// Every change goes through here: update the screen, then save.
  void _update(VoidCallback change) {
    setState(change);
    _storage.saveTasks(_tasks);
  }

  // ── Derived data (calculated, never stored) ──

  int get _doneCount => _tasks.where((t) => t.isDone).length;

  String get _greetingText {
    return greetingForHour(DateTime.now().hour);
  }

  DateTime? _selectedDate = DateUtils.dateOnly(DateTime.now());

  /// Normalized calendar days that have at least one task due.
  Set<DateTime> get _datesWithTasks => _tasks
      .where((t) => t.dueDate != null)
      .map((t) => DateUtils.dateOnly(t.dueDate!))
      .toSet();

  List<Task> get _visibleTasks {
    final result = _tasks.where((task) {
      final matchesDate =
          _selectedDate == null ||
          DateUtils.isSameDay(task.dueDate, _selectedDate);
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.isDone,
        TaskFilter.done => task.isDone,
      };
      final matchesSearch = task.title.toLowerCase().contains(
        _query.toLowerCase(),
      );
      return matchesDate && matchesFilter && matchesSearch;
    }).toList();

    result.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return b.priority.index.compareTo(a.priority.index);
    });
    return result;
  }
  // ── Actions ──

  Future<void> _askName() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initialName: _userName),
    );

    if (name == null || !mounted) return; // skipped or closed
    setState(() => _userName = name);
    await _storage.saveName(name); // saved for next time
  }

  /// Pass a task to edit it, or nothing to create a new one.
  Future<void> _openEditor([Task? task]) async {
    final result = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      builder: (_) => TaskEditor(task: task, initialDate: _selectedDate),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _askName,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _greetingText,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${_userName ?? 'there'}!',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                        letterSpacing: -0.8,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.waving_hand_rounded,
                    color: AppColors.wave,
                    size: 22,
                  ),
                ],
              ),
            ],
          ),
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
                  const SizedBox(height: AppSpacing.m),
                  ProgressCard(
                    doneCount: _doneCount,
                    totalCount: _tasks.length,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  WeekCalendarStrip(
                    selectedDate: _selectedDate,
                    datesWithTasks: _datesWithTasks,
                    onDateSelected: (day) {
                      setState(() {
                        // Tap the selected day again to clear the filter and show all tasks.
                        _selectedDate = DateUtils.isSameDay(_selectedDate, day)
                            ? null
                            : day;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.m),
                  TextField(
                    decoration: AppDecorations.searchField('Search tasks'),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  TaskFilterBar(
                    selected: _filter,
                    onChanged: (filter) => setState(() => _filter = filter),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Expanded(
                    child: visible.isEmpty
                        ? EmptyState(
                            message: _tasks.isEmpty
                                ? 'No tasks yet. Add one!'
                                : _selectedDate != null
                                ? 'No tasks for this day'
                                : 'Nothing on your list yet!',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.listBottom,
                            ),
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              final task = visible[index];
                              return TaskTile(
                                key: ValueKey(task.id),
                                task: task,
                                onTap: () => _openEditor(task),
                                onToggle: (done) =>
                                    _update(() => task.isDone = done),
                                onDelete: () => _deleteTask(task),
                              );
                            },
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
}
