part of 'todo_bloc.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class TodoStarted extends TodoEvent {
  const TodoStarted();
}

class TodoAdded extends TodoEvent {
  final String title;
  const TodoAdded(this.title);

  @override
  List<Object?> get props => [title];
}

class TodoToggled extends TodoEvent {
  final String id;
  const TodoToggled(this.id);

  @override
  List<Object?> get props => [id];
}

class TodoDeleted extends TodoEvent {
  final String id;
  const TodoDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class TodoSearchChanged extends TodoEvent {
  final String query;
  const TodoSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class TodoSyncRequested extends TodoEvent {
  const TodoSyncRequested();
}

class TodoConnectivityChanged extends TodoEvent {
  final bool isOnline;
  const TodoConnectivityChanged(this.isOnline);

  @override
  List<Object?> get props => [isOnline];
}
