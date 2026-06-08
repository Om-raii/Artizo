class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> availableRoles;
  final String? profilePicture;
  final List<String> portfolio;
  final String? experience;
  final bool isGraduate;
  final String? degreeProgram;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.availableRoles,
    this.profilePicture,
    this.portfolio = const [],
    this.experience,
    this.isGraduate = false,
    this.degreeProgram,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      role: json['role'] ?? 'user',
      availableRoles: List<String>.from(json['availableRoles'] ?? ['user']),
      profilePicture: json['profilePicture'],
      portfolio: List<String>.from(json['portfolio'] ?? []),
      experience: json['experience'],
      isGraduate: json['isGraduate'] ?? false,
      degreeProgram: json['degreeProgram'],
    );
  }
}
