import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:todo_app/features/todos/providers/todo_provider.dart';
import 'package:todo_app/domain/todo.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showTodoDialog(BuildContext context, WidgetRef ref, {Todo? todo}) {
    final titleController = TextEditingController(text: todo?.title ?? '');

    final descriptionController = TextEditingController(
      text: todo?.description ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(todo == null ? 'Add New Task' : 'Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;

                if (todo == null) {
                  ref
                      .read(todoProvider.notifier)
                      .addTodo(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim(),
                      );
                } else {
                  ref
                      .read(todoProvider.notifier)
                      .updateTodo(
                        todo.id,
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim(),
                      );
                }

                Navigator.pop(dialogContext);
              },
              child: Text(todo == null ? 'Add Task' : 'Save Changes'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: todos.isEmpty
          ? const Center(
              child: Text(
                'No tasks yet!\nAdd your first task.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final Todo todo = todos[index];

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (_) {
                        ref.read(todoProvider.notifier).toggleTodo(todo.id);
                      },
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: todo.description.isNotEmpty
                        ? Text(todo.description)
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            _showTodoDialog(context, ref, todo: todo);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            ref.read(todoProvider.notifier).deleteTodo(todo.id);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('"${todo.title}" deleted'),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  onPressed: () {
                                    ref
                                        .read(todoProvider.notifier)
                                        .restoreTodo(todo);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      context.push('/details/${todo.id}');
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
