import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../viewmodel/todo_bloc.dart';
import 'widgets/add_todo_sheet.dart';
import 'widgets/todo_tile.dart';


class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Dos'),
        actions: const [_ConnectivityAction()],
      ),
      body: Column(
        children: const [
          _SearchField(),
          Expanded(child: _TodoList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final title = await AddTodoSheet.show(context);
          if (title != null && context.mounted) {
            context.read<TodoBloc>().add(TodoAdded(title));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ConnectivityAction extends StatelessWidget {
  const _ConnectivityAction();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        return Row(
          children: [
            Icon(
              state.isOnline ? Icons.wifi : Icons.wifi_off,
              color: state.isOnline ? Colors.white : Colors.orangeAccent,
            ),
            if (state.isSyncing)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              )
            else
              IconButton(
                icon: const Icon(Icons.sync),
                tooltip: 'Sync now',
                onPressed: () =>
                    context.read<TodoBloc>().add(const TodoSyncRequested()),
              ),
          ],
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        onChanged: (value) =>
            context.read<TodoBloc>().add(TodoSearchChanged(value)),
        decoration: const InputDecoration(
          hintText: 'Search todos...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _TodoList extends StatelessWidget {
  const _TodoList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        if (state.status == TodoStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == TodoStatus.error) {
          return Center(
            child: Text(state.errorMessage ?? 'Something went wrong'),
          );
        }

        final todos = state.visibleTodos;

        if (todos.isEmpty) {
          final message = state.searchQuery.isEmpty
              ? 'No todos yet. Tap + to add one.'
              : 'No todos match your search.';
          return Center(child: Text(message));
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: ListView.separated(
            itemCount: todos.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final todo = todos[index];
              return TodoTile(
                todo: todo,
                onToggle: () =>
                    context.read<TodoBloc>().add(TodoToggled(todo.id)),
                onDelete: () =>
                    context.read<TodoBloc>().add(TodoDeleted(todo.id)),
              );
            },
          ),
        );
      },
    );
  }
}
