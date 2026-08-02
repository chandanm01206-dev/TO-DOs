import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';

/// Main provider for task state management
final taskProvider =
    StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier();
});

/// Derived provider: tasks for a specific date
final tasksByDateProvider =
    Provider.family<List<Task>, DateTime>((ref, date) {
  final tasks = ref.watch(taskProvider);
  return tasks.where((t) {
    return t.date.year == date.year &&
        t.date.month == date.month &&
        t.date.day == date.day;
  }).toList()
    ..sort((a, b) {
      final aMinutes = a.time.hour * 60 + a.time.minute;
      final bMinutes = b.time.hour * 60 + b.time.minute;
      return aMinutes.compareTo(bMinutes);
    });
});

class TaskNotifier extends StateNotifier<List<Task>> {
  TaskNotifier() : super([]);

  void addTask(Task task) {
    state = [...state, task];
  }

  void updateTask(Task updatedTask) {
    state = [
      for (final task in state)
        if (task.id == updatedTask.id) updatedTask else task,
    ];
  }

  void deleteTask(String taskId) {
    state = state.where((t) => t.id != taskId).toList();
  }

  void toggleCompletion(String taskId) {
    state = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(completed: !task.completed)
        else
          task,
    ];
  }
}