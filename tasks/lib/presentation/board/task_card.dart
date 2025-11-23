import 'package:flutter/material.dart';

import '../../data/models/devops_task.dart';

class TaskCard extends StatelessWidget {
  final DevOpsTask task;
  final VoidCallback? onTap;
  final ValueChanged<String>? onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
  });

  Color _priorityColor(String priority, BuildContext context) {
    switch (priority) {
      case 'high':
        return Colors.redAccent;
      case 'medium':
        return Colors.amber;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: task.localId,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: onStatusChanged == null
                          ? null
                          : () => _showStatusMenu(context),
                    ),
                  ],
                ),
                if (task.description?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Text(
                      task.description!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      label: Text(task.type),
                      avatar: const Icon(Icons.build_circle_outlined, size: 18),
                    ),
                    Chip(
                      label: Text('Priority: ${task.priority}'),
                      labelStyle: TextStyle(
                        color:
                            _priorityColor(
                                  task.priority,
                                  context,
                                ).computeLuminance() >
                                0.5
                            ? Colors.black
                            : Colors.white,
                      ),
                      backgroundColor: _priorityColor(
                        task.priority,
                        context,
                      ).withAlpha(38),
                    ),
                    Chip(
                      label: Text(task.isSynced ? 'Sync OK' : 'Hors-ligne'),
                      avatar: Icon(
                        task.isSynced ? Icons.cloud_done : Icons.cloud_off,
                        size: 18,
                      ),
                    ),
                    if (task.dueDate != null)
                      Chip(
                        label: Text('Échéance: ${_formatDate(task.dueDate!)}'),
                        avatar: const Icon(Icons.timer_outlined, size: 18),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusMenu(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: DevOpsTask.statuses
              .map(
                (status) => ListTile(
                  title: Text(status.toUpperCase()),
                  onTap: () => Navigator.of(context).pop(status),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (selected != null && onStatusChanged != null) {
      onStatusChanged!(selected);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
