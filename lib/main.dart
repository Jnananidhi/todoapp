import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/connectivity_service.dart';
import 'data/datasources/todo_local_datasource.dart';
import 'data/repositories/todo_repository.dart';
import 'view/todo_page.dart';
import 'viewmodel/todo_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final repository = TodoRepository(
    local: TodoLocalStorage(prefs),
    connectivity: ConnectivityService(),
  );

  runApp(TodoApp(repository: repository));
}

class TodoApp extends StatelessWidget {
  final TodoRepository repository;

  const TodoApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (_) => TodoBloc(repository)..add(const TodoStarted()),
        child: const TodoPage(),
      ),
    );
  }
}
