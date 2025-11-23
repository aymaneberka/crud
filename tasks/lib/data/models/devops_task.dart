import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class DevOpsTask extends Equatable {
  final int? id;
  final String localId;
  final String title;
  final String? description;
  final String type;
  final String status;
  final String priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final bool isSynced;

  const DevOpsTask({
    this.id,
    required this.localId,
    required this.title,
    this.description,
    required this.type,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    required this.isSynced,
  });

  DevOpsTask copyWith({
    int? id,
    String? localId,
    String? title,
    String? description,
    String? type,
    String? status,
    String? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    bool? isSynced,
  }) {
    return DevOpsTask(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: dueDate ?? this.dueDate,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'localId': localId,
      'title': title,
      'description': description,
      'type': type,
      'status': status,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory DevOpsTask.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return DevOpsTask(
      id: json['id'] as int?,
      localId: (json['localId'] as String?) ?? const Uuid().v4(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      type: json['type'] as String? ?? 'other',
      status: json['status'] as String? ?? 'todo',
      priority: json['priority'] as String? ?? 'medium',
      createdAt: _parseDate(json['createdAt']) ?? now,
      updatedAt: _parseDate(json['updatedAt']) ?? now,
      dueDate: _parseDate(json['dueDate']),
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static const taskTypes = <String>[
    'terraform',
    'ansible',
    'jenkins',
    'docker',
    'kubernetes',
    'monitoring',
    'other',
  ];

  static const statuses = <String>['todo', 'in_progress', 'done'];

  static const priorities = <String>['low', 'medium', 'high'];

  @override
  List<Object?> get props => [
    id,
    localId,
    title,
    description,
    type,
    status,
    priority,
    createdAt,
    updatedAt,
    dueDate,
    isSynced,
  ];
}
