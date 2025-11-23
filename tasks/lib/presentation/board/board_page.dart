import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/devops_task.dart';
import 'task_card.dart';
import 'tasks_cubit.dart';

class BoardPage extends StatefulWidget {
  const BoardPage({super.key});

  @override
  State<BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<BoardPage> {
  @override
  void initState() {
    super.initState();
    context.read<TasksCubit>().loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Board'),
        actions: [
          IconButton(
            tooltip: 'Filtrer',
            onPressed: _openFilters,
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            tooltip: 'Synchroniser',
            onPressed: () => context.read<TasksCubit>().syncTasks(),
            icon: const Icon(Icons.cloud_sync),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tache'),
        onPressed: () => context.push('/task/new'),
      ),
      body: BlocConsumer<TasksCubit, TasksState>(
        listener: (context, state) {
          if (state.status == TasksStatus.error && state.error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error!)));
          }
        },
        builder: (context, state) {
          if (state.status == TasksStatus.loading && state.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final tasks = state.filteredTasks;
          return Column(
            children: [
              if (state.syncing) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<TasksCubit>().syncTasks(),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 720;
                      if (!isWide) {
                        return ListView(
                          padding: const EdgeInsets.all(12),
                          children: _buildColumns(tasks, axis: Axis.vertical),
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _buildColumns(tasks),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildColumns(
    List<DevOpsTask> tasks, {
    Axis axis = Axis.horizontal,
  }) {
    List<Widget> buildColumn(String status, String title, Color color) {
      final columnTasks = tasks.where((t) => t.status == status).toList();
      final header = Row(
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Chip(label: Text('${columnTasks.length}')),
        ],
      );

      final content = columnTasks.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Aucune tache'),
            )
          : Column(
              children: columnTasks
                  .map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TaskCard(
                        task: task,
                        onTap: () => context.push('/task/${task.localId}'),
                        onStatusChanged: (newStatus) => context
                            .read<TasksCubit>()
                            .changeStatus(task, newStatus),
                      ),
                    ),
                  )
                  .toList(),
            );

      if (axis == Axis.horizontal) {
        return [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [header, const SizedBox(height: 8), content],
                  ),
                ),
              ),
            ),
          ),
        ];
      }

      return [
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [header, const SizedBox(height: 8), content],
            ),
          ),
        ),
      ];
    }

    return [
      ...buildColumn('todo', 'TODO', Colors.orange),
      ...buildColumn('in_progress', 'IN PROGRESS', Colors.blue),
      ...buildColumn('done', 'DONE', Colors.green),
    ];
  }

  void _openFilters() async {
    final type = await showModalBottomSheet<String?>(
      context: context,
      builder: (context) => const _FilterSheet(
        title: 'Filtrer par type',
        values: [null, ...DevOpsTask.taskTypes],
        labels: ['Tous', ...DevOpsTask.taskTypes],
      ),
    );
    if (!mounted) return;
    final priority = await showModalBottomSheet<String?>(
      context: context,
      builder: (context) => const _FilterSheet(
        title: 'Filtrer par priorite',
        values: [null, ...DevOpsTask.priorities],
        labels: ['Toutes', ...DevOpsTask.priorities],
      ),
    );
    if (!mounted) return;
    context.read<TasksCubit>().setFilter(type: type, priority: priority);
  }
}

class _FilterSheet extends StatelessWidget {
  final String title;
  final List<String?> values;
  final List<String> labels;

  const _FilterSheet({
    required this.title,
    required this.values,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ...List.generate(values.length, (index) {
            final value = values[index];
            final label = labels[index];
            return ListTile(
              title: Text(label),
              onTap: () => Navigator.of(context).pop(value),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
