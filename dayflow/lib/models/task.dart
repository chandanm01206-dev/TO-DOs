import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum TaskCategory { meeting, clientProject, personal, deadline }

class Task {
  final String id;
  String title;
  TaskCategory category;
  DateTime date;
  TimeOfDay time;
  int duration; // in minutes
  String description;
  List<String> attendees;
  bool completed;
  bool reminderSet;

  Task({
    String? id,
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.duration,
    this.description = '',
    this.attendees = const [],
    this.completed = false,
    this.reminderSet = false,
  }) : id = id ?? const Uuid().v4();

  Task copyWith({
    String? title,
    TaskCategory? category,
    DateTime? date,
    TimeOfDay? time,
    int? duration,
    String? description,
    List<String>? attendees,
    bool? completed,
    bool? reminderSet,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      description: description ?? this.description,
      attendees: attendees ?? this.attendees,
      completed: completed ?? this.completed,
      reminderSet: reminderSet ?? this.reminderSet,
    );
  }

  /// Human-readable category label
  String get categoryLabel {
    switch (category) {
      case TaskCategory.meeting:
        return 'Meeting';
      case TaskCategory.clientProject:
        return 'Client Project';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.deadline:
        return 'Deadline';
    }
  }

  /// Category color for UI chips
  Color get categoryColor {
    switch (category) {
      case TaskCategory.meeting:
        return const Color(0xFFE8E6FB);
      case TaskCategory.clientProject:
        return const Color(0xFFD4F1F4);
      case TaskCategory.personal:
        return const Color(0xFFFFF3E0);
      case TaskCategory.deadline:
        return const Color(0xFFFFE0E0);
    }
  }

  /// Category icon
  IconData get categoryIcon {
    switch (category) {
      case TaskCategory.meeting:
        return Icons.groups_outlined;
      case TaskCategory.clientProject:
        return Icons.business_center_outlined;
      case TaskCategory.personal:
        return Icons.person_outline;
      case TaskCategory.deadline:
        return Icons.flag_outlined;
    }
  }
}