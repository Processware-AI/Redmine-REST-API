import 'id_name.dart';

class Membership {
  final int id;
  final IdName project;
  final MemberUser? user;
  final IdName? group;
  final List<IdName> roles;

  const Membership({
    required this.id,
    required this.project,
    this.user,
    this.group,
    required this.roles,
  });

  String get memberName =>
      user?.name ?? group?.name ?? 'Unknown';

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['id'] as int,
      project: IdName.fromJson(json['project']),
      user: json['user'] != null ? MemberUser.fromJson(json['user']) : null,
      group: json['group'] != null ? IdName.fromJson(json['group']) : null,
      roles: (json['roles'] as List).map((e) => IdName.fromJson(e)).toList(),
    );
  }
}

class MemberUser {
  final int id;
  final String name;

  const MemberUser({required this.id, required this.name});

  factory MemberUser.fromJson(Map<String, dynamic> json) {
    return MemberUser(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
