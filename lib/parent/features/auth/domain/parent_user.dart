import '../../../config/api_config.dart';

class ParentUser {
  const ParentUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.schoolId,
    required this.schoolName,
    required this.schoolLogoUrl,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String schoolId;
  final String schoolName;
  final String schoolLogoUrl;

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
      schoolLogoUrl: _resolveUrl(
        _firstNonEmptyString(<String>[
          _nestedString(schoolRaw, const ['settings', 'branding', 'logoUrl']),
          _nestedString(schoolRaw, const ['settings', 'branding', 'logoUrl']),
          _nestedString(schoolRaw, const ['branding', 'logoUrl']),
          _nestedString(schoolRaw, const ['logoUrl']),
          _nestedString(schoolRaw, const ['logo']),
          (json['schoolLogoUrl'] ?? '').toString().trim(),
          (json['schoolLogo'] ?? '').toString().trim(),
        ]),
      ),
    );
  }

  static String _nestedString(Object? source, List<String> path) {
    Object? current = source;
    for (final segment in path) {
      if (current is Map && current.containsKey(segment)) {
        current = current[segment];
      } else {
        return '';
      }
    }
    return (current ?? '').toString().trim();
  }

  static String _firstNonEmptyString(List<String> values) {
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }

  static String _resolveUrl(String raw) {
    if (raw.isEmpty) return '';
    final parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.hasScheme) return raw;

    final base = Uri.parse(ApiConfig.apiBaseUrl);
    if (parsed != null && parsed.hasAuthority) {
      return base
          .replace(
            host: parsed.host,
            port: parsed.hasPort ? parsed.port : null,
            path: parsed.path,
            query: parsed.query.isEmpty ? null : parsed.query,
            fragment: parsed.fragment.isEmpty ? null : parsed.fragment,
          )
          .toString();
    }
    return base.resolve(raw).toString();
  }
}
