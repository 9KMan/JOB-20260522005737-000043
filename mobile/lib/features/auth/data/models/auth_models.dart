class AuthResult {
  final bool isSuccess;
  final String? message;
  final String? verificationId;
  final int? attemptsRemaining;
  final bool? isRateLimited;
  final DateTime? lockoutUntil;
  final UserModel? user;

  AuthResult({
    required this.isSuccess,
    this.message,
    this.verificationId,
    this.attemptsRemaining,
    this.isRateLimited,
    this.lockoutUntil,
    this.user,
  });
}

class UserModel {
  final String id;
  final String accessToken;
  final String refreshToken;
  final bool? isExpert;
  final String? phoneNumber;
  final String? name;
  final String? avatarUrl;
  final String? email;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.accessToken,
    required this.refreshToken,
    this.isExpert,
    this.phoneNumber,
    this.name,
    this.avatarUrl,
    this.email,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['userId'] ?? '',
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      isExpert: json['isExpert'] ?? json['is_expert'],
      phoneNumber: json['phoneNumber'] ?? json['phone_number'],
      name: json['name'],
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      email: json['email'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'isExpert': isExpert,
      'phoneNumber': phoneNumber,
      'name': name,
      'avatarUrl': avatarUrl,
      'email': email,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}