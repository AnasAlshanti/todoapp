import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_repository.dart';
import '../services/notification_service.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});
  final Task? task;
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      titleController.text = task.title;
      descriptionController.text = task.description;
      reminderTime = task.dateTime;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  DateTime? reminderTime;

  Future<void> pickReminder() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    setState(() {
      reminderTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> saveTask() async {
    final title = titleController.text.trim();
    if (title.isEmpty) return;
    if (reminderTime != null &&
        reminderTime != widget.task?.dateTime &&
        reminderTime!.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اختر وقتاً في المستقبل')));
      return;
    }

    final repository = TaskRepository();
    final task = Task(
      id: widget.task?.id ?? repository.nextId(),
      title: title,
      description: descriptionController.text.trim(),
      dateTime: reminderTime,
      isCompleted: widget.task?.isCompleted ?? false,
    );
    await repository.save(task);
    await NotificationService.schedule(task);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'مهمة جديدة' : 'تعديل المهمة'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'عنوان المهمة'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(labelText: 'الوصف (اختياري)'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: pickReminder,
            icon: const Icon(Icons.event),
            label: Text(
              reminderTime == null ? 'اختر وقت التنبيه' : '$reminderTime',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: saveTask, child: const Text('حفظ')),
        ],
      ),
    );
  }
}
