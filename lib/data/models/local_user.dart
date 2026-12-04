class LocalUser {
  final String id;
  final String name;
  final String email;
  final String? avatarPath;

  const LocalUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatarPath,
  });

  LocalUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarPath,
  }) {
    return LocalUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  factory LocalUser.fromMap(Map<String, dynamic> map) {
    return LocalUser(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Pengguna Salutna',
      email: map['email']?.toString() ?? '',
      avatarPath: map['avatar_path']?.toString(),
    );
  }
}
