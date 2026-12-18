import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:todo_app/domain/todo.dart';
import 'package:todo_app/features/todos/providers/todo_provider.dart';

class DetailsScreen extends ConsumerWidget {
  final String todoId;

  const DetailsScreen({super.key, required this.todoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoProvider);

    final todo = todos.where((task) => task.id == todoId).firstOrNull;

    if (todo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: const Center(child: Text('Task not found')),
      );
    }

    Color priorityColor;

    switch (todo.priority) {
      case TodoPriority.high:
        priorityColor = Colors.red;
        break;
      case TodoPriority.medium:
        priorityColor = Colors.orange;
        break;
      case TodoPriority.low:
        priorityColor = Colors.green;
        break;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task title
            Text(
              todo.title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            // Description
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              todo.description.isEmpty
                  ? 'No description provided.'
                  : todo.description,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 28),

            // Priority
            Card(
              child: ListTile(
                leading: Icon(Icons.flag, color: priorityColor),
                title: const Text('Priority'),
                subtitle: Text(
                  todo.priority.name.toUpperCase(),
                  style: TextStyle(
                    color: priorityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Due date and time
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('Deadline'),
                subtitle: Text(
                  todo.dueDateTime == null
                      ? 'No deadline set'
                      : '${todo.dueDateTime!.day}/'
                            '${todo.dueDateTime!.month}/'
                            '${todo.dueDateTime!.year} at '
                            '${TimeOfDay.fromDateTime(todo.dueDateTime!).format(context)}',
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Completion status
            Card(
              child: SwitchListTile(
                title: const Text('Completed'),
                subtitle: Text(
                  todo.isCompleted
                      ? 'This task is completed'
                      : 'This task is not completed',
                ),
                value: todo.isCompleted,
                onChanged: (_) {
                  ref.read(todoProvider.notifier).toggleTodo(todo.id);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
