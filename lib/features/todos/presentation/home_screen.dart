import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:todo_app/domain/todo.dart';
import 'package:todo_app/features/todos/providers/todo_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Add or edit a task
  void _showTodoDialog(BuildContext context, WidgetRef ref, {Todo? todo}) {
    final titleController = TextEditingController(text: todo?.title ?? '');

    final descriptionController = TextEditingController(
      text: todo?.description ?? '',
    );

    DateTime? selectedDueDateTime = todo?.dueDateTime;

    TodoPriority selectedPriority = todo?.priority ?? TodoPriority.medium;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(todo == null ? 'Add New Task' : 'Edit Task'),
              content: SingleChildScrollView(
                child: Column(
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

                    const SizedBox(height: 20),

                    // Priority selector
                    DropdownButtonFormField<TodoPriority>(
                      value: selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: TodoPriority.values.map((priority) {
                        return DropdownMenuItem(
                          value: priority,
                          child: Text(priority.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedPriority = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Date picker
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        selectedDueDateTime == null
                            ? 'Choose Due Date'
                            : 'Date: ${selectedDueDateTime!.day}/${selectedDueDateTime!.month}/${selectedDueDateTime!.year}',
                      ),
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDueDateTime ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (pickedDate != null) {
                          setDialogState(() {
                            final oldTime = selectedDueDateTime;

                            selectedDueDateTime = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              oldTime?.hour ?? TimeOfDay.now().hour,
                              oldTime?.minute ?? TimeOfDay.now().minute,
                            );
                          });
                        }
                      },
                    ),

                    // Time picker
                    OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        selectedDueDateTime == null
                            ? 'Choose Due Time'
                            : 'Time: ${TimeOfDay.fromDateTime(selectedDueDateTime!).format(context)}',
                      ),
                      onPressed: () async {
                        final pickedTime = await showTimePicker(
                          context: dialogContext,
                          initialTime: selectedDueDateTime == null
                              ? TimeOfDay.now()
                              : TimeOfDay.fromDateTime(selectedDueDateTime!),
                        );

                        if (pickedTime != null) {
                          setDialogState(() {
                            final date = selectedDueDateTime ?? DateTime.now();

                            selectedDueDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      },
                    ),

                    // Remove deadline
                    if (selectedDueDateTime != null)
                      TextButton.icon(
                        onPressed: () {
                          setDialogState(() {
                            selectedDueDateTime = null;
                          });
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Remove Deadline'),
                      ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) {
                      return;
                    }

                    if (todo == null) {
                      // Add task
                      ref
                          .read(todoProvider.notifier)
                          .addTodo(
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim(),
                            dueDateTime: selectedDueDateTime,
                            priority: selectedPriority,
                          );
                    } else {
                      // Update task
                      ref
                          .read(todoProvider.notifier)
                          .updateTodo(
                            todo.id,
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim(),
                            dueDateTime: selectedDueDateTime,
                            priority: selectedPriority,
                            clearDueDateTime: selectedDueDateTime == null,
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
      },
    );
  }

  // Main screen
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

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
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

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (todo.description.isNotEmpty) Text(todo.description),

                        const SizedBox(height: 6),

                        // Priority label
                        Text(
                          'Priority: ${todo.priority.name.toUpperCase()}',
                          style: TextStyle(
                            color: priorityColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Deadline
                        if (todo.dueDateTime != null)
                          Text(
                            'Due: ${todo.dueDateTime!.day}/${todo.dueDateTime!.month}/${todo.dueDateTime!.year} '
                            'at ${TimeOfDay.fromDateTime(todo.dueDateTime!).format(context)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),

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
        onPressed: () {
          _showTodoDialog(context, ref);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
