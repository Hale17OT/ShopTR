import 'dart:convert';

class User {
  final int id;
  final int companyId;
  final int roleId;
  final String roleName;
  final String email;
  final String firstName;
  final String lastName;
  final Map<String, dynamic> permissions;

  User({
    required this.id,
    required this.companyId,
    required this.roleId,
    required this.roleName,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.permissions,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(dynamic json) {
    Map<String, dynamic> jsonMap;
    
    if (json is String) {
      // Handle case where user is stored as JSON string
      jsonMap = jsonDecode(json) as Map<String, dynamic>;
    } else if (json is Map<String, dynamic>) {
      jsonMap = json;
    } else {
      throw Exception('Invalid JSON format for User');
    }
    
    return User(
      id: jsonMap['id'] as int,
      companyId: jsonMap['company_id'] as int,
      roleId: jsonMap['role_id'] as int,
      roleName: jsonMap['role_name'] as String? ?? 'Employee',
      email: jsonMap['email'] as String,
      firstName: jsonMap['first_name'] as String,
      lastName: jsonMap['last_name'] as String,
      permissions: jsonMap['permissions'] is Map 
          ? jsonMap['permissions'] as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'role_id': roleId,
      'role_name': roleName,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'permissions': permissions,
    };
  }

  String toJsonString() {
    // Simplified - in production use jsonEncode
    return toJson().toString();
  }

  bool hasPermission(String resource, String action) {
    final resourcePerms = permissions[resource] as List?;
    return resourcePerms?.contains(action) ?? false;
  }
}

