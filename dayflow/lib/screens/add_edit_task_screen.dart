import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/providers/task_provider.dart';

class AddEditTaskScreen extends ConsumerStatefulWidget {
  final Task? task;
  final bool isEditing;

  const AddEditTaskScreen({
    super.key,
    this.task,
    this.isEditing = false,
  });

  @override
  ConsumerState<AddEditTaskScreen> createState() =>
      _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends ConsumerState<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late TaskCategory _category;
  late DateTime _date;
  late TimeOfDay _time;
  late int _duration;
  late String _description;
  late List<String> _attendees;
  late bool _reminderSet;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      final task = widget.task!;
      _title = task.title;
      _category = task.category;
      _date = task.date;
      _time = task.time;
      _duration = task.duration;
      _description = task.description;
      _attendees = List.from(task.attendees);
      _reminderSet = task.reminderSet;
    } else {
      _title = '';
      _category = TaskCategory.personal;
      _date = DateTime.now();
      _time = TimeOfDay.now();
      _duration = 30;
      _description = '';
      _attendees = [];
      _reminderSet = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Task' : 'New Task',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTask(context),
              tooltip: 'Delete',
              color: Colors.red,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'What needs to be done?',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 20),

              // Category
              DropdownButtonFormField<TaskCategory>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
                items: TaskCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(_categoryIcon(category), size: 18),
                        const SizedBox(width: 8),
                        Text(_categoryLabel(category)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 20),

              // Date & Time row
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        child: Text(
                          DateFormat('EEE, MMM d').format(_date),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _time,
                        );
                        if (picked != null) {
                          setState(() => _time = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          suffixIcon: Icon(Icons.access_time, size: 18),
                        ),
                        child: Text(_time.format(context)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Duration
              TextFormField(
                initialValue: _duration.toString(),
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  suffixIcon: Icon(Icons.timer_outlined, size: 18),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter duration';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
                onSaved: (value) => _duration = int.parse(value!),
              ),
              const SizedBox(height: 20),

              // Description
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(
                  labelText: 'Description / Notes',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                onSaved: (value) => _description = value ?? '',
              ),
              const SizedBox(height: 20),

              // Attendees
              if (_category == TaskCategory.meeting ||
                  _category == TaskCategory.clientProject) ...[
                const Text(
                  'Attendees / Client',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._attendees.map((attendee) => Chip(
                          label: Text(attendee),
                          deleteIcon:
                              const Icon(Icons.close, size: 16),
                          onDeleted: () {
                            setState(() {
                              _attendees.remove(attendee);
                            });
                          },
                        )),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                      onPressed: () =>
                          _showAddAttendeeDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Reminder toggle
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_outlined,
                        size: 20, color: Colors.black54),
                    const SizedBox(width: 12),
                    const Text(
                      'Reminder',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Switch.adaptive(
                      value: _reminderSet,
                      onChanged: (value) {
                        setState(() => _reminderSet = value);
                      },
                      activeColor: const Color(0xFF6C5CE7),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A1A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.isEditing ? 'Update Task' : 'Save Task',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryLabel(TaskCategory cat) {
    switch (cat) {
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

  IconData _categoryIcon(TaskCategory cat) {
    switch (cat) {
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

  void _showAddAttendeeDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Attendee'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                setState(() => _attendees.add(name));
              }
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A1A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteTask(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task'),
        content:
            const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(taskProvider.notifier)
                  .deleteTask(widget.task!.id);
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final task = Task(
        id: widget.task?.id,
        title: _title,
        category: _category,
        date: DateTime(_date.year, _date.month, _date.day),
        time: _time,
        duration: _duration,
        description: _description,
        attendees: _attendees,
        completed: widget.task?.completed ?? false,
        reminderSet: _reminderSet,
      );

      final notifier = ref.read(taskProvider.notifier);
      if (widget.isEditing) {
        notifier.updateTask(task);
      } else {
        notifier.addTask(task);
      }
      Navigator.of(context).pop();
    }
  }
}