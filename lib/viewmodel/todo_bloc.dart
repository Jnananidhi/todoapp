import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/todo_repository.dart';
import '../models/todo.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository _repository;
  StreamSubscription<bool>? _connectivitySub;

  TodoBloc(this._repository) : super(const TodoState()) {
    on<TodoStarted>(_onStarted);
    on<TodoAdded>(_onAdded);
    on<TodoToggled>(_onToggled);
    on<TodoDeleted>(_onDeleted);
    on<TodoSearchChanged>(_onSearchChanged);
    on<TodoSyncRequested>(_onSyncRequested);
    on<TodoConnectivityChanged>(_onConnectivityChanged);

    // Listen for online/offline changes and feed them back as an event.
    _connectivitySub = _repository.onConnectivityChange.listen(
      (isOnline) => add(TodoConnectivityChanged(isOnline)),
    );
  }

  Future<void> _onStarted(TodoStarted event, Emitter<TodoState> emit) async {
    emit(state.copyWith(status: TodoStatus.loading));
    try {
      final todos = await _repository.getTodos();
      emit(state.copyWith(status: TodoStatus.ready, allTodos: todos));
      // Attempt an initial sync in case there is pending offline work.
      add(const TodoSyncRequested());
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.error,
        errorMessage: 'Could not load todos.',
      ));
    }
  }

  Future<void> _onAdded(TodoAdded event, Emitter<TodoState> emit) async {
    final title = event.title.trim();
    if (title.isEmpty) return;

    final todos = await _repository.addTodo(title);
    emit(state.copyWith(allTodos: todos));
  }

  Future<void> _onToggled(TodoToggled event, Emitter<TodoState> emit) async {
    final todos = await _repository.toggleTodo(event.id);
    emit(state.copyWith(allTodos: todos));
  }

  Future<void> _onDeleted(TodoDeleted event, Emitter<TodoState> emit) async {
    final todos = await _repository.deleteTodo(event.id);
    emit(state.copyWith(allTodos: todos));
  }

  void _onSearchChanged(TodoSearchChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onSyncRequested(
    TodoSyncRequested event,
    Emitter<TodoState> emit,
  ) async {
    if (state.isSyncing) return;

    emit(state.copyWith(isSyncing: true));
    try {
      final todos = await _repository.sync();
      emit(state.copyWith(allTodos: todos, isSyncing: false));
    } catch (e) {
      emit(state.copyWith(isSyncing: false));
    }
  }

  Future<void> _onConnectivityChanged(
    TodoConnectivityChanged event,
    Emitter<TodoState> emit,
  ) async {
    emit(state.copyWith(isOnline: event.isOnline));
    // Just came back online? Sync the pending changes.
    if (event.isOnline) {
      add(const TodoSyncRequested());
    }
  }

  @override
  Future<void> close() {
    _connectivitySub?.cancel();
    return super.close();
  }
}
