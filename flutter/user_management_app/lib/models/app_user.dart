class AppUser {
  final int id;
  final String fullName;
  final String username;
  final String role;
  final bool isActive;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    required this.isActive,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      fullName: json['fullName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'User',
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'username': username,
        'role': role,
        'isActive': isActive,
      };
}
