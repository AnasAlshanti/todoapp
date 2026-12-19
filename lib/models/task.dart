import 'package:hive/hive.dart';

class Task {
  final int id;
  String title;
  String description;
  DateTime? dateTime;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dateTime,
    this.isCompleted = false,
  });
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeInt(obj.dateTime?.millisecondsSinceEpoch ?? -1);
    writer.writeBool(obj.isCompleted);
  }

  @override
  Task read(BinaryReader reader) {
    final id = reader.readInt();
    final title = reader.readString();
    final description = reader.readString();
    final millis = reader.readInt();
    final isCompleted = reader.readBool();

    return Task(
      id: id,
      title: title,
      description: description,
      dateTime: millis == -1
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis),
      isCompleted: isCompleted,
    );
  }
}
