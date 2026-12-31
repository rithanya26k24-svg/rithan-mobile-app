enum UserRole { member, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.role,
    this.phone = '',
    this.emergencyContact = '',
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String salt;
  final UserRole role;
  final String phone;
  final String emergencyContact;
  final DateTime createdAt;

  bool get isAdmin => role == UserRole.admin;

  AppUser copyWith({
    String? fullName,
    String? passwordHash,
    String? salt,
    String? phone,
    String? emergencyContact,
    UserRole? role,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'passwordHash': passwordHash,
        'salt': salt,
        'role': role.name,
        'phone': phone,
        'emergencyContact': emergencyContact,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        salt: json['salt'] as String,
        role: (json['role'] as String) == 'admin'
            ? UserRole.admin
            : UserRole.member,
        phone: (json['phone'] as String?) ?? '',
        emergencyContact: (json['emergencyContact'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
