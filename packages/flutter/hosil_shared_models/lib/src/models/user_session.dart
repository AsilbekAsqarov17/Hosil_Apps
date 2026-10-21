/// Client-side session and authentication state representation.
class UserSession {
  final String userId;
  final String phoneNumber;
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;
  final List<String> roles;

  const UserSession({
    required this.userId,
    required this.phoneNumber,
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
    this.roles = const [],
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool hasRole(String role) => roles.contains(role);

  UserSession copyWith({
    String? userId,
    String? phoneNumber,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    List<String>? roles,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      roles: roles ?? this.roles,
    );
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      userId: json['userId'] as String? ?? json['sub'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      accessToken: json['accessToken'] as String? ?? json['token'] as String? ?? '',
      refreshToken: json['refreshToken'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString()) ?? DateTime.now().add(const Duration(minutes: 15))
          : DateTime.now().add(const Duration(minutes: 15)),
      roles: (json['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'phoneNumber': phoneNumber,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toIso8601String(),
      'roles': roles,
    };
  }
}

/// Authentication state for application shells.
enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
  expired,
  locked,
}
