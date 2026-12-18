enum TodoPriority { low, medium, high }

class Todo {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  // New features
  final DateTime? dueDateTime;
  final TodoPriority priority;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.dueDateTime,
    this.priority = TodoPriority.medium,
  });

  Todo copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDateTime,
    TodoPriority? priority,
    bool clearDueDateTime = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDateTime: clearDueDateTime ? null : dueDateTime ?? this.dueDateTime,
      priority: priority ?? this.priority,
    );
  }
}
