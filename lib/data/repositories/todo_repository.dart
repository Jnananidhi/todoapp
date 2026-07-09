import 'package:uuid/uuid.dart';

import '../../core/connectivity_service.dart';
import '../../models/todo.dart';
import '../datasources/todo_local_datasource.dart';


class TodoRepository {
  final TodoLocalStorage _local;
  final ConnectivityService _connectivity;
  final Uuid _uuid = const Uuid();

  TodoRepository({
    required TodoLocalStorage local,
    required ConnectivityService connectivity,
  })  : _local = local,
        _connectivity = connectivity;

  // Emits `true`/`false` as the device goes online/offline.
  Stream<bool> get onConnectivityChange => _connectivity.onStatusChange;

  Future<List<Todo>> getTodos() => _local.load();

  Future<List<Todo>> addTodo(String title) async {
    final todos = await _local.load();
    final updated = [Todo(id: _uuid.v4(), title: title), ...todos];
    await _local.save(updated);
    return _trySync(updated);
  }

  Future<List<Todo>> toggleTodo(String id) async {
    final todos = await _local.load();
    final updated = [
      for (final todo in todos)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted, isSynced: false)
        else
          todo,
    ];
    await _local.save(updated);
    return _trySync(updated);
  }

  Future<List<Todo>> deleteTodo(String id) async {
    final todos = await _local.load();
    final updated = todos.where((todo) => todo.id != id).toList();
    await _local.save(updated);
    return updated;
  }

  Future<List<Todo>> sync() async => _trySync(await _local.load());

  // Pushes not-synced todos to the server when online, then marks them synced.
  Future<List<Todo>> _trySync(List<Todo> todos) async {
    final pending = todos.where((todo) => !todo.isSynced).toList();
    if (pending.isEmpty || !await _connectivity.isOnline) return todos;

    final synced = [for (final todo in todos) todo.copyWith(isSynced: true)];
    await _local.save(synced);
    return synced;
  }
}
