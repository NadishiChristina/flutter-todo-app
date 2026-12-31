import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// The only place that knows HOW things are saved.
/// Screens just say "save these tasks" and don't care about keys or JSON.
/// (If you later switch to a database, only this file changes.)
class StorageService {
  static const _tasksKey = 'tasks';
  static const _nameKey = 'userName';

  final _prefs = SharedPreferencesAsync();

  Future<List<Task>> loadTasks() async {
    final saved = await _prefs.getString(_tasksKey);
    if (saved == null) return [];

    return (jsonDecode(saved) as List)
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final text = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_tasksKey, text);
  }

  Future<String?> loadName() => _prefs.getString(_nameKey);

  Future<void> saveName(String name) => _prefs.setString(_nameKey, name);
}
