import 'package:hive_flutter/hive_flutter.dart';

import '../models/devops_task.dart';

const String tasksBoxName = 'tasks';

class DevOpsTaskAdapter extends TypeAdapter<DevOpsTask> {
  @override
  final int typeId = 0;

  @override
  DevOpsTask read(BinaryReader reader) {
    return DevOpsTask(
      id: reader.read(),
      localId: reader.read(),
      title: reader.read(),
      description: reader.read(),
      type: reader.read(),
      status: reader.read(),
      priority: reader.read(),
      createdAt: reader.read(),
      updatedAt: reader.read(),
      dueDate: reader.read(),
      isSynced: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, DevOpsTask obj) {
    writer
      ..write(obj.id)
      ..write(obj.localId)
      ..write(obj.title)
      ..write(obj.description)
      ..write(obj.type)
      ..write(obj.status)
      ..write(obj.priority)
      ..write(obj.createdAt)
      ..write(obj.updatedAt)
      ..write(obj.dueDate)
      ..write(obj.isSynced);
  }
}
