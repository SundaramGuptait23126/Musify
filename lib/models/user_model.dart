class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? profileImage;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      firstName: json['first_name'] as String? ?? 'Unknown',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profileImage: json['profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'profile_image': profileImage,
    };
  }
}
