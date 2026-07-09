import 'package:equatable/equatable.dart';


class Todo extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final bool isSynced;

  const Todo({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.isSynced = false,
  });

  Todo copyWith({
    String? title,
    bool? isCompleted,
    bool? isSynced,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'isSynced': isSynced,
    };
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isSynced: json['isSynced'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, title, isCompleted, isSynced];
}
