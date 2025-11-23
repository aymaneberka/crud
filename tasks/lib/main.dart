import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_router.dart';
import 'data/api/api_client.dart';
import 'data/api/auth_api_service.dart';
import 'data/api/task_api_service.dart';
import 'data/local/hive_adapters.dart';
import 'data/local/notifications_service.dart';
import 'data/local/prefs_service.dart';
import 'data/models/devops_task.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/tasks_repository.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/board/tasks_cubit.dart';
import 'presentation/settings/settings_cubit.dart';
import 'presentation/stats/stats_cubit.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(DevOpsTaskAdapter());
  final tasksBox = await Hive.openBox<DevOpsTask>(tasksBoxName);

  final prefsInstance = await SharedPreferences.getInstance();
  final prefsService = PrefsService(prefsInstance);

  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  final notificationsService = NotificationsService(notificationsPlugin);
  await notificationsService.init();

  final apiClient = ApiClient(
    baseUrl: 'https://mock.devops.api',
    tokenProvider: () async => prefsService.getToken(),
  );

  final authRepository = AuthRepository(
    api: AuthApiService(apiClient),
    prefs: prefsService,
  );
  final tasksRepository = TasksRepository(
    api: TaskApiService(apiClient),
    prefs: prefsService,
    notifications: notificationsService,
    box: tasksBox,
  );

  final authCubit = AuthCubit(authRepository)..loadUserFromPrefs();
  final settingsCubit = SettingsCubit(prefsService)..loadSettings();
  final tasksCubit = TasksCubit(tasksRepository)..loadTasks();
  final statsCubit = StatsCubit();

  final router = AppRouter(
    authCubit: authCubit,
    tasksCubit: tasksCubit,
    settingsCubit: settingsCubit,
    statsCubit: statsCubit,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: tasksRepository),
        RepositoryProvider.value(value: prefsService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: settingsCubit),
          BlocProvider.value(value: tasksCubit),
          BlocProvider.value(value: statsCubit),
        ],
        child: DevOpsApp(router: router),
      ),
    ),
  );
}

class DevOpsApp extends StatelessWidget {
  final AppRouter router;

  const DevOpsApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return MaterialApp.router(
          title: 'DevOps Tasks Manager',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsState.themeMode,
          routerConfig: router.router,
        );
      },
    );
  }
}
