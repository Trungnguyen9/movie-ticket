class UserModel {
  final int? id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final bool enabled;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role = 'ROLE_USER',
    this.enabled = true,
  });

  bool get isAdmin => role.toUpperCase().contains('ADMIN');

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'ROLE_USER',
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
      'role': role,
      'enabled': enabled,
    };
  }
}

