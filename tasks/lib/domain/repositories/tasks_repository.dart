import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../data/api/task_api_service.dart';
import '../../data/local/notifications_service.dart';
import '../../data/local/prefs_service.dart';
import '../../data/models/devops_task.dart';

class TasksRepository {
  final TaskApiService api;
  final PrefsService prefs;
  final NotificationsService notifications;
  final Box<DevOpsTask> box;

  TasksRepository({
    required this.api,
    required this.prefs,
    required this.notifications,
    required this.box,
  });

  List<DevOpsTask> loadLocal() {
    final tasks = box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return tasks;
  }

  Future<DevOpsTask> createTask(DevOpsTask task) async {
    final enriched = task.copyWith(
      localId: task.localId.isNotEmpty ? task.localId : const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await box.put(enriched.localId, enriched);
    await notifications.scheduleForTask(enriched);
    await _maybeSync();
    return enriched;
  }

  Future<DevOpsTask> updateTask(DevOpsTask task) async {
    final updated = task.copyWith(updatedAt: DateTime.now(), isSynced: false);
    await box.put(updated.localId, updated);
    await notifications.scheduleForTask(updated);
    await _maybeSync();
    return updated;
  }

  Future<void> deleteTask(DevOpsTask task) async {
    await notifications.cancelForTask(task.localId);
    await box.delete(task.localId);
    if (task.id != null) {
      try {
        await api.deleteTask(task.id!);
      } catch (_) {
        // Best-effort delete; will be retried on next sync.
      }
    }
    await _maybeSync();
  }

  Future<DevOpsTask> changeStatus(DevOpsTask task, String status) async {
    final updated = task.copyWith(
      status: status,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await box.put(updated.localId, updated);
    await _maybeSync();
    return updated;
  }

  Future<void> syncTasks() async {
    if (!prefs.getSyncEnabled()) return;
    final unsynced = box.values.where((t) => !t.isSynced).toList();

    for (final task in unsynced) {
      try {
        if (task.id == null) {
          final remote = await api.createTask(task);
          final synced = remote.copyWith(
            localId: task.localId,
            isSynced: true,
            updatedAt: DateTime.now(),
          );
          await box.put(task.localId, synced);
        } else {
          final remote = await api.updateTask(task);
          final synced = remote.copyWith(
            localId: task.localId,
            isSynced: true,
            updatedAt: DateTime.now(),
          );
          await box.put(task.localId, synced);
        }
      } catch (_) {
        // Keep unsynced for a later attempt.
      }
    }

    try {
      final remoteTasks = await api.getTasks();
      for (final remote in remoteTasks) {
        final localId = remote.localId.isNotEmpty
            ? remote.localId
            : (remote.id?.toString() ?? const Uuid().v4());
        final merged = remote.copyWith(localId: localId, isSynced: true);
        await box.put(localId, merged);
        await notifications.scheduleForTask(merged);
      }
    } catch (_) {
      // Ignore download errors; offline-first keeps local cache.
    }
  }

  Future<void> _maybeSync() async {
    if (prefs.getSyncEnabled()) {
      await syncTasks();
    }
  }
}
