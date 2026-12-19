import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        windows: WindowsInitializationSettings(
          appName: 'todoapp',
          appUserModelId: 'com.example.todoapp',
          guid: '7c1f4b52-9d3e-4a86-b0c7-2e5f8a916d34',
          groupName: 'tasks',
        ),
      ),
    );
  }

  static Future<void> schedule(Task task) async {
    await cancel(task.id);

    final time = task.dateTime;
    if (time == null || task.isCompleted || time.isBefore(DateTime.now())) {
      return;
    }

    await plugin.zonedSchedule(
      id: task.id,
      title: task.title,
      body: task.description,
      scheduledDate: tz.TZDateTime.from(time, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('tasks', 'تذكير المهام'),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int id) => plugin.cancel(id: id);
}
