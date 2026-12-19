import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class TaskRepository {
  static const String boxName = 'tasks';

  Box<Task> get box => Hive.box<Task>(boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskAdapter());
    await Hive.openBox<Task>(boxName);
  }

  List<Task> getAll() => box.values.toList();

  int nextId() => box.isEmpty ? 1 : (box.keys.last as int) + 1;

  Future<void> save(Task task) => box.put(task.id, task);

  Future<void> delete(int id) => box.delete(id);
}
