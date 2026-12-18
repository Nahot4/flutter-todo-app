import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/domain/todo.dart';

class TodoListNotifier extends Notifier<List<Todo>> {
  @override
  List<Todo> build() {
    return [];
  }

  // Add a new task
  void addTodo({
    required String title,
    String description = '',
    DateTime? dueDateTime,
    TodoPriority priority = TodoPriority.medium,
  }) {
    final newTodo = Todo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      dueDateTime: dueDateTime,
      priority: priority,
    );

    state = [newTodo, ...state];
  }

  // Mark task as complete or incomplete
  void toggleTodo(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ];
  }

  // Edit an existing task
  void updateTodo(
    String id, {
    required String title,
    required String description,
    DateTime? dueDateTime,
    required TodoPriority priority,
    bool clearDueDateTime = false,
  }) {
    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(
            title: title,
            description: description,
            dueDateTime: dueDateTime,
            priority: priority,
            clearDueDateTime: clearDueDateTime,
          )
        else
          todo,
    ];
  }

  // Delete a task
  void deleteTodo(String id) {
    state = state.where((todo) => todo.id != id).toList();
  }

  // Restore a deleted task
  void restoreTodo(Todo todo) {
    state = [todo, ...state];
  }
}

final todoProvider = NotifierProvider<TodoListNotifier, List<Todo>>(
  TodoListNotifier.new,
);
