import 'id_name.dart';

class Issue {
  final int id;
  final IdName project;
  final IdName? tracker;
  final IdName? status;
  final IdName? priority;
  final IdName? author;
  final IdName? assignedTo;
  final IdName? category;
  final String subject;
  final String? description;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int? doneRatio;
  final double? estimatedHours;
  final double? spentHours;
  final DateTime createdOn;
  final DateTime updatedOn;

  const Issue({
    required this.id,
    required this.project,
    this.tracker,
    this.status,
    this.priority,
    this.author,
    this.assignedTo,
    this.category,
    required this.subject,
    this.description,
    this.startDate,
    this.dueDate,
    this.doneRatio,
    this.estimatedHours,
    this.spentHours,
    required this.createdOn,
    required this.updatedOn,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    return Issue(
      id: json['id'] as int,
      project: IdName.fromJson(json['project']),
      tracker:
          json['tracker'] != null ? IdName.fromJson(json['tracker']) : null,
      status: json['status'] != null ? IdName.fromJson(json['status']) : null,
      priority:
          json['priority'] != null ? IdName.fromJson(json['priority']) : null,
      author: json['author'] != null ? IdName.fromJson(json['author']) : null,
      assignedTo: json['assigned_to'] != null
          ? IdName.fromJson(json['assigned_to'])
          : null,
      category:
          json['category'] != null ? IdName.fromJson(json['category']) : null,
      subject: json['subject'] as String,
      description: json['description'] as String?,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : null,
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      doneRatio: json['done_ratio'] as int?,
      estimatedHours: (json['estimated_hours'] as num?)?.toDouble(),
      spentHours: (json['spent_hours'] as num?)?.toDouble(),
      createdOn: DateTime.parse(json['created_on']),
      updatedOn: DateTime.parse(json['updated_on']),
    );
  }

  Map<String, dynamic> toJson() => {
        'project_id': project.id,
        if (tracker != null) 'tracker_id': tracker!.id,
        if (status != null) 'status_id': status!.id,
        if (priority != null) 'priority_id': priority!.id,
        if (assignedTo != null) 'assigned_to_id': assignedTo!.id,
        'subject': subject,
        if (description != null) 'description': description,
        if (startDate != null)
          'start_date': startDate!.toIso8601String().split('T').first,
        if (dueDate != null)
          'due_date': dueDate!.toIso8601String().split('T').first,
        if (doneRatio != null) 'done_ratio': doneRatio,
        if (estimatedHours != null) 'estimated_hours': estimatedHours,
      };
}
