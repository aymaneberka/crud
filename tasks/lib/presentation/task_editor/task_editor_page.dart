import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/devops_task.dart';
import '../board/tasks_cubit.dart';

class TaskEditorPage extends StatefulWidget {
  final String? taskId;

  const TaskEditorPage({super.key, this.taskId});

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String _type = DevOpsTask.taskTypes.first;
  String _priority = DevOpsTask.priorities[1];
  String _status = DevOpsTask.statuses.first;
  DateTime? _dueDate;

  DevOpsTask? get existingTask {
    if (widget.taskId == null) return null;
    final tasks = context.read<TasksCubit>().state.tasks;
    try {
      return tasks.firstWhere((t) => t.localId == widget.taskId);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    final task = existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _type = task?.type ?? DevOpsTask.taskTypes.first;
    _priority = task?.priority ?? DevOpsTask.priorities[1];
    _status = task?.status ?? DevOpsTask.statuses.first;
    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = existingTask != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: BlocListener<TasksCubit, TasksState>(
        listener: (context, state) {
          if (state.status == TasksStatus.error && state.error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error!)));
          } else if (state.status == TasksStatus.success) {
            context.go('/board');
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Titre *'),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Titre obligatoire'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('type-$_type'),
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: DevOpsTask.taskTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (value) => setState(() => _type = value ?? _type),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('priority-$_priority'),
                  initialValue: _priority,
                  decoration: const InputDecoration(labelText: 'Priorité'),
                  items: DevOpsTask.priorities
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _priority = value ?? _priority),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('status-$_status'),
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: DevOpsTask.statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _status = value ?? _status),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Échéance'),
                  subtitle: Text(
                    _dueDate != null ? _formatDate(_dueDate!) : 'Non définie',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today_outlined),
                    onPressed: _pickDate,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  onPressed: _save,
                  label: Text(isEditing ? 'Mettre à jour' : 'Créer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate ?? now),
    );
    if (!mounted) return;
    if (time == null) {
      setState(() => _dueDate = date);
      return;
    }
    setState(
      () => _dueDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<TasksCubit>();
    final task = existingTask;
    if (task == null) {
      cubit.createTask(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        type: _type,
        priority: _priority,
        status: _status,
        dueDate: _dueDate,
      );
    } else {
      cubit.updateTask(
        task.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          type: _type,
          priority: _priority,
          status: _status,
          dueDate: _dueDate,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
