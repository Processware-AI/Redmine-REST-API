import 'id_name.dart';

class TimeEntry {
  final int id;
  final IdName project;
  final IdName? issue;
  final IdName user;
  final IdName activity;
  final double hours;
  final String? comments;
  final DateTime spentOn;
  final DateTime createdOn;
  final DateTime updatedOn;

  const TimeEntry({
    required this.id,
    required this.project,
    this.issue,
    required this.user,
    required this.activity,
    required this.hours,
    this.comments,
    required this.spentOn,
    required this.createdOn,
    required this.updatedOn,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'] as int,
      project: IdName.fromJson(json['project']),
      issue: json['issue'] != null ? IdName.fromJson(json['issue']) : null,
      user: IdName.fromJson(json['user']),
      activity: IdName.fromJson(json['activity']),
      hours: (json['hours'] as num).toDouble(),
      comments: json['comments'] as String?,
      spentOn: DateTime.parse(json['spent_on']),
      createdOn: DateTime.parse(json['created_on']),
      updatedOn: DateTime.parse(json['updated_on']),
    );
  }

  Map<String, dynamic> toJson() => {
        'project_id': project.id,
        if (issue != null) 'issue_id': issue!.id,
        'activity_id': activity.id,
        'hours': hours,
        if (comments != null) 'comments': comments,
        'spent_on': spentOn.toIso8601String().split('T').first,
      };
}
