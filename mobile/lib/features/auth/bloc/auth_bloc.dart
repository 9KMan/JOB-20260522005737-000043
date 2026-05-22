import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial()) {
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<RefreshTokenEvent>(_onRefreshToken);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<UpdateDeviceInfoEvent>(_onUpdateDeviceInfo);
  }

  Future<void> _onSendOtp(SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    try {
      final result = await _authRepository.sendOtp(event.phoneNumber);

      if (result.isSuccess) {
        emit(OtpSent(
          verificationId: result.verificationId ?? '',
          phoneNumber: event.phoneNumber,
          attemptsRemaining: result.attemptsRemaining ?? 3,
          lockoutUntil: result.lockoutUntil,
        ));
      } else {
        if (result.isRateLimited == true && result.lockoutUntil != null) {
          emit(RateLimited(lockoutUntil: result.lockoutUntil!));
        } else {
          emit(OtpError(
            message: result.message ?? 'Failed to send OTP',
            attemptsRemaining: result.attemptsRemaining ?? 0,
            lockoutUntil: result.lockoutUntil,
          ));
        }
      }
    } catch (e) {
      emit(OtpError(message: 'An error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyOtp(VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    try {
      final result = await _authRepository.verifyOtp(
        verificationId: event.verificationId,
        otp: event.otp,
      );

      if (result.isSuccess && result.user != null) {
        final user = result.user!;

        // Store tokens securely
        await _secureStorage.write(key: 'access_token', value: user.accessToken);
        await _secureStorage.write(key: 'refresh_token', value: user.refreshToken);
        await _secureStorage.write(key: 'user_id', value: user.id);

        emit(Authenticated(
          userId: user.id,
          accessToken: user.accessToken,
          refreshToken: user.refreshToken,
          isExpert: user.isExpert ?? false,
          phoneNumber: user.phoneNumber,
          name: user.name,
          avatarUrl: user.avatarUrl,
        ));
      } else {
        emit(OtpError(
          message: result.message ?? 'Invalid OTP',
          attemptsRemaining: result.attemptsRemaining ?? 0,
          lockoutUntil: result.lockoutUntil,
        ));
      }
    } catch (e) {
      emit(OtpError(message: 'An error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshToken(RefreshTokenEvent event, Emitter<AuthState> emit) async {
    try {
      final refreshToken = await _secureStorage.read(key: 'refresh_token');
      if (refreshToken == null) {
        emit(const Unauthenticated(message: 'No refresh token found'));
        return;
      }

      final result = await _authRepository.refreshToken(refreshToken);

      if (result.isSuccess && result.user != null) {
        final user = result.user!;
        await _secureStorage.write(key: 'access_token', value: user.accessToken);
        await _secureStorage.write(key: 'refresh_token', value: user.refreshToken);

        emit(Authenticated(
          userId: user.id,
          accessToken: user.accessToken,
          refreshToken: user.refreshToken,
          isExpert: user.isExpert ?? false,
          phoneNumber: user.phoneNumber,
          name: user.name,
          avatarUrl: user.avatarUrl,
        ));
      } else {
        emit(Unauthenticated(message: result.message ?? 'Token refresh failed'));
      }
    } catch (e) {
      emit(Unauthenticated(message: 'An error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.logout();
      await _secureStorage.delete(key: 'access_token');
      await _secureStorage.delete(key: 'refresh_token');
      await _secureStorage.delete(key: 'user_id');
      emit(const Unauthenticated());
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatusEvent event, Emitter<AuthState> emit) async {
    try {
      final accessToken = await _secureStorage.read(key: 'access_token');
      final refreshToken = await _secureStorage.read(key: 'refresh_token');
      final userId = await _secureStorage.read(key: 'user_id');

      if (accessToken != null && refreshToken != null && userId != null) {
        // Token still valid - emit authenticated
        emit(Authenticated(
          userId: userId,
          accessToken: accessToken,
          refreshToken: refreshToken,
        ));
      } else if (refreshToken != null) {
        // Try to refresh token
        add(const RefreshTokenEvent());
      } else {
        emit(const Unauthenticated());
      }
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onUpdateDeviceInfo(UpdateDeviceInfoEvent event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.updateDeviceInfo(
        deviceId: event.deviceId,
        lastActive: event.lastActive,
      );
    } catch (_) {
      // Silently fail device info updates
    }
  }
}