class User {
  final int id;
  final String login;
  final String firstname;
  final String lastname;
  final String? mail;
  final DateTime? createdOn;
  final DateTime? updatedOn;
  final int? status;

  const User({
    required this.id,
    required this.login,
    required this.firstname,
    required this.lastname,
    this.mail,
    this.createdOn,
    this.updatedOn,
    this.status,
  });

  String get fullName => '$firstname $lastname';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      login: json['login'] as String? ?? '',
      firstname: json['firstname'] as String? ?? '',
      lastname: json['lastname'] as String? ?? '',
      mail: json['mail'] as String?,
      createdOn: json['created_on'] != null
          ? DateTime.parse(json['created_on'])
          : null,
      updatedOn: json['updated_on'] != null
          ? DateTime.parse(json['updated_on'])
          : null,
      status: json['status'] as int?,
    );
  }
}
