enum UserRole {
  guard,
  admin,
}

class User {
  final String id;
  final String name;
  final UserRole role;
  final String institutionalId;
  final String phoneNumber;

  User({
    required this.id,
    required this.name,
    required this.role,
    required this.institutionalId,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'institutionalId': institutionalId,
        'phoneNumber': phoneNumber,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        name: json['name'],
        role: UserRole.values.byName(json['role']),
        institutionalId: json['institutionalId'],
        phoneNumber: json['phoneNumber'],
      );
}
