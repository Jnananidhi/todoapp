part of 'todo_bloc.dart';

enum TodoStatus { loading, ready, error }

class TodoState extends Equatable {
  final TodoStatus status;
  final List<Todo> allTodos;
  final String searchQuery;
  final bool isOnline;
  final bool isSyncing;
  final String? errorMessage;

  const TodoState({
    this.status = TodoStatus.loading,
    this.allTodos = const [],
    this.searchQuery = '',
    this.isOnline = true,
    this.isSyncing = false,
    this.errorMessage,
  });

  List<Todo> get visibleTodos {
    if (searchQuery.trim().isEmpty) return allTodos;
    final query = searchQuery.toLowerCase();
    return allTodos
        .where((todo) => todo.title.toLowerCase().contains(query))
        .toList();
  }

  int get pendingSyncCount => allTodos.where((todo) => !todo.isSynced).length;

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? allTodos,
    String? searchQuery,
    bool? isOnline,
    bool? isSyncing,
    String? errorMessage,
  }) {
    return TodoState(
      status: status ?? this.status,
      allTodos: allTodos ?? this.allTodos,
      searchQuery: searchQuery ?? this.searchQuery,
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allTodos,
        searchQuery,
        isOnline,
        isSyncing,
        errorMessage,
      ];
}
