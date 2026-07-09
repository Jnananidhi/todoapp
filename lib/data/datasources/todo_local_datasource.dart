import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/todo.dart';

class TodoLocalStorage {
  static const String _key = 'todos';

  final SharedPreferences _prefs;

  TodoLocalStorage(this._prefs);

  Future<List<Todo>> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List;
    return list.map((item) => Todo.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> save(List<Todo> todos) async {
    final json = jsonEncode(todos.map((todo) => todo.toJson()).toList());
    await _prefs.setString(_key, json);
  }
}
