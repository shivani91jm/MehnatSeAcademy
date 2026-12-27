class RegisterUser {
  final int id;
  final String name;
  final String email;
  final String mobile;
  final String userType;

  RegisterUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    this.userType = 'student',
  });

  factory RegisterUser.fromJson(Map<String, dynamic> json) {
    return RegisterUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      userType: json['user_type']?.toString() ?? 'student',
    );
  }
}
