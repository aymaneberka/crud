import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/devops_task.dart';
import '../board/tasks_cubit.dart';

class TaskDetailsPage extends StatelessWidget {
  final String taskId;

  const TaskDetailsPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasksCubit, TasksState>(
      listener: (context, state) {
        if (state.status == TasksStatus.error && state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        final task = state.tasks.firstWhere(
          (t) => t.localId == taskId,
          orElse: () => DevOpsTask(
            localId: '',
            title: '',
            type: '',
            status: '',
            priority: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isSynced: false,
          ),
        );
        if (task.localId.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Détail tâche')),
            body: const Center(child: Text('Tâche introuvable')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Détail tâche'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () =>
                    context.push('/task/edit/${task.localId}', extra: task),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, task),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: task.localId,
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(task.type)),
                    Chip(label: Text('Priorité: ${task.priority}')),
                    Chip(label: Text('Statut: ${task.status}')),
                    if (!task.isSynced) const Chip(label: Text('Hors-ligne')),
                  ],
                ),
                const SizedBox(height: 16),
                if (task.description != null && task.description!.isNotEmpty)
                  Text(
                    task.description!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                const SizedBox(height: 16),
                Text('Créée le: ${_formatDate(task.createdAt)}'),
                Text('Mise à jour: ${_formatDate(task.updatedAt)}'),
                if (task.dueDate != null)
                  Text('Échéance: ${_formatDate(task.dueDate!)}'),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, DevOpsTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la tâche ?'),
        content: const Text(
          'Cette action supprimera la tâche localement et côté serveur si possible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<TasksCubit>().deleteTask(task);
      if (context.mounted) context.go('/board');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
