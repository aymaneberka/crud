import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/devops_task.dart';
import '../../domain/repositories/tasks_repository.dart';

enum TasksStatus { initial, loading, success, error }

class TasksState extends Equatable {
  final TasksStatus status;
  final List<DevOpsTask> tasks;
  final String? error;
  final String? filterType;
  final String? filterPriority;
  final bool syncing;

  const TasksState({
    required this.status,
    required this.tasks,
    this.error,
    this.filterType,
    this.filterPriority,
    this.syncing = false,
  });

  factory TasksState.initial() =>
      const TasksState(status: TasksStatus.initial, tasks: []);

  TasksState copyWith({
    TasksStatus? status,
    List<DevOpsTask>? tasks,
    String? error,
    String? filterType,
    String? filterPriority,
    bool? syncing,
  }) {
    return TasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      error: error,
      filterType: filterType ?? this.filterType,
      filterPriority: filterPriority ?? this.filterPriority,
      syncing: syncing ?? this.syncing,
    );
  }

  List<DevOpsTask> get filteredTasks {
    return tasks.where((task) {
      final typeMatch = filterType == null || task.type == filterType;
      final priorityMatch =
          filterPriority == null || task.priority == filterPriority;
      return typeMatch && priorityMatch;
    }).toList();
  }

  @override
  List<Object?> get props => [
    status,
    tasks,
    error,
    filterType,
    filterPriority,
    syncing,
  ];
}

class TasksCubit extends Cubit<TasksState> {
  final TasksRepository repository;

  TasksCubit(this.repository) : super(TasksState.initial());

  Future<void> loadTasks() async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      final tasks = repository.loadLocal();
      emit(state.copyWith(status: TasksStatus.success, tasks: tasks));
      await repository.syncTasks();
      emit(state.copyWith(tasks: repository.loadLocal()));
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, error: e.toString()));
    }
  }

  Future<void> createTask({
    required String title,
    String? description,
    required String type,
    required String priority,
    required String status,
    DateTime? dueDate,
  }) async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      final task = DevOpsTask(
        localId: const Uuid().v4(),
        title: title,
        description: description,
        type: type,
        status: status,
        priority: priority,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        dueDate: dueDate,
        isSynced: false,
      );
      await repository.createTask(task);
      emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: repository.loadLocal(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, error: e.toString()));
    }
  }

  Future<void> updateTask(DevOpsTask task) async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      await repository.updateTask(task);
      emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: repository.loadLocal(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, error: e.toString()));
    }
  }

  Future<void> deleteTask(DevOpsTask task) async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      await repository.deleteTask(task);
      emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: repository.loadLocal(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, error: e.toString()));
    }
  }

  Future<void> changeStatus(DevOpsTask task, String status) async {
    try {
      await repository.changeStatus(task, status);
      emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: repository.loadLocal(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TasksStatus.error, error: e.toString()));
    }
  }

  Future<void> syncTasks() async {
    emit(state.copyWith(syncing: true));
    try {
      await repository.syncTasks();
      emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: repository.loadLocal(),
          syncing: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TasksStatus.error,
          error: e.toString(),
          syncing: false,
        ),
      );
    }
  }

  void setFilter({String? type, String? priority}) {
    emit(
      state.copyWith(
        filterType: type,
        filterPriority: priority,
        status: TasksStatus.success,
      ),
    );
  }
}
