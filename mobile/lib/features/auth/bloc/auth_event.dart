import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SendOtpEvent extends AuthEvent {
  final String phoneNumber;

  const SendOtpEvent(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOtpEvent extends AuthEvent {
  final String verificationId;
  final String otp;

  const VerifyOtpEvent({
    required this.verificationId,
    required this.otp,
  });

  @override
  List<Object?> get props => [verificationId, otp];
}

class RefreshTokenEvent extends AuthEvent {
  const RefreshTokenEvent();
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

class UpdateDeviceInfoEvent extends AuthEvent {
  final String deviceId;
  final DateTime lastActive;

  const UpdateDeviceInfoEvent({
    required this.deviceId,
    required this.lastActive,
  });

  @override
  List<Object?> get props => [deviceId, lastActive];
}