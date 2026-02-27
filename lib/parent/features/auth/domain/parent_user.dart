class ParentUser {
  const ParentUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.schoolId,
    required this.schoolName,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String schoolId;
  final String schoolName;

  String get fullName => '$firstName $lastName'.trim();

  factory ParentUser.fromJson(Map<String, dynamic> json) {
    final schoolRaw = json['school'];
    final school = schoolRaw is Map<String, dynamic>
        ? schoolRaw
        : <String, dynamic>{};

    return ParentUser(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      firstName: (json['firstName'] ?? '').toString(),
      lastName: (json['lastName'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      schoolId: school.isNotEmpty
          ? (school['id'] ?? school['_id'] ?? '').toString()
          : schoolRaw?.toString() ?? '',
      schoolName: school.isNotEmpty
          ? (school['name'] ?? '').toString()
          : (json['schoolName'] ?? '').toString(),
    );
  }
}
