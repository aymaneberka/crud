import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/devops_task.dart';

class NotificationsService {
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  NotificationsService(this._plugin);

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> scheduleForTask(DevOpsTask task) async {
    if (task.dueDate == null) return;
    await init();
    final fireDate = task.dueDate!.subtract(const Duration(hours: 2));
    if (fireDate.isBefore(DateTime.now())) return;
    final id = _notificationId(task.localId);
    await _plugin.zonedSchedule(
      id,
      'Échéance de tâche',
      '${task.title} arrive à échéance',
      tz.TZDateTime.from(fireDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'due_dates',
          'Due dates',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelForTask(String localId) async {
    await init();
    await _plugin.cancel(_notificationId(localId));
  }

  int _notificationId(String localId) => localId.hashCode & 0x7fffffff;
}
