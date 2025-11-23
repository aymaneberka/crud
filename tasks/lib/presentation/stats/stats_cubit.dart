import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/devops_task.dart';

class StatsState extends Equatable {
  final Map<String, int> statusCounts;
  final Map<String, int> typeCounts;
  final bool loading;
  final String? error;

  const StatsState({
    required this.statusCounts,
    required this.typeCounts,
    this.loading = false,
    this.error,
  });

  factory StatsState.initial() =>
      const StatsState(statusCounts: {}, typeCounts: {});

  StatsState copyWith({
    Map<String, int>? statusCounts,
    Map<String, int>? typeCounts,
    bool? loading,
    String? error,
  }) {
    return StatsState(
      statusCounts: statusCounts ?? this.statusCounts,
      typeCounts: typeCounts ?? this.typeCounts,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [statusCounts, typeCounts, loading, error];
}

class StatsCubit extends Cubit<StatsState> {
  StatsCubit() : super(StatsState.initial());

  void computeStats(List<DevOpsTask> tasks) {
    emit(state.copyWith(loading: true));
    try {
      final statusCounts = <String, int>{};
      final typeCounts = <String, int>{};
      for (final task in tasks) {
        statusCounts.update(task.status, (v) => v + 1, ifAbsent: () => 1);
        typeCounts.update(task.type, (v) => v + 1, ifAbsent: () => 1);
      }
      emit(
        state.copyWith(
          statusCounts: statusCounts,
          typeCounts: typeCounts,
          loading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}
