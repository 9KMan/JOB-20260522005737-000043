import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class OtpSent extends AuthState {
  final String verificationId;
  final String phoneNumber;
  final int attemptsRemaining;
  final DateTime? lockoutUntil;

  const OtpSent({
    required this.verificationId,
    required this.phoneNumber,
    this.attemptsRemaining = 3,
    this.lockoutUntil,
  });

  @override
  List<Object?> get props => [verificationId, phoneNumber, attemptsRemaining, lockoutUntil];
}

class Authenticated extends AuthState {
  final String userId;
  final String accessToken;
  final String refreshToken;
  final bool isExpert;
  final String? phoneNumber;
  final String? name;
  final String? avatarUrl;

  const Authenticated({
    required this.userId,
    required this.accessToken,
    required this.refreshToken,
    this.isExpert = false,
    this.phoneNumber,
    this.name,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [userId, accessToken, refreshToken, isExpert, phoneNumber, name, avatarUrl];

  Authenticated copyWith({
    String? userId,
    String? accessToken,
    String? refreshToken,
    bool? isExpert,
    String? phoneNumber,
    String? name,
    String? avatarUrl,
  }) {
    return Authenticated(
      userId: userId ?? this.userId,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isExpert: isExpert ?? this.isExpert,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

class Unauthenticated extends AuthState {
  final String? message;

  const Unauthenticated({this.message});

  @override
  List<Object?> get props => [message];
}

class OtpError extends AuthState {
  final String message;
  final int attemptsRemaining;
  final DateTime? lockoutUntil;

  const OtpError({
    required this.message,
    this.attemptsRemaining = 3,
    this.lockoutUntil,
  });

  @override
  List<Object?> get props => [message, attemptsRemaining, lockoutUntil];
}

class RateLimited extends AuthState {
  final DateTime lockoutUntil;

  const RateLimited({required this.lockoutUntil});

  @override
  List<Object?> get props => [lockoutUntil];
}