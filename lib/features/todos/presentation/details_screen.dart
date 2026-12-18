import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/features/todos/providers/todo_provider.dart';

class DetailsScreen extends ConsumerWidget {
  final String todoId;

  const DetailsScreen({
    super.key,
    required this.todoId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoProvider);

    final todo = todos.where((task) => task.id == todoId).firstOrNull;

    if (todo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              todo.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              todo.description.isEmpty
                  ? 'No description provided.'
                  : todo.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text(
                  'Completed',
                  style: TextStyle(fontSize: 16),
                ),
                const Spacer(),
                Switch(
                  value: todo.isCompleted,
                  onChanged: (_) {
                    ref.read(todoProvider.notifier).toggleTodo(todo.id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}