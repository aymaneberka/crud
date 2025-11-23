import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/devops_task.dart';
import '../board/tasks_cubit.dart';
import 'stats_cubit.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: BlocListener<TasksCubit, TasksState>(
        listener: (context, state) {
          if (state.status == TasksStatus.success) {
            context.read<StatsCubit>().computeStats(state.tasks);
          }
        },
        child: BlocBuilder<StatsCubit, StatsState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasksState = context.watch<TasksCubit>().state;
            if (state.statusCounts.isEmpty && tasksState.tasks.isNotEmpty) {
              SchedulerBinding.instance.addPostFrameCallback((_) {
                context.read<StatsCubit>().computeStats(tasksState.tasks);
              });
            }
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    'Nombre de tâches par statut',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _ChartCard(
                    child: _BarChart(
                      data: state.statusCounts,
                      order: DevOpsTask.statuses,
                      colors: [Colors.orange, Colors.blue, Colors.green],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Nombre de tâches par type',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _ChartCard(
                    child: _BarChart(
                      data: state.typeCounts,
                      order: DevOpsTask.taskTypes,
                      colors: Colors.primaries
                          .take(DevOpsTask.taskTypes.length)
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Widget child;

  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(height: 240, child: child),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final Map<String, int> data;
  final List<String> order;
  final List<Color> colors;

  const _BarChart({
    required this.data,
    required this.order,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => Theme.of(context).colorScheme.surface,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= order.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    order[index],
                    style: const TextStyle(fontSize: 11),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(order.length, (index) {
          final key = order[index];
          final count = data[key] ?? 0;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: count.toDouble(),
                color: colors[index % colors.length],
                width: 18,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }),
      ),
    );
  }
}
