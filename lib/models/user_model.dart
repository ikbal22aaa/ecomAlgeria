class UserModel {
  final String id;
  final String username;
  final String email;
  final String role;
  final String address;
  final String phone;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.role = 'user',
    this.address = '',
    this.phone = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isAdmin => role == 'admin';

  Map<String, dynamic> toMap() => {
    'username': username,
    'email': email,
    'role': role,
    'address': address,
    'phone': phone,
    'createdAt': createdAt,
  };

  factory UserModel.fromMap(String id, Map<String, dynamic> map) => UserModel(
    id: id,
    username: map['username'] ?? '',
    email: map['email'] ?? '',
    role: map['role'] ?? 'user',
    address: map['address'] ?? '',
    phone: map['phone'] ?? '',
    createdAt: (map['createdAt'] as DateTime?) ?? DateTime.now(),
  );
}
