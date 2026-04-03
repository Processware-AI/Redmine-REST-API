import 'id_name.dart';

class Project {
  final int id;
  final String name;
  final String identifier;
  final String? description;
  final String? homepage;
  final IdName? parent;
  final int? status;
  final bool? isPublic;
  final DateTime createdOn;
  final DateTime updatedOn;
  final List<IdName>? trackers;
  final List<IdName>? issueCategories;
  final List<IdName>? enabledModules;

  const Project({
    required this.id,
    required this.name,
    required this.identifier,
    this.description,
    this.homepage,
    this.parent,
    this.status,
    this.isPublic,
    required this.createdOn,
    required this.updatedOn,
    this.trackers,
    this.issueCategories,
    this.enabledModules,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as int,
      name: json['name'] as String,
      identifier: json['identifier'] as String,
      description: json['description'] as String?,
      homepage: json['homepage'] as String?,
      parent: json['parent'] != null ? IdName.fromJson(json['parent']) : null,
      status: json['status'] as int?,
      isPublic: json['is_public'] as bool?,
      createdOn: DateTime.parse(json['created_on']),
      updatedOn: DateTime.parse(json['updated_on']),
      trackers: (json['trackers'] as List?)
          ?.map((e) => IdName.fromJson(e))
          .toList(),
      issueCategories: (json['issue_categories'] as List?)
          ?.map((e) => IdName.fromJson(e))
          .toList(),
      enabledModules: (json['enabled_modules'] as List?)
          ?.map((e) => IdName.fromJson(e))
          .toList(),
    );
  }
}
