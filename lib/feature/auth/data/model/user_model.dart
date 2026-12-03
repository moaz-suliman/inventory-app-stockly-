class UserModel {
  final String id;
  final String email;
  final String fullName;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final metadata = json['user_metadata'] as Map<String, dynamic>? ?? {};
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      fullName: metadata['full_name'] as String? ?? '',
    );
  }
}